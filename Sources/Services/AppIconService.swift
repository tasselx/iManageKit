import Foundation

actor AppIconCache {
    static let shared = AppIconCache()
    private var cache: [String: Data] = [:]
    
    func get(_ bundleId: String) -> Data? {
        cache[bundleId]
    }
    
    func set(_ bundleId: String, data: Data) {
        cache[bundleId] = data
    }
}

class AppIconService {
    static let shared = AppIconService()
    
    private init() {}
    
    func fetchAppIcon(bundleId: String) async -> Data? {
        if let cached = await AppIconCache.shared.get(bundleId) {
            return cached
        }
        
        guard let url = URL(string: "https://itunes.apple.com/lookup?bundleId=\(bundleId)") else {
            return nil
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let results = json["results"] as? [[String: Any]],
                  let firstResult = results.first,
                  let iconUrlString = firstResult["artworkUrl60"] as? String,
                  let iconUrl = URL(string: iconUrlString) else {
                return nil
            }
            
            let (iconData, _) = try await URLSession.shared.data(from: iconUrl)
            await AppIconCache.shared.set(bundleId, data: iconData)
            return iconData
        } catch {
            return nil
        }
    }
}
