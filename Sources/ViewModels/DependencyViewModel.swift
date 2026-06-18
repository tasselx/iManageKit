import Foundation
import SwiftUI

@MainActor
class DependencyViewModel: ObservableObject {
    @Published var dependencies: [ToolDependency] = []
    @Published var isLoading = false
    @Published var error: AppError?
    @Published var brewInstalled = false
    
    private let dependencyService = DependencyService.shared
    
    func checkDependencies() async {
        isLoading = true
        error = nil
        
        dependencies = await dependencyService.checkAllDependencies()
        brewInstalled = await dependencyService.checkBrewInstalled()
        
        isLoading = false
    }
    
    func copyInstallCommand(_ command: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(command, forType: .string)
    }
    
    var allInstalled: Bool {
        dependencies.allSatisfy { $0.isInstalled }
    }
    
    var missingCount: Int {
        dependencies.filter { !$0.isInstalled }.count
    }
}
