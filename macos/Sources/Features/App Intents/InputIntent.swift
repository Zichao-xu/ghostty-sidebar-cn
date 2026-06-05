import AppKit
import AppIntents

/// App intent to input text in a terminal.
struct InputTextIntent: AppIntent {
    static var title: LocalizedStringResource = "向终端输入文本"

    @Parameter(
        title: "文本",
        description: "要输入到终端的文本。该文本将以粘贴的方式输入。",
        inputOptions: String.IntentInputOptions(
            capitalizationType: .none,
            multiline: true,
            autocorrect: false,
            smartQuotes: false,
            smartDashes: false
        )
    )
    var text: String

    @Parameter(
        title: "终端",
        description: "此操作所作用的终端。"
    )
    var terminal: TerminalEntity

#if compiler(>=6.2)
    @available(macOS 26.0, *)
    static var supportedModes: IntentModes = [.background, .foreground]
#endif

    @MainActor
    func perform() async throws -> some IntentResult {
        guard await requestIntentPermission() else {
            throw GhosttyIntentError.permissionDenied
        }

        guard let surface = terminal.surfaceModel else {
            throw GhosttyIntentError.surfaceNotFound
        }

        surface.sendText(text)
        return .result()
    }
}

/// App intent to trigger a keyboard event.
struct KeyEventIntent: AppIntent {
    static var title: LocalizedStringResource = "向终端发送键盘事件"
    static var description = IntentDescription("模拟一次键盘事件。这不会处理文本编码；如需处理请使用“输入文本”操作。")

    @Parameter(
        title: "按键",
        description: "要发送到终端的按键。",
        default: .enter
    )
    var key: Ghostty.Input.Key

    @Parameter(
        title: "修饰键",
        description: "随按键事件一同发送的修饰键。",
        default: []
    )
    var mods: [KeyEventMods]

    @Parameter(
        title: "事件类型",
        description: "按下或释放按键。",
        default: .press
    )
    var action: Ghostty.Input.Action

    @Parameter(
        title: "终端",
        description: "此操作所作用的终端。"
    )
    var terminal: TerminalEntity

#if compiler(>=6.2)
    @available(macOS 26.0, *)
    static var supportedModes: IntentModes = [.background, .foreground]
#endif

    @MainActor
    func perform() async throws -> some IntentResult {
        guard await requestIntentPermission() else {
            throw GhosttyIntentError.permissionDenied
        }

        guard let surface = terminal.surfaceModel else {
            throw GhosttyIntentError.surfaceNotFound
        }

        // Convert KeyEventMods array to Ghostty.Input.Mods
        let ghosttyMods = mods.reduce(Ghostty.Input.Mods()) { result, mod in
            result.union(mod.ghosttyMod)
        }

        let keyEvent = Ghostty.Input.KeyEvent(
            key: key,
            action: action,
            mods: ghosttyMods
        )
        surface.sendKeyEvent(keyEvent)

        return .result()
    }
}

// MARK: MouseButtonIntent

/// App intent to trigger a mouse button event.
struct MouseButtonIntent: AppIntent {
    static var title: LocalizedStringResource = "向终端发送鼠标按键事件"

    @Parameter(
        title: "按键",
        description: "要按下或释放的鼠标按键。",
        default: .left
    )
    var button: Ghostty.Input.MouseButton

    @Parameter(
        title: "操作",
        description: "按下还是释放该按键。",
        default: .press
    )
    var action: Ghostty.Input.MouseState

    @Parameter(
        title: "修饰键",
        description: "随鼠标事件一同发送的修饰键。",
        default: []
    )
    var mods: [KeyEventMods]

    @Parameter(
        title: "终端",
        description: "此操作所作用的终端。"
    )
    var terminal: TerminalEntity

#if compiler(>=6.2)
    @available(macOS 26.0, *)
    static var supportedModes: IntentModes = [.background, .foreground]
#endif

    @MainActor
    func perform() async throws -> some IntentResult {
        guard await requestIntentPermission() else {
            throw GhosttyIntentError.permissionDenied
        }

        guard let surface = terminal.surfaceModel else {
            throw GhosttyIntentError.surfaceNotFound
        }

        // Convert KeyEventMods array to Ghostty.Input.Mods
        let ghosttyMods = mods.reduce(Ghostty.Input.Mods()) { result, mod in
            result.union(mod.ghosttyMod)
        }

        let mouseEvent = Ghostty.Input.MouseButtonEvent(
            action: action,
            button: button,
            mods: ghosttyMods
        )
        surface.sendMouseButton(mouseEvent)

        return .result()
    }
}

