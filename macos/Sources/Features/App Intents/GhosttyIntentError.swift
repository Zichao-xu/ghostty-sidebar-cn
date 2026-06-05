enum GhosttyIntentError: Error, CustomLocalizedStringResourceConvertible {
    case appUnavailable
    case surfaceNotFound
    case permissionDenied

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .appUnavailable: "Ghostty 应用尚未正确初始化。"
        case .surfaceNotFound: "该终端已不存在。"
        case .permissionDenied: "Ghostty 不允许使用快捷指令。"
        }
    }
}
