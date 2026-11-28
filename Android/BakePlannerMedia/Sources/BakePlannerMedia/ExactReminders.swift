// The whole file is the transpiled implementation; in the bridging build
// Skip generates the native side from it.
#if !SKIP_BRIDGE
import Foundation

/// Reminders through Android's AlarmManager instead of WorkManager, which
/// SkipUI's UNUserNotificationCenter uses: WorkManager lets a phone lying
/// still in Doze hold a reminder back for many minutes, an alarm "while
/// idle" comes at its time. Exact to the minute where the person allows
/// "Alarme & Erinnerungen" (Android 12 and later ask, from Android 14 on it
/// starts off). Without that permission each reminder gets two alarms:
/// one within a window of ten minutes (the narrowest Android allows), which
/// Doze may hold back, and one that also goes off in Doze but whose window
/// Android sets itself (up to an hour). Whichever comes first posts the
/// reminder; the other then finds nothing to post.
///
/// Every reminder is kept in the shared preferences file `exact_reminders`
/// (identifier → JSON: "at" in milliseconds since 1970, "title", "body",
/// "extras"), so the app's receiver can post it when the alarm goes off
/// and set every alarm again after a restart of the phone, an update or a
/// force stop. The receiver is the app's own Kotlin class (each app posts
/// on its own channel, BakePlanner with its buttons); it reads the same
/// file. On Apple platforms nothing happens: the iPhone apps schedule with
/// UserNotifications.
public final class ExactReminders {

    /// The preferences file and the action the alarms carry; the apps'
    /// Kotlin (Reminders.kt) uses the same names.
    public static let preferencesName = "exact_reminders"
    public static let fireAction = "de.hpm64625.reminders.FIRE"

    /// Keeps the reminder `identifier` for `date` and sets its alarm,
    /// replacing an earlier one of the same identifier. `extraKeys` and
    /// `extraValues` go with it to the receiver (the button texts).
    public static func schedule(identifier: String, date: Date, title: String, body: String,
                                extraKeys: [String], extraValues: [String], receiverClass: String) {
        #if SKIP
        let context = ProcessInfo.processInfo.androidContext
        let at = Int64(date.timeIntervalSince1970 * 1000.0)
        let extras = org.json.JSONObject()
        for index in 0..<min(extraKeys.count, extraValues.count) {
            extras.put(extraKeys[index], extraValues[index])
        }
        let request = org.json.JSONObject()
        request.put("at", at)
        request.put("title", title)
        request.put("body", body)
        request.put("extras", extras)
        preferences(context).edit().putString(identifier, request.toString()).apply()
        arm(context, identifier: identifier, at: at, receiverClass: receiverClass)
        #endif
    }

    /// Takes back the reminders with these identifiers.
    public static func cancel(identifiers: [String], receiverClass: String) {
        #if SKIP
        let context = ProcessInfo.processInfo.androidContext
        let editor = preferences(context).edit()
        for identifier in identifiers {
            disarm(context, identifier: identifier, receiverClass: receiverClass)
            editor.remove(identifier)
        }
        editor.apply()
        #endif
    }

    /// Takes back every reminder whose identifier starts with `prefix` (all
    /// of them for an empty prefix).
    public static func cancelAll(prefix: String, receiverClass: String) {
        #if SKIP
        let context = ProcessInfo.processInfo.androidContext
        let kept = preferences(context).getAll().keys.filter { $0.hasPrefix(prefix) }
        cancel(identifiers: Array(kept), receiverClass: receiverClass)
        #endif
    }

    /// The identifiers of the reminders still to come.
    public static func pendingIdentifiers() -> [String] {
        #if SKIP
        let context = ProcessInfo.processInfo.androidContext
        return Array(preferences(context).getAll().keys)
        #else
        return []
        #endif
    }

    /// Sets every kept alarm again — at the app's start, as a force stop
    /// takes them away; reminders whose time has passed are posted at once
    /// by the receiver.
    public static func rearmAll(receiverClass: String) {
        #if SKIP
        let context = ProcessInfo.processInfo.androidContext
        for (identifier, value) in preferences(context).getAll() {
            guard let text = value as? String else { continue }
            do {
                let request = org.json.JSONObject(text)
                arm(context, identifier: identifier, at: request.getLong("at"), receiverClass: receiverClass)
            } catch {
                preferences(context).edit().remove(identifier).apply()
            }
        }
        #endif
    }

