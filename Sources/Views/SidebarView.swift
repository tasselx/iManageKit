import SwiftUI

struct SidebarView: View {
    @Binding var selectedTab: Tab
    
    enum Tab: String, CaseIterable {
        case deviceOverview = "设备概览"
        case appManagement = "App 管理"
        case logConsole = "实时日志"
        case diagnostics = "诊断工具"
        case fileAccess = "文件访问"
        case dependencyCheck = "依赖检测"
        case settings = "设置"
        
        var icon: String {
            switch self {
            case .deviceOverview: return "desktopcomputer"
            case .appManagement: return "app.fill"
            case .logConsole: return "terminal"
            case .diagnostics: return "stethoscope"
            case .fileAccess: return "folder"
            case .dependencyCheck: return "checkmark.shield"
            case .settings: return "gear"
            }
        }
    }
    
    var body: some View {
        List(Tab.allCases, id: \.self, selection: $selectedTab) { tab in
            Label(tab.rawValue, systemImage: tab.icon)
                .tag(tab)
        }
        .listStyle(.sidebar)
        .frame(minWidth: 180)
    }
}
