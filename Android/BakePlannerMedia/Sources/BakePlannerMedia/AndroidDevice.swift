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
}
#endif