    /// Whether reminders come to the minute: Android allows exact alarms
    /// (always before Android 12).
    public static var areExact: Bool {
        #if SKIP
        if android.os.Build.VERSION.SDK_INT < 31 { return true }
        let context = ProcessInfo.processInfo.androidContext
        let manager = context.getSystemService(android.content.Context.ALARM_SERVICE) as! android.app.AlarmManager
        return manager.canScheduleExactAlarms()
        #else
        return true
        #endif
    }

    /// Whether the person can be asked to allow exact alarms: Android 12
    /// and later.
    public static var canAskForExact: Bool {
        #if SKIP
        return android.os.Build.VERSION.SDK_INT >= 31
        #else
        return false
        #endif
    }

    /// Opens Android's page "Alarme & Erinnerungen" for the app. Whether it
    /// opened.
    public static func openExactSettings() -> Bool {
        #if SKIP
        guard android.os.Build.VERSION.SDK_INT >= 31 else { return false }
        let context = ProcessInfo.processInfo.androidContext
        let intent = android.content.Intent(android.provider.Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                                            android.net.Uri.parse("package:" + context.packageName))
        intent.addFlags(android.content.Intent.FLAG_ACTIVITY_NEW_TASK)
        do {
            context.startActivity(intent)
            return true
        } catch {
            return false
        }
        #else
        return false
        #endif
    }

    #if SKIP
    private static func preferences(_ context: android.content.Context) -> android.content.SharedPreferences {
        context.getSharedPreferences(preferencesName, android.content.Context.MODE_PRIVATE)
    }

    /// The alarm's intent: one per identifier and kind, told apart by its
    /// address (PendingIntents ignore extras when they compare). `backup`
    /// is the second alarm of an inexact reminder.
    private static func pendingIntent(_ context: android.content.Context, identifier: String,
                                      receiverClass: String, create: Bool, backup: Bool = false) -> android.app.PendingIntent? {
        let intent = android.content.Intent(fireAction)
        intent.setClassName(context.packageName, receiverClass)
        intent.setData(android.net.Uri.fromParts(backup ? "reminder-idle" : "reminder", identifier, nil))
        intent.putExtra("identifier", identifier)
        let flags = android.app.PendingIntent.FLAG_IMMUTABLE
            | (create ? android.app.PendingIntent.FLAG_UPDATE_CURRENT : android.app.PendingIntent.FLAG_NO_CREATE)
        return android.app.PendingIntent.getBroadcast(context, 0, intent, flags)
    }

    private static func arm(_ context: android.content.Context, identifier: String, at: Int64, receiverClass: String) {
        guard let operation = pendingIntent(context, identifier: identifier, receiverClass: receiverClass, create: true) else { return }
        let manager = context.getSystemService(android.content.Context.ALARM_SERVICE) as! android.app.AlarmManager
        let exact = android.os.Build.VERSION.SDK_INT < 31 || manager.canScheduleExactAlarms()
        if exact {
            do {
                manager.setExactAndAllowWhileIdle(android.app.AlarmManager.RTC_WAKEUP, at, operation)
                // An inexact reminder set before the permission came.
                if let backup = pendingIntent(context, identifier: identifier, receiverClass: receiverClass,
                                              create: false, backup: true) {
                    manager.cancel(backup)
                    backup.cancel()
                }
                return
            } catch {
                // The permission was taken back in between: inexact then.
            }
        }
        manager.setWindow(android.app.AlarmManager.RTC_WAKEUP, at, Int64(windowMillis), operation)
        if let backup = pendingIntent(context, identifier: identifier, receiverClass: receiverClass, create: true, backup: true) {
            manager.setAndAllowWhileIdle(android.app.AlarmManager.RTC_WAKEUP, at, backup)
        }
    }

    /// The narrowest window Android grants an inexact alarm: ten minutes.
    private static let windowMillis = 10 * 60 * 1000

    private static func disarm(_ context: android.content.Context, identifier: String, receiverClass: String) {
        let manager = context.getSystemService(android.content.Context.ALARM_SERVICE) as! android.app.AlarmManager
        for backup in [false, true] {
            if let operation = pendingIntent(context, identifier: identifier, receiverClass: receiverClass,
                                             create: false, backup: backup) {
                manager.cancel(operation)
                operation.cancel()
            }
        }
    }
    #endif
}
#endif
