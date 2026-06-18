import Foundation

actor ToolPathCache {
    private var cache: [String: String] = [:]
    
    func get(_ key: String) -> String? {
        cache[key]
    }
    
    func set(_ key: String, value: String) {
        cache[key] = value
    }
}

enum ToolPath {
    private static let cacheActor = ToolPathCache()
    
    static func resolve(_ toolName: String) async throws -> String {
        if let cached = await cacheActor.get(toolName) {
            return cached
        }
        
        let result = try await ShellService.shared.run(
            executable: "/usr/bin/which",
            arguments: [toolName]
        )
        
        guard result.isSuccess, !result.stdout.isEmpty else {
            throw AppError.dependencyMissing(toolName)
        }
        
        let path = result.stdout
        await cacheActor.set(toolName, value: path)
        return path
    }
}
