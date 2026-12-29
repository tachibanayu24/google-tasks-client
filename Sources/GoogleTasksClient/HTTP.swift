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

    /// Deletes the cache files and nothing else in there.
    static func removeLegacyCache(in directory: URL) {
        for name in ["Cache.db", "Cache.db-shm", "Cache.db-wal", "Cache.db-journal", "fsCachedData"] {
            try? FileManager.default.removeItem(at: directory.appendingPathComponent(name))
        }
    }
}
