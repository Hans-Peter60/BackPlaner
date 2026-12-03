import Foundation

/// A .cremeplanner file another app handed to CremePlanner (tapped in a
/// file manager or a mail app; AndroidManifest.xml lets the app take the
/// extension, MainActivity hands the address to the app delegate). The
/// recipe list registers a handler and reads the file, as the iPhone's
/// list does for onOpenURL. A file that arrives before the list exists –
/// the tap started the app – waits for the handler.
///
/// A plain hand-off rather than an observed property: a change to an
/// `@Observable` singleton made from the delegate's call did not reach the
/// list's `onChange` in Skip Fuse (BakePlanner's SharedImport).
@MainActor
final class OpenedFile {
    static let shared = OpenedFile()

    private var pending: String?
    private var handler: ((String) -> Void)?

    private init() {
    }

    /// Takes the address (content:// or file://) of the opened file.
    func receive(urlString: String) {
        pending = urlString
        deliver()
    }

    /// Who reads the file; set by the recipe list when it appears.
    func setHandler(_ handler: @escaping (String) -> Void) {
        self.handler = handler
        deliver()
    }

    private func deliver() {
        guard let handler, let urlString = pending else { return }
        pending = nil
        handler(urlString)
    }
}
