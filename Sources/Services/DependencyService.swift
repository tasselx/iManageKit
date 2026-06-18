import Foundation

class DependencyService {
    static let shared = DependencyService()
    private let shellService = ShellService.shared
    
    private let tools: [(name: String, installCommand: String)] = [
        ("idevice_id", "brew install libimobiledevice"),
        ("ideviceinfo", "brew install libimobiledevice"),
        ("idevicepair", "brew install libimobiledevice"),
        ("ideviceinstaller", "brew install ideviceinstaller"),
        ("idevicesyslog", "brew install libimobiledevice"),
        ("idevicediagnostics", "brew install libimobiledevice"),
        ("ifuse", "brew install --cask macfuse && brew install gromgit/fuse/ifuse-mac")
    ]
    
    private init() {}
    
    func checkAllDependencies() async -> [ToolDependency] {
        var dependencies: [ToolDependency] = []
        
        for tool in tools {
            var isInstalled = false
            var path: String? = nil
            
            do {
                let resolvedPath = try await ToolPath.resolve(tool.name)
                isInstalled = true
                path = resolvedPath
            } catch {
                isInstalled = false
            }
            
            dependencies.append(ToolDependency(
                id: tool.name,
                name: tool.name,
                path: path,
                isInstalled: isInstalled,
                installCommand: tool.installCommand
            ))
        }
        
        return dependencies
    }
    
    func checkBrewInstalled() async -> Bool {
        do {
            _ = try await ToolPath.resolve("brew")
            return true
        } catch {
            return false
        }
    }
}
