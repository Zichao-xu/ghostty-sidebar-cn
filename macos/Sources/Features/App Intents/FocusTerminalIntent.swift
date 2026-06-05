import AppKit
import AppIntents
import GhosttyKit

struct FocusTerminalIntent: AppIntent {
    static var title: LocalizedStringResource = "聚焦终端"
    static var description = IntentDescription("将焦点移动到一个已有的终端。")

    @Parameter(
        title: "终端",
        description: "要聚焦的终端。",
    )
    var terminal: TerminalEntity

#if compiler(>=6.2)
    @available(macOS 26.0, *)
    static var supportedModes: IntentModes = .background
#endif

    @MainActor
    func perform() async throws -> some IntentResult {
        guard await requestIntentPermission() else {
            throw GhosttyIntentError.permissionDenied
        }

        guard let surfaceView = terminal.surfaceView else {
            throw GhosttyIntentError.surfaceNotFound
        }

        guard let controller = surfaceView.window?.windowController as? BaseTerminalController else {
            return .result()
        }

        controller.focusSurface(surfaceView)
        return .result()
    }
}
