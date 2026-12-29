import Foundation
import Testing
@testable import GoogleTasksClient

@MainActor
@Suite struct HTTPCacheTests {
    private struct FixedToken: AccessTokenSource {
        func validAccessToken(forceRefresh: Bool) async throws -> String { "dummy-access-token" }
    }

    private func temporaryDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("HTTPCacheTests-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private func files(in directory: URL, contain text: String) -> Bool {
        let files = FileManager.default.enumerator(at: directory, includingPropertiesForKeys: nil)?.allObjects as? [URL] ?? []
        return files.contains { (try? Data(contentsOf: $0))?.range(of: Data(text.utf8)) != nil }
    }

    /// The cache writes in the background: wait for `text` to show up, for up to 10 seconds.
    private func appears(_ text: String, in directory: URL) async throws -> Bool {
        for _ in 0..<100 {
            if files(in: directory, contain: text) { return true }
            try await Task.sleep(for: .milliseconds(100))
        }
        return false
    }

    @Test func tasksAndTokensStayOutOfTheDiskCache() async throws {
        let directory = try temporaryDirectory()
        let original = URLCache.shared
        URLCache.shared = URLCache(memoryCapacity: 1 << 20, diskCapacity: 20 << 20, directory: directory)
        defer {
            URLCache.shared = original
            try? FileManager.default.removeItem(at: directory)
        }

        let google = DummyServer(body: #"{"items":[{"id":"1","title":"dummy-list-title"}]}"#)
        defer { google.stop() }
        let lists = try await TasksAPI(auth: FixedToken(), base: google.url).lists()
        #expect(lists.map(\.title) == ["dummy-list-title"])

        // A session with the default cache does write, so by the time its response is on disk the one
        // above would be too.
        let control = DummyServer(body: #"{"control":"dummy-control-body"}"#)
        defer { control.stop() }
        _ = try await URLSession(configuration: .default).data(from: control.url)
        #expect(try await appears("dummy-control-body", in: directory))

        #expect(!files(in: directory, contain: "dummy-list-title"))
        #expect(!files(in: directory, contain: "dummy-access-token"))
    }

    /// What earlier versions left behind, next to a file that isn't ours to delete.
    private func seedLegacyCache(in directory: URL) throws {
        try FileManager.default.createDirectory(at: directory.appendingPathComponent("fsCachedData"), withIntermediateDirectories: true)
        for name in ["Cache.db", "Cache.db-shm", "Cache.db-wal", "fsCachedData/ABC", "Cache.db.other"] {
            try Data("x".utf8).write(to: directory.appendingPathComponent(name))
        }
    }

    @Test func removesOnlyTheLegacyCache() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        try seedLegacyCache(in: directory)
        HTTP.removeLegacyCache(in: directory)
        #expect(try FileManager.default.contentsOfDirectory(atPath: directory.path) == ["Cache.db.other"])
        HTTP.removeLegacyCache(in: directory.appendingPathComponent("missing"))
    }

    @Test func signingOutRemovesTheLegacyCache() throws {
        let directory = try temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        try seedLegacyCache(in: directory)
        let auth = FakeAuth()
        let store = TaskStore(auth: auth, api: FakeTasks(), defaults: UserDefaults(suiteName: "GoogleTasksClientTests-" + UUID().uuidString)!,
                              cacheURL: nil, httpCacheDirectory: directory)
        auth.subject.send(false)
        #expect(try FileManager.default.contentsOfDirectory(atPath: directory.path) == ["Cache.db.other"])
        _ = store
    }
}
