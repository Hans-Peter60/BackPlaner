// The whole file is the transpiled implementation; in the bridging build
// Skip generates the native side from it.
#if !SKIP_BRIDGE
import Foundation
#if SKIP
import android.net.Uri
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
#endif

/// Reads the text on a photo with ML Kit's text recognition, on the
/// device (the model comes with the app, nothing goes to a server), for
/// the import from a cookbook page or a handwritten card — the iPhone
/// does the same with Vision. Shared by BakePlanner and CookPlanner. The
/// native app polls: `read` starts, `state` turns "done" (with `text`,
/// and the lines with their boxes) or "failed"; no callback crosses the
/// bridge.
public final class TextReader {

    public init() {
    }

    /// The text found, lines as ML Kit orders them, blocks apart by a line.
    public var text: String = ""
    /// "idle", "reading", "done" or "failed".
    public var state: String = "idle"
    /// Every line found, as ML Kit orders them (block by block).
    public var lineTexts: [String] = []
    /// Four numbers per line: left, top, right, bottom of the line's box in
    /// pixels of the upright picture, from its upper left corner.
    public var lineBoxes: [Double] = []
    /// The upright picture's size in pixels, the boxes' frame.
    public var imageWidth: Double = 0
    public var imageHeight: Double = 0

    /// Starts reading the picture at `path` (a JPEG the app wrote);
    /// the camera's orientation in the file is honoured.
    public func read(path: String) {
        #if SKIP
        state = "reading"
        text = ""
        lineTexts = []
        lineBoxes = []
        imageWidth = 0
        imageHeight = 0
        do {
            let context = ProcessInfo.processInfo.androidContext
            let image = try InputImage.fromFilePath(context, Uri.fromFile(java.io.File(path)))
            let recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
            // The boxes come in the frame of the picture as it is shown;
            // a picture the file says is turned has its sides swapped.
            let turned = image.rotationDegrees == 90 || image.rotationDegrees == 270
            let width = Double(turned ? image.height : image.width)
            let height = Double(turned ? image.width : image.height)
            recognizer.process(image)
                .addOnSuccessListener { result in
                    var texts: [String] = []
                    var boxes: [Double] = []
                    for block in result.textBlocks {
                        for line in block.lines {
                            guard let box = line.boundingBox else { continue }
                            texts.append(line.text)
                            boxes.append(Double(box.left))
                            boxes.append(Double(box.top))
                            boxes.append(Double(box.right))
                            boxes.append(Double(box.bottom))
                        }
                    }
                    self.imageWidth = width
                    self.imageHeight = height
                    self.lineTexts = texts
                    self.lineBoxes = boxes
                    self.text = result.text
                    self.state = "done"
                    recognizer.close()
                }
                .addOnFailureListener { error in
                    self.state = "failed"
                    recognizer.close()
                }
        } catch {
            state = "failed"
        }
        #endif
    }
}
#endif
