import Foundation

enum CommandParser {
    static func parseDeviceInfo(_ output: String) -> [String: String] {
        var result: [String: String] = [:]
        
        let lines = output.components(separatedBy: .newlines)
        for line in lines {
            let parts = line.components(separatedBy: ": ")
            if parts.count >= 2 {
                let key = parts[0].trimmingCharacters(in: .whitespaces)
                let value = parts[1...].joined(separator: ": ").trimmingCharacters(in: .whitespaces)
                result[key] = value
            }
        }
        
        return result
    }
    
    static func parseAppList(_ output: String) -> [InstalledApp] {
        var apps: [InstalledApp] = []
        
        let lines = output.components(separatedBy: .newlines)
        
        for (index, line) in lines.enumerated() {
            guard !line.isEmpty else { continue }
            
            if index == 0 && line.contains("CFBundleIdentifier") {
                continue
            }
            
            let components = parseCSVLine(line)
            guard components.count >= 3 else { continue }
            
            let bundleId = components[0].trimmingCharacters(in: .whitespaces)
            let version = components[1].trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "\"", with: "")
            let displayName = components[2].trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "\"", with: "")
            
            let isSystemApp = bundleId.hasPrefix("com.apple.") ||
                              bundleId.hasPrefix("com.google.") ||
                              bundleId.hasPrefix("com.microsoft.")
            
            apps.append(InstalledApp(
                id: bundleId,
                bundleId: bundleId,
                name: nil,
                version: version,
                displayName: displayName.isEmpty ? nil : displayName,
                isSystemApp: isSystemApp
            ))
        }
        
        return apps
    }
    
    private static func parseCSVLine(_ line: String) -> [String] {
        var components: [String] = []
        var current = ""
        var inQuotes = false
        
        for char in line {
            if char == "\"" {
                inQuotes = !inQuotes
            } else if char == "," && !inQuotes {
                components.append(current)
                current = ""
            } else {
                current.append(char)
            }
        }
        components.append(current)
        
        return components
    }
    
    static func parseDiagnostics(_ output: String) -> [String: String] {
        return parseDeviceInfo(output)
    }
}
