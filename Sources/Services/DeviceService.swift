import Foundation

class DeviceService {
    static let shared = DeviceService()
    private let shellService = ShellService.shared
    
    private init() {}
    
    func getConnectedDeviceUDIDs() async throws -> [String] {
        let toolPath = try await ToolPath.resolve("idevice_id")
        let result = try await shellService.run(
            executable: toolPath,
            arguments: ["-l"]
        )
        
        guard result.isSuccess else {
            throw AppError.commandFailed("无法获取设备列表: \(result.stderr)")
        }
        
        let udids = result.stdout
            .components(separatedBy: .newlines)
            .filter { !$0.isEmpty }
        
        return udids
    }
    
    func getDeviceInfo(udid: String) async throws -> IOSDevice {
        let toolPath = try await ToolPath.resolve("ideviceinfo")
        let result = try await shellService.run(
            executable: toolPath,
            arguments: ["-u", udid]
        )
        
        guard result.isSuccess else {
            throw AppError.commandFailed("无法获取设备信息: \(result.stderr)")
        }
        
        let info = CommandParser.parseDeviceInfo(result.stdout)
        
        return IOSDevice(
            id: udid,
            udid: udid,
            name: info["DeviceName"],
            productType: info["ProductType"],
            productVersion: info["ProductVersion"],
            buildVersion: info["BuildVersion"],
            serialNumber: info["SerialNumber"],
            phoneNumber: info["PhoneNumber"],
            isPaired: false,
            isTrusted: false
        )
    }
    
    func getDetailedDeviceInfo(udid: String) async throws -> [String: String] {
        let toolPath = try await ToolPath.resolve("ideviceinfo")
        let result = try await shellService.run(
            executable: toolPath,
            arguments: ["-u", udid]
        )
        
        guard result.isSuccess else {
            throw AppError.commandFailed("无法获取设备详细信息: \(result.stderr)")
        }
        
        return CommandParser.parseDeviceInfo(result.stdout)
    }
    
    func getBatteryInfo(udid: String) async throws -> [String: String] {
        let toolPath = try await ToolPath.resolve("ideviceinfo")
        let result = try await shellService.run(
            executable: toolPath,
            arguments: ["-u", udid, "-q", "com.apple.mobile.battery"]
        )
        
        guard result.isSuccess else {
            return [:]
        }
        
        return CommandParser.parseDeviceInfo(result.stdout)
    }
    
    func getDeviceName(for productType: String) -> String {
        let deviceNames: [String: String] = [
            "iPhone16,2": "iPhone 15 Pro Max",
            "iPhone16,1": "iPhone 15 Pro",
            "iPhone15,5": "iPhone 15 Plus",
            "iPhone15,4": "iPhone 15",
            "iPhone15,3": "iPhone 14 Pro Max",
            "iPhone15,2": "iPhone 14 Pro",
            "iPhone15,1": "iPhone 14",
            "iPhone14,8": "iPhone 13 Pro Max",
            "iPhone14,7": "iPhone 13",
            "iPhone14,6": "iPhone SE (3rd gen)",
            "iPhone14,5": "iPhone 13 mini",
            "iPhone14,4": "iPhone 13 mini",
            "iPhone14,3": "iPhone 13 Pro Max",
            "iPhone14,2": "iPhone 13 Pro",
            "iPhone13,4": "iPhone 12 Pro Max",
            "iPhone13,3": "iPhone 12 Pro",
            "iPhone13,2": "iPhone 12",
            "iPhone13,1": "iPhone 12 mini",
            "iPhone12,8": "iPhone SE (2nd gen)",
            "iPhone12,5": "iPhone 11 Pro Max",
            "iPhone12,3": "iPhone 11 Pro",
            "iPhone12,1": "iPhone 11",
            "iPhone11,8": "iPhone XR",
            "iPhone11,6": "iPhone XS Max",
            "iPhone11,4": "iPhone XS Max",
            "iPhone11,2": "iPhone XS",
            "iPhone10,6": "iPhone X",
            "iPhone10,5": "iPhone 8 Plus",
            "iPhone10,4": "iPhone 8",
            "iPhone10,3": "iPhone X",
            "iPhone10,2": "iPhone 8 Plus",
            "iPhone10,1": "iPhone 8",
            "iPad14,6": "iPad Pro (12.9-inch) (6th gen)",
            "iPad14,5": "iPad Pro (12.9-inch) (6th gen)",
            "iPad14,4": "iPad Pro (11-inch) (4th gen)",
            "iPad14,3": "iPad Pro (11-inch) (4th gen)",
            "iPad14,2": "iPad mini (6th gen)",
            "iPad14,1": "iPad mini (6th gen)",
            "iPad13,19": "iPad (10th gen)",
            "iPad13,18": "iPad (10th gen)",
            "iPad13,17": "iPad Air (5th gen)",
            "iPad13,16": "iPad Air (5th gen)",
            "iPad13,11": "iPad Pro (12.9-inch) (5th gen)",
            "iPad13,10": "iPad Pro (12.9-inch) (5th gen)",
            "iPad13,9": "iPad Pro (12.9-inch) (5th gen)",
            "iPad13,8": "iPad Pro (12.9-inch) (5th gen)",
            "iPad13,7": "iPad Pro (11-inch) (3rd gen)",
            "iPad13,6": "iPad Pro (11-inch) (3rd gen)",
            "iPad13,5": "iPad Pro (11-inch) (3rd gen)",
            "iPad13,4": "iPad Pro (11-inch) (3rd gen)",
            "iPad13,2": "iPad Air (4th gen)",
            "iPad13,1": "iPad Air (4th gen)",
            "iPad12,2": "iPad (9th gen)",
            "iPad12,1": "iPad (9th gen)",
            "iPad11,7": "iPad (8th gen)",
            "iPad11,6": "iPad (8th gen)",
            "iPad11,4": "iPad Air (3rd gen)",
            "iPad11,3": "iPad Air (3rd gen)",
            "iPad11,2": "iPad mini (5th gen)",
            "iPad11,1": "iPad mini (5th gen)",
        ]
        
        return deviceNames[productType] ?? productType
    }
}
