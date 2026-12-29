import Foundation
import Testing
@testable import GoogleTasksClient

@Suite struct GoogleAuthTests {
    @Test(arguments: [
        (200, "{}", true),
        (400, #"{"error":"invalid_token"}"#, true),  // already revoked or expired
        (400, #"{"error":"invalid_request"}"#, false),
        (503, "", false),
    ])
    func revokingReportsWhetherTheTokenIsDead(status: Int, body: String, revoked: Bool) async {
        let google = DummyServer(status: status, body: body)
        defer { google.stop() }
        #expect(await GoogleAuth.revoke("dummy", at: google.url) == revoked)
    }

    @Test func revokingFailsWhenGoogleCannotBeReached() async {
        let google = DummyServer(body: "")
        google.stop()
        #expect(await GoogleAuth.revoke("dummy", at: google.url) == false)
    }
}

@Suite struct WebLinkTests {
    @Test(arguments: ["https://mail.google.com/x", "http://example.com", "HTTPS://example.com"])
    func webLinksOpen(link: String) {
        #expect(TaskItem.Link(link: link).url != nil)
        #expect(TaskItem(id: "1", webViewLink: link).webViewURL != nil)
    }

    @Test(arguments: ["file:///Applications", "ssh://example.com", "x-app:run", "example.com", ""])
    func otherLinksDoNot(link: String) {
        #expect(TaskItem.Link(link: link).url == nil)
        #expect(TaskItem(id: "1", webViewLink: link).webViewURL == nil)
    }
}
