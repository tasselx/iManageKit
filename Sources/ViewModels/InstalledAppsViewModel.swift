import Foundation
import SwiftUI

@MainActor
class InstalledAppsViewModel: ObservableObject {
    @Published var apps: [InstalledApp] = []
    @Published var filteredApps: [InstalledApp] = []
    @Published var isLoading = false
    @Published var error: AppError?
    @Published var searchText = ""
    @Published var showSystemApps = false
    
    private let appService = AppManagementService.shared
    private let iconService = AppIconService.shared
    
    func loadApps(udid: String) async {
        isLoading = true
        error = nil
        
        do {
            apps = try await appService.listInstalledApps(udid: udid)
            filterApps()
            
            Task {
                await loadIcons()
            }
        } catch let appError as AppError {
            error = appError
        } catch {
            self.error = .unknown(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    func filterApps() {
        var result = apps
        
        if !showSystemApps {
            result = result.filter { !$0.isSystemApp }
        }
        
        if !searchText.isEmpty {
            result = result.filter {
                $0.bundleId.localizedCaseInsensitiveContains(searchText) ||
                ($0.displayName?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                ($0.name?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        filteredApps = result
    }
    
    func loadIcons() async {
        for i in 0..<apps.count {
            guard apps[i].iconData == nil else { continue }
            
            if let iconData = await iconService.fetchAppIcon(bundleId: apps[i].bundleId) {
                apps[i].iconData = iconData
                filterApps()
            }
        }
    }
    
    func installApp(udid: String, ipaPath: String) async -> Bool {
        error = nil
        
        do {
            let success = try await appService.installApp(udid: udid, ipaPath: ipaPath)
            if success {
                await loadApps(udid: udid)
                return true
            }
            return false
        } catch let appError as AppError {
            error = appError
            return false
        } catch {
            self.error = .unknown(error.localizedDescription)
            return false
        }
    }
    
    func uninstallApp(udid: String, bundleId: String) async -> Bool {
        error = nil
        
        do {
            let success = try await appService.uninstallApp(udid: udid, bundleId: bundleId)
            if success {
                await loadApps(udid: udid)
                return true
            }
            return false
        } catch let appError as AppError {
            error = appError
            return false
        } catch {
            self.error = .unknown(error.localizedDescription)
            return false
        }
    }
}
