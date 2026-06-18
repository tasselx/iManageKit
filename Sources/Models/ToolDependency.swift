import Foundation

struct ToolDependency: Identifiable, Hashable {
    let id: String
    let name: String
    var path: String?
    var isInstalled: Bool
    var installCommand: String?
    
    var displayPath: String {
        path ?? "未找到"
    }
    
    var statusText: String {
        isInstalled ? "已安装" : "未安装"
    }
}
