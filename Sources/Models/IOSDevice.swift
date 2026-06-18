import Foundation

struct IOSDevice: Identifiable, Hashable {
    let id: String
    let udid: String
    var name: String?
    var productType: String?
    var productVersion: String?
    var buildVersion: String?
    var serialNumber: String?
    var phoneNumber: String?
    var isPaired: Bool
    var isTrusted: Bool
    
    var displayName: String {
        name ?? "未命名设备"
    }
    
    var deviceModel: String {
        productType ?? "未知型号"
    }
    
    var iosVersion: String {
        productVersion ?? "未知版本"
    }
    
    var maskedSerialNumber: String {
        guard let serial = serialNumber, serial.count > 4 else {
            return serialNumber ?? "未知"
        }
        let prefix = String(serial.prefix(2))
        let suffix = String(serial.suffix(2))
        return "\(prefix)****\(suffix)"
    }
}
