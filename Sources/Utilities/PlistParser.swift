import Foundation

enum PlistParser {
    static func parse(data: Data) -> [String: Any]? {
        guard let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else {
            return nil
        }
        return plist
    }
    
    static func parseString(_ string: String) -> [String: Any]? {
        guard let data = string.data(using: .utf8) else { return nil }
        return parse(data: data)
    }
}
