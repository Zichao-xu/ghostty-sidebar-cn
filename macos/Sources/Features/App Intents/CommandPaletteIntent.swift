import AppKit
import AppIntents

/// App intent that invokes a command palette entry.
@available(macOS 14.0, *)
struct CommandPaletteIntent: AppIntent {
    static var title: LocalizedStringResource = "调用命令面板操作"

    @Parameter(
        title: "终端",
        description: "用于确定可用命令的终端。"
    )
    var terminal: TerminalEntity

    @Parameter(
        title: "命令",
        description: "要调用的命令。",
        optionsProvider: CommandQuery()
    )
    var command: CommandEntity

#if compiler(>=6.2)
    @available(macOS 26.0, *)
    static var supportedModes: IntentModes = .background
#endif

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<Bool> {
        guard await requestIntentPermission() else {
            throw GhosttyIntentError.permissionDenied
        }

        guard let surface = terminal.surfaceModel else {
            throw GhosttyIntentError.surfaceNotFound
        }

        let performed = surface.perform(action: command.action)
        return .result(value: performed)
    }
}
