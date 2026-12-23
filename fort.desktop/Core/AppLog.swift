import Foundation
import os

enum AppLog {
    enum Category: String, Sendable {
        case app
        case preferences
    }

    static let file = LogFile(url: defaultURL, limit: 262_144)

    static func info(_ message: String, _ category: Category = .app) {
        logger(category).info("\(message, privacy: .public)")
        file.append("info", category.rawValue, message)
    }

    static func error(_ message: String, _ category: Category = .app) {
        logger(category).error("\(message, privacy: .public)")
        file.append("error", category.rawValue, message)
    }

    private static func logger(_ category: Category) -> Logger {
        Logger(subsystem: AppInfo.identifier, category: category.rawValue)
    }

    private static var defaultURL: URL {
        FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Logs", isDirectory: true)
            .appendingPathComponent("fort.mac.log")
    }
}
