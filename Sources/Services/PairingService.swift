import Foundation

class PairingService {
    static let shared = PairingService()
    private let shellService = ShellService.shared
    
    private init() {}
    
    func validatePairing(udid: String) async throws -> Bool {
        let toolPath = try await ToolPath.resolve("idevicepair")
        let result = try await shellService.run(
            executable: toolPath,
            arguments: ["-u", udid, "validate"]
        )
        
        return result.isSuccess
    }
    
    func pairDevice(udid: String) async throws -> Bool {
        let toolPath = try await ToolPath.resolve("idevicepair")
        let result = try await shellService.run(
            executable: toolPath,
            arguments: ["-u", udid, "pair"]
        )
        
        return result.isSuccess
    }
    
    func unpairDevice(udid: String) async throws -> Bool {
        let toolPath = try await ToolPath.resolve("idevicepair")
        let result = try await shellService.run(
            executable: toolPath,
            arguments: ["-u", udid, "unpair"]
        )
        
        return result.isSuccess
    }
}