/// App intent to send a mouse position event.
struct MousePosIntent: AppIntent {
    static var title: LocalizedStringResource = "向终端发送鼠标位置事件"
    static var description = IntentDescription("向终端发送鼠标位置事件。这会上报光标位置以用于鼠标跟踪。")

    @Parameter(
        title: "X 坐标",
        description: "鼠标光标的水平位置，单位为像素。",
        default: 0
    )
    var x: Double

    @Parameter(
        title: "Y 坐标",
        description: "鼠标光标的垂直位置，单位为像素。",
        default: 0
    )
    var y: Double

    @Parameter(
        title: "修饰键",
        description: "随鼠标位置事件一同发送的修饰键。",
        default: []
    )
    var mods: [KeyEventMods]

    @Parameter(
        title: "终端",
        description: "此操作所作用的终端。"
    )
    var terminal: TerminalEntity

#if compiler(>=6.2)
    @available(macOS 26.0, *)
    static var supportedModes: IntentModes = [.background, .foreground]
#endif

    @MainActor
    func perform() async throws -> some IntentResult {
        guard await requestIntentPermission() else {
            throw GhosttyIntentError.permissionDenied
        }

        guard let surface = terminal.surfaceModel else {
            throw GhosttyIntentError.surfaceNotFound
        }

        // Convert KeyEventMods array to Ghostty.Input.Mods
        let ghosttyMods = mods.reduce(Ghostty.Input.Mods()) { result, mod in
            result.union(mod.ghosttyMod)
        }

        let mousePosEvent = Ghostty.Input.MousePosEvent(
            x: x,
            y: y,
            mods: ghosttyMods
        )
        surface.sendMousePos(mousePosEvent)

        return .result()
    }
}

/// App intent to send a mouse scroll event.
struct MouseScrollIntent: AppIntent {
    static var title: LocalizedStringResource = "向终端发送鼠标滚动事件"
    static var description = IntentDescription("向终端发送鼠标滚动事件，可配置精度与惯性。")

    @Parameter(
        title: "X 滚动增量",
        description: "水平滚动量。",
        default: 0
    )
    var x: Double

    @Parameter(
        title: "Y 滚动增量",
        description: "垂直滚动量。",
        default: 0
    )
    var y: Double

    @Parameter(
        title: "高精度",
        description: "是否为高精度滚动事件（例如来自触控板）。",
        default: false
    )
    var precision: Bool

    @Parameter(
        title: "惯性阶段",
        description: "惯性滚动的动量阶段。",
        default: Ghostty.Input.Momentum.none
    )
    var momentum: Ghostty.Input.Momentum

    @Parameter(
        title: "终端",
        description: "此操作所作用的终端。"
    )
    var terminal: TerminalEntity

#if compiler(>=6.2)
    @available(macOS 26.0, *)
    static var supportedModes: IntentModes = [.background, .foreground]
#endif

    @MainActor
    func perform() async throws -> some IntentResult {
        guard await requestIntentPermission() else {
            throw GhosttyIntentError.permissionDenied
        }

        guard let surface = terminal.surfaceModel else {
            throw GhosttyIntentError.surfaceNotFound
        }

        let scrollEvent = Ghostty.Input.MouseScrollEvent(
            x: x,
            y: y,
            mods: .init(precision: precision, momentum: momentum)
        )
        surface.sendMouseScroll(scrollEvent)

        return .result()
    }
}

// MARK: Mods

enum KeyEventMods: String, AppEnum, CaseIterable {
    case shift
    case control
    case option
    case command

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "修饰键")

    static var caseDisplayRepresentations: [KeyEventMods: DisplayRepresentation] = [
        .shift: "Shift",
        .control: "Control",
        .option: "Option",
        .command: "Command"
    ]

    var ghosttyMod: Ghostty.Input.Mods {
        switch self {
        case .shift: .shift
        case .control: .ctrl
        case .option: .alt
        case .command: .super
        }
    }
}
