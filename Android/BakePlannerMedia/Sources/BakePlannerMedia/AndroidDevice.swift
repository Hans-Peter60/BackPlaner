// The whole file is the transpiled implementation; in the bridging build
// Skip generates the native side from it.
#if !SKIP_BRIDGE
import Foundation

/// What the native apps cannot ask Android directly.
public final class AndroidDevice {

    /// Android's API level (33 = Android 13); 0 on other platforms.
    public static var sdkInt: Int {
        #if SKIP
        return Int(android.os.Build.VERSION.SDK_INT)
        #else
        return 0
        #endif
    }

    /// The app's version as the settings show it: "2.5 (17)" (versionName
    /// and versionCode); empty on other platforms.
    public static var appVersion: String {
        #if SKIP
        let context = ProcessInfo.processInfo.androidContext
        do {
            let info = context.packageManager.getPackageInfo(context.packageName, 0)
            let code: Int64 = android.os.Build.VERSION.SDK_INT >= 28 ? info.longVersionCode : Int64(info.versionCode)
            return (info.versionName ?? "") + " (" + String(code) + ")"
        } catch {
            return ""
        }
        #else
        return ""
        #endif
    }

    /// Whether an app with this package is installed. Android 11 and later
    /// answer only for packages the manifest names under `<queries>`;
    /// false on other platforms.
    public static func isInstalled(package name: String) -> Bool {
        #if SKIP
        let context = ProcessInfo.processInfo.androidContext
        do {
            _ = context.packageManager.getPackageInfo(name, 0)
            return true
        } catch {
            return false
        }
        #else
        return false
        #endif
    }

    /// Whether the person restricted the app's battery use ("Eingeschränkt"
    /// in the app's battery settings, Android 9 and later): Android then
    /// stops it in the background, and its alarms go off only once it is
    /// opened again.
    public static var isBackgroundRestricted: Bool {
        #if SKIP
        guard android.os.Build.VERSION.SDK_INT >= 28 else { return false }
        let context = ProcessInfo.processInfo.androidContext
        let manager = context.getSystemService(android.content.Context.ACTIVITY_SERVICE) as! android.app.ActivityManager
        return manager.isBackgroundRestricted()
        #else
        return false
        #endif
    }

    /// Opens Android's page of the app ("App-Info"), where "Akku" sets how
    /// strictly the phone puts the app to sleep. Whether it opened.
    public static func openAppSettings() -> Bool {
        #if SKIP
        let context = ProcessInfo.processInfo.androidContext
        let intent = android.content.Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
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
}
#endif
