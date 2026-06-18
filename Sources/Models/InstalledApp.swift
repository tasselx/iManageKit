import Foundation

struct InstalledApp: Identifiable, Hashable {
    let id: String
    let bundleId: String
    var name: String?
    var version: String?
    var displayName: String?
    var isSystemApp: Bool
    var iconData: Data?
    
    var appDisplayName: String {
        displayName ?? name ?? bundleId
    }
    
    var appVersion: String {
        version ?? "未知版本"
    }
    
    var iconInitial: String {
        let name = appDisplayName
        if name.isEmpty {
            return "?"
        }
        return String(name.prefix(1)).uppercased()
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: InstalledApp, rhs: InstalledApp) -> Bool {
        lhs.id == rhs.id
    }
}
