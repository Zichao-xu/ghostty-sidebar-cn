import AppKit
import AppIntents

struct KeybindIntent: AppIntent {
    static var title: LocalizedStringResource = "调用按键绑定操作"

    @Parameter(
        title: "终端",
        description: "要在其上调用该操作的终端。"
    )
    var terminal: TerminalEntity

    @Parameter(
        title: "操作",
        description: "要调用的按键绑定操作。可以是任何能写入配置文件的有效按键绑定操作。"
    )
    var action: String

#if compiler(>=6.2)
    @available(macOS 26.0, *)
    static var supportedModes: IntentModes = [.background, .foreground]
#endif

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<Bool> {
        guard await requestIntentPermission() else {
            throw GhosttyIntentError.permissionDenied
        }

        guard let surface = terminal.surfaceModel else {
            throw GhosttyIntentError.surfaceNotFound
        }

        let performed = surface.perform(action: action)
        return .result(value: performed)
    }
}
