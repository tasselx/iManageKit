import Foundation

enum AppError: LocalizedError {
    case dependencyMissing(String)
    case deviceNotFound
    case deviceNotPaired
    case commandFailed(String)
    case parseFailed(String)
    case permissionDenied
    case operationCancelled
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .dependencyMissing(let tool):
            return "未找到 \(tool)，请先安装 libimobiledevice 相关工具"
        case .deviceNotFound:
            return "未检测到设备，请确认 iPhone 已通过 USB 连接"
        case .deviceNotPaired:
            return "设备尚未信任此电脑，请在 iPhone 上点击「信任」"
        case .commandFailed(let message):
            return "命令执行失败: \(message)"
        case .parseFailed(let message):
            return "数据解析失败: \(message)"
        case .permissionDenied:
            return "权限不足，请检查系统权限设置"
        case .operationCancelled:
            return "操作已取消"
        case .unknown(let message):
            return "未知错误: \(message)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .dependencyMissing:
            return "请运行 brew install libimobiledevice 安装依赖工具"
        case .deviceNotFound:
            return "请检查 USB 连接，确保设备已解锁并信任此电脑"
        case .deviceNotPaired:
            return "请在 iPhone 上点击「信任」按钮，然后重新连接设备"
        case .commandFailed:
            return "请检查命令是否正确，或尝试重新连接设备"
        default:
            return nil
        }
    }
}
