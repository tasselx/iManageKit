import Foundation

class AppManagementService {
    static let shared = AppManagementService()
    private let shellService = ShellService.shared
    
    private init() {}
    
    func listInstalledApps(udid: String) async throws -> [InstalledApp] {
        let toolPath = try await ToolPath.resolve("ideviceinstaller")
        let result = try await shellService.run(
            executable: toolPath,
            arguments: ["-u", udid, "list", "--all"]
        )
        
        guard result.isSuccess else {
            throw AppError.commandFailed("无法获取 App 列表: \(result.stderr)")
        }
        
        return CommandParser.parseAppList(result.stdout)
    }
    
    func installApp(udid: String, ipaPath: String) async throws -> Bool {
        guard FileManager.default.fileExists(atPath: ipaPath) else {
            throw AppError.commandFailed("IPA 文件不存在: \(ipaPath)")
        }
        
        let toolPath = try await ToolPath.resolve("ideviceinstaller")
        let result = try await shellService.run(
            executable: toolPath,
            arguments: ["-u", udid, "install", ipaPath],
            timeout: 300
        )
        
        if result.isSuccess {
            return true
        } else {
            throw AppError.commandFailed("安装失败: \(result.stderr)")
        }
    }
    
    func uninstallApp(udid: String, bundleId: String) async throws -> Bool {
        let toolPath = try await ToolPath.resolve("ideviceinstaller")
        let result = try await shellService.run(
            executable: toolPath,
            arguments: ["-u", udid, "uninstall", bundleId],
            timeout: 120
        )
        
        if result.isSuccess {
            return true
        } else {
            throw AppError.commandFailed("卸载失败: \(result.stderr)")
        }
    }
}
