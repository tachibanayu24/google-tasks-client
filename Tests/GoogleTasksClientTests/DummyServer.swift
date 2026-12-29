import Foundation

/// Answers every HTTP request on 127.0.0.1 with the same response.
final class DummyServer: @unchecked Sendable {
    let url: URL
    private let sock: Int32

    init(status: Int = 200, body: String) {
        let sock = socket(AF_INET, SOCK_STREAM, 0)
        var addr = sockaddr_in()
        addr.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_addr.s_addr = inet_addr("127.0.0.1")
        var len = socklen_t(MemoryLayout<sockaddr_in>.size)
        let ok = withUnsafeMutablePointer(to: &addr) { ptr in
            ptr.withMemoryRebound(to: sockaddr.self, capacity: 1) { sa in
                bind(sock, sa, len) == 0 && listen(sock, 8) == 0 && getsockname(sock, sa, &len) == 0
            }
        }
        precondition(ok)
        self.sock = sock
        url = URL(string: "http://127.0.0.1:\(UInt16(bigEndian: addr.sin_port))/")!
        let response = "HTTP/1.1 \(status) Dummy\r\nContent-Type: application/json\r\nCache-Control: private\r\n"
            + "Content-Length: \(body.utf8.count)\r\nConnection: close\r\n\r\n\(body)"
        Thread.detachNewThread {
            while true {
                let client = accept(sock, nil, nil)
                guard client >= 0 else { return }
                var on: Int32 = 1
                setsockopt(client, SOL_SOCKET, SO_NOSIGPIPE, &on, socklen_t(MemoryLayout<Int32>.size))
                Self.readRequest(client)
                _ = response.withCString { write(client, $0, strlen($0)) }
                close(client)
            }
        }
    }

    func stop() {
        shutdown(sock, SHUT_RDWR)
        close(sock)
    }

    /// Reads the headers and the body, so closing the socket doesn't reset the connection.
    private static func readRequest(_ client: Int32) {
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 4096)
        while true {
            if let end = data.range(of: Data("\r\n\r\n".utf8)) {
                let headers = String(decoding: data[..<end.lowerBound], as: UTF8.self).lowercased()
                let length = headers.components(separatedBy: "content-length: ").dropFirst().first
                    .flatMap { Int($0.prefix { $0.isNumber }) } ?? 0
                if data.count - end.upperBound >= length { return }
            }
            let n = read(client, &buffer, buffer.count)
            guard n > 0 else { return }
            data.append(contentsOf: buffer[0..<n])
        }
    }
}
