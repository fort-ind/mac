import Foundation
import Testing
@testable import fort_desktop

struct LogFileTests {
    private func withLog(limit: Int, _ body: (LogFile) throws -> Void) rethrows {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        try body(LogFile(url: folder.appendingPathComponent("test.log"), limit: limit))
    }

    @Test func staysUnderLimitAndKeepsNewest() {
        withLog(limit: 2_000) { log in
            for number in 0..<200 {
                log.append("info", "app", "line \(number)")
                if number % 20 == 0 {
                    #expect(log.contents().utf8.count <= 2_000)
                }
            }
            let lines = log.contents().split(separator: "\n")
            #expect(log.contents().utf8.count <= 2_000)
            #expect(lines.last?.hasSuffix("line 199") == true)
            #expect(lines.allSatisfy { $0.contains(" info [app] line ") })
        }
    }

    @Test func messageStaysOnOneLine() {
        withLog(limit: 2_000) { log in
            log.append("error", "app", "first\nsecond\r\nthird")
            #expect(log.contents().split(separator: "\n").count == 1)
            #expect(log.contents().hasSuffix("first second third\n"))
        }
    }

    @Test func oversizedLineIsDropped() {
        withLog(limit: 100) { log in
            log.append("info", "app", String(repeating: "x", count: 500))
            #expect(log.contents().isEmpty)
        }
    }
}
