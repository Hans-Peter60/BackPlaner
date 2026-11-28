package cook.planner

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.work.ListenableWorker
import androidx.work.Worker
import androidx.work.WorkerFactory
import androidx.work.WorkerParameters
import org.json.JSONObject

/// Hands WorkManager CookPlanner's own worker in place of SkipUI's
/// `NotificationWorker`, which posts on a channel of default importance:
/// Android then plays a sound but shows no banner (BakePlanner found this
/// first, see its Reminders.kt). Scheduling and cancelling stay with
/// SkipUI (UNUserNotificationCenter in CookReminders.swift); only the
/// posting is ours.
class ReminderWorkerFactory : WorkerFactory() {
    override fun createWorker(appContext: Context, workerClassName: String, workerParameters: WorkerParameters): ListenableWorker? {
        if (workerClassName == SKIP_NOTIFICATION_WORKER) {
            return ReminderWorker(appContext, workerParameters)
        }
        return null
    }

    companion object {
        const val SKIP_NOTIFICATION_WORKER = "skip.ui.NotificationWorker"
    }
}

/// Posts a step reminder SkipUI queued through WorkManager — only work
/// queued by a version before the reminders moved to AlarmManager; the
/// app takes it back at its next start (CookReminders.cancelAll).
class ReminderWorker(context: Context, params: WorkerParameters) : Worker(context, params) {

    override fun doWork(): Result {
        ReminderPoster.post(applicationContext, inputData.getInt("id", 0),
            inputData.getString("title") ?: "", inputData.getString("body") ?: "")
        return Result.success()
    }
}

/// Posts a step reminder on a channel of high importance, so it shows as a
/// banner while the phone lies on the counter; a tap opens the app, where
/// the cook mode is still open.
object ReminderPoster {
    /// Not SkipUI's channel: that one keeps default importance.
    const val CHANNEL_ID = "cookplanner.steps"

    fun post(context: Context, id: Int, title: String, body: String) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val name = context.applicationInfo.loadLabel(context.packageManager).toString()
            manager.createNotificationChannel(NotificationChannel(CHANNEL_ID, name, NotificationManager.IMPORTANCE_HIGH))
        }

        var icon = context.resources.getIdentifier("ic_notification", "drawable", context.packageName)
        if (icon == 0) {
            icon = android.R.drawable.stat_notify_chat
        }
        val builder = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(icon)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_REMINDER)
            .setAutoCancel(true)

        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
        if (intent != null) {
            intent.addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
            val pending = PendingIntent.getActivity(context, id, intent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
            builder.setContentIntent(pending)
        }

        manager.notify(id, builder.build())
    }
}

/// The step reminders' alarms (ExactReminders in BakePlannerMedia sets them
/// and keeps each in the preferences file "exact_reminders": identifier →
/// {"at", "title", "body"}). When one goes off it is posted and forgotten.
/// After a restart of the phone, an update of the app or when exact alarms
/// are allowed, every kept alarm is set again — BakePlanner's receiver
/// does the same (its Reminders.kt).
class ReminderAlarmReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val preferences = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
        when (intent.action) {
            FIRE_ACTION -> {
                val identifier = intent.getStringExtra("identifier") ?: return
                // The other alarm of an inexact reminder came first, and
                // posted it already.
                val text = preferences.getString(identifier, null) ?: return
                // An alarm left from before the reminder was moved later.
                val at = try { JSONObject(text).getLong("at") } catch (error: Throwable) { 0L }
                if (at > System.currentTimeMillis() + 60_000L) return
                preferences.edit().remove(identifier).apply()
                try {
                    val request = JSONObject(text)
                    ReminderPoster.post(context, identifier.hashCode(), request.optString("title"), request.optString("body"))
                } catch (error: Throwable) {
                    logger.error("could not post reminder ${'$'}identifier: ${'$'}error")
                }
            }
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED -> rearm(context)
        }
    }

    companion object {
        const val PREFERENCES = "exact_reminders"
        const val FIRE_ACTION = "de.hpm64625.reminders.FIRE"

        /// Sets every kept alarm again, the way ExactReminders sets them:
        /// the same intents (action, receiver, address); exact where
        /// allowed, else one alarm within ten minutes and one that also
        /// comes in Doze.
        fun rearm(context: Context) {
            val preferences = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val exact = Build.VERSION.SDK_INT < 31 || manager.canScheduleExactAlarms()
            for ((identifier, value) in preferences.all) {
                val at = try { JSONObject(value as String).getLong("at") } catch (error: Throwable) { continue }
                val operation = operation(context, identifier, "reminder", PendingIntent.FLAG_UPDATE_CURRENT) ?: continue
                val backup = operation(context, identifier, "reminder-idle",
                    if (exact) PendingIntent.FLAG_NO_CREATE else PendingIntent.FLAG_UPDATE_CURRENT)
                if (exact) {
                    try {
                        manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, operation)
                        backup?.let { manager.cancel(it); it.cancel() }
                        continue
                    } catch (error: SecurityException) {
                        // Taken back in between: inexact below.
                    }
                }
                manager.setWindow(AlarmManager.RTC_WAKEUP, at, 10 * 60 * 1000L, operation)
                (backup ?: operation(context, identifier, "reminder-idle", PendingIntent.FLAG_UPDATE_CURRENT))
                    ?.let { manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, it) }
            }
        }

        private fun operation(context: Context, identifier: String, scheme: String, flag: Int): PendingIntent? {
            val intent = Intent(FIRE_ACTION)
                .setClassName(context.packageName, ReminderAlarmReceiver::class.java.name)
                .setData(Uri.fromParts(scheme, identifier, null))
                .putExtra("identifier", identifier)
            return PendingIntent.getBroadcast(context, 0, intent, PendingIntent.FLAG_IMMUTABLE or flag)
        }
    }
}
