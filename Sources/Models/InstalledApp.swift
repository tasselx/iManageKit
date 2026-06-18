import Foundation

struct InstalledApp: Identifiable, Hashable {
    let id: String
    let bundleId: String
    var name: String?
    var version: String?
    var displayName: String?
    var isSystemApp: Bool
    
    var appDisplayName: String {
        displayName ?? name ?? bundleId
    }
    
    var appVersion: String {
        version ?? "未知版本"
    }
}
