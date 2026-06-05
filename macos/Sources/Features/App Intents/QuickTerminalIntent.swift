import AppKit
import AppIntents

struct QuickTerminalIntent: AppIntent {
    static var title: LocalizedStringResource = "打开快速终端"
    static var description = IntentDescription("打开快速终端。如果已经打开，则不做任何操作。")

#if compiler(>=6.2)
    @available(macOS 26.0, *)
    static var supportedModes: IntentModes = .background
#endif

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<[TerminalEntity]> {
        guard await requestIntentPermission() else {
            throw GhosttyIntentError.permissionDenied
        }

        guard let delegate = NSApp.delegate as? AppDelegate else {
            throw GhosttyIntentError.appUnavailable
        }

        // This is safe to call even if it is already shown.
        let c = delegate.quickController
        c.animateIn()

        // Grab all our terminals
        let terminals = c.surfaceTree.root?.leaves().map {
            TerminalEntity($0)
        } ?? []

        return .result(value: terminals)
    }
}
