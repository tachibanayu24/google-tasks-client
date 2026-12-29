import Foundation

/// The app's only way to talk to Google. `URLSession.shared` would keep requests (access tokens included)
/// and responses in a plain-text cache on disk; this session leaves nothing behind.
enum HTTP {
    static let session: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.urlCache = nil
        return URLSession(configuration: config)
    }()

    /// Where earlier versions, which used `URLSession.shared`, left that cache.
    static var legacyCacheDirectory: URL? {
        guard let id = Bundle.main.bundleIdentifier else { return nil }
        return FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent(id, isDirectory: true)
    }

    /// Deletes the cache files (`Cache.db`, its `-shm` and `-wal`, `fsCachedData`) and nothing else in there.
    static func removeLegacyCache(in directory: URL) {
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        for file in files where file.lastPathComponent.hasPrefix("Cache.db") || file.lastPathComponent == "fsCachedData" {
            try? FileManager.default.removeItem(at: file)
        }
    }
}
