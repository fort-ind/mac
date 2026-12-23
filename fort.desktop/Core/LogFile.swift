import Foundation

final class LogFile: Sendable {
    let url: URL
    let limit: Int

    private let queue = DispatchQueue(label: "com.fortind.lunar.fort-desktop.log", qos: .utility)

    init(url: URL, limit: Int) {
        self.url = url
        self.limit = limit
    }

    func append(_ level: String, _ category: String, _ message: String) {
        let date = Date()
        queue.async { [self] in
            let stamp = ISO8601DateFormatter().string(from: date)
            let line = message.split(whereSeparator: \.isNewline).joined(separator: " ")
            write(Data("\(stamp) \(level) [\(category)] \(line)\n".utf8))
        }
    }

    func contents() -> String {
        queue.sync {
            String(decoding: (try? Data(contentsOf: url)) ?? Data(), as: UTF8.self)
        }
    }

    private func write(_ line: Data) {
        var log = (try? Data(contentsOf: url)) ?? Data()
        log.append(line)
        if log.count > limit {
            log = Self.trimmed(log, to: limit / 2)
        }
        try? FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try? log.write(to: url, options: .atomic)
    }

    static func trimmed(_ log: Data, to size: Int) -> Data {
        guard log.count > size else { return log }
        let tail = log.suffix(size)
        guard let newline = tail.firstIndex(of: UInt8(ascii: "\n")) else { return Data() }
        return Data(tail[tail.index(after: newline)...])
    }
}
