import Foundation
import SwiftUI

@MainActor
class DeviceInfoViewModel: ObservableObject {
    @Published var deviceInfo: [String: String] = [:]
    @Published var batteryInfo: [String: String] = [:]
    @Published var isLoading = false
    @Published var error: AppError?
    
    private let deviceService = DeviceService.shared
    
    func loadDeviceInfo(udid: String) async {
        isLoading = true
        error = nil
        
        do {
            async let infoTask = deviceService.getDetailedDeviceInfo(udid: udid)
            async let batteryTask = deviceService.getBatteryInfo(udid: udid)
            
            deviceInfo = try await infoTask
            batteryInfo = try await batteryTask
        } catch let appError as AppError {
            error = appError
        } catch {
            self.error = .unknown(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    var deviceName: String {
        deviceInfo["DeviceName"] ?? "未命名设备"
    }
    
    var iosVersion: String {
        deviceInfo["ProductVersion"] ?? "未知版本"
    }
    
    var humanReadableVersion: String {
        deviceInfo["HumanReadableProductVersionString"] ?? iosVersion
    }
    
    var productType: String {
        deviceInfo["ProductType"] ?? "未知型号"
    }
    
    var deviceModelName: String {
        deviceService.getDeviceName(for: productType)
    }
    
    var buildVersion: String {
        deviceInfo["BuildVersion"] ?? "未知"
    }
    
    var serialNumber: String {
        deviceInfo["SerialNumber"] ?? "未知"
    }
    
    var cpuArchitecture: String {
        deviceInfo["CPUArchitecture"] ?? "未知"
    }
    
    var hardwareModel: String {
        deviceInfo["HardwareModel"] ?? "未知"
    }
    
    var modelNumber: String {
        deviceInfo["ModelNumber"] ?? "未知"
    }
    
    var regionInfo: String {
        deviceInfo["RegionInfo"] ?? "未知"
    }
    
    var wifiAddress: String? {
        deviceInfo["WiFiAddress"]
    }
    
    var bluetoothAddress: String? {
        deviceInfo["BluetoothAddress"]
    }
    
    var ethernetAddress: String? {
        deviceInfo["EthernetAddress"]
    }
    
    var phoneNumber: String? {
        deviceInfo["PhoneNumber"]
    }
    
    var phoneNumber2: String? {
        deviceInfo["PhoneNumber2"]
    }
    
    var imsi1: String? {
        deviceInfo["InternationalMobileSubscriberIdentity"]
    }
    
    var imsi2: String? {
        deviceInfo["InternationalMobileSubscriberIdentity2"]
    }
    
    var simStatus: String? {
        deviceInfo["SIMStatus"]
    }
    
    var sim1IsEmbedded: Bool? {
        let val = deviceInfo["SIM1IsEmbedded"]
        return val == "true" || val == "1"
    }
    
    var sim2IsEmbedded: Bool? {
        let val = deviceInfo["SIM2IsEmbedded"]
        return val == "true" || val == "1"
    }
    
    var firmwareVersion: String? {
        deviceInfo["FirmwareVersion"]
    }
    
    var basebandVersion: String? {
        deviceInfo["BasebandVersion"]
    }
    
    var deviceClass: String? {
        deviceInfo["DeviceClass"]
    }
    
    var productName: String? {
        deviceInfo["ProductName"]
    }
    
    var timeZone: String? {
        deviceInfo["TimeZone"]
    }
    
    var activationState: String? {
        deviceInfo["ActivationState"]
    }
    
    var batteryLevel: String? {
        batteryInfo["BatteryCurrentCapacity"] ?? deviceInfo["BatteryCurrentCapacity"]
    }
    
    var batteryIsCharging: Bool? {
        let val = batteryInfo["BatteryIsCharging"] ?? deviceInfo["BatteryIsCharging"]
        return val == "true" || val == "1"
    }
    
    var batteryIsFullyCharged: Bool? {
        let val = batteryInfo["BatteryIsFullyCharged"] ?? deviceInfo["BatteryIsFullyCharged"]
        return val == "true" || val == "1"
    }
    
    var uniqueDeviceID: String? {
        deviceInfo["UniqueDeviceID"]
    }
}
