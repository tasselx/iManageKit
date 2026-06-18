import SwiftUI

struct RootView: View {
    @State private var selectedTab: SidebarView.Tab = .deviceOverview
    
    var body: some View {
        NavigationSplitView {
            SidebarView(selectedTab: $selectedTab)
        } detail: {
            switch selectedTab {
            case .deviceOverview:
                DeviceOverviewView()
            case .appManagement:
                AppManagementView()
            case .logConsole:
                LogConsoleView()
            case .diagnostics:
                DiagnosticsView()
            case .fileAccess:
                FileAccessView()
            case .dependencyCheck:
                DependencyCheckView()
            case .settings:
                SettingsView()
            }
        }
    }
}
