import AppKit
import AppIntents

/// App intent that retrieves details about a specific terminal.
struct GetTerminalDetailsIntent: AppIntent {
    static var title: LocalizedStringResource = "获取终端详情"

    @Parameter(
        title: "详情",
        description: "要提取的终端详情。"
    )
    var detail: TerminalDetail

    @Parameter(
        title: "终端",
        description: "要提取信息的终端。"
    )
    var terminal: TerminalEntity

#if compiler(>=6.2)
    @available(macOS 26.0, *)
    static var supportedModes: IntentModes = .background
#endif

    static var parameterSummary: some ParameterSummary {
        Summary("从 \(\.$terminal) 获取 \(\.$detail)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<String?> {
        guard await requestIntentPermission() else {
            throw GhosttyIntentError.permissionDenied
        }

        switch detail {
        case .title: return .result(value: terminal.title)
        case .workingDirectory: return .result(value: terminal.workingDirectory)
        case .allContents:
            guard let view = terminal.surfaceView else { throw GhosttyIntentError.surfaceNotFound }
            return .result(value: view.cachedScreenContents.get())
        case .selectedText:
            guard let view = terminal.surfaceView else { throw GhosttyIntentError.surfaceNotFound }
            return .result(value: view.accessibilitySelectedText())
        case .visibleText:
            guard let view = terminal.surfaceView else { throw GhosttyIntentError.surfaceNotFound }
            return .result(value: view.cachedVisibleContents.get())
        }
    }
}

// MARK: TerminalDetail

enum TerminalDetail: String {
    case title
    case workingDirectory
    case allContents
    case selectedText
    case visibleText
}

extension TerminalDetail: AppEnum {
    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "终端详情")

    static var caseDisplayRepresentations: [Self: DisplayRepresentation] = [
        .title: .init(title: "标题"),
        .workingDirectory: .init(title: "工作目录"),
        .allContents: .init(title: "全部内容"),
        .selectedText: .init(title: "选中文本"),
        .visibleText: .init(title: "可见文本"),
    ]
}
