import Foundation

struct Environment: Sendable {
    let host: String
    let port: Int
    let jwtSecret: String
    let jwtAccessExpiry: Int
    let jwtRefreshExpiry: Int
    let cfAccountId: String
    let cfDatabaseId: String
    let cfApiToken: String

    static func load() throws -> Environment {
        func require(_ key: String) throws -> String {
            guard let value = ProcessInfo.processInfo.environment[key], !value.isEmpty else {
                throw EnvironmentError.missing(key)
            }
            return value
        }

        func optional(_ key: String, default def: String) -> String {
            ProcessInfo.processInfo.environment[key] ?? def
        }

        func optionalInt(_ key: String, default def: Int) -> Int {
            ProcessInfo.processInfo.environment[key].flatMap(Int.init) ?? def
        }

        return Environment(
            host: optional("HOST", default: "127.0.0.1"),
            port: optionalInt("PORT", default: 8080),
            jwtSecret: try require("JWT_SECRET"),
            jwtAccessExpiry: optionalInt("JWT_ACCESS_EXPIRY", default: 900),
            jwtRefreshExpiry: optionalInt("JWT_REFRESH_EXPIRY", default: 604_800),
            cfAccountId: try require("CF_ACCOUNT_ID"),
            cfDatabaseId: try require("CF_DATABASE_ID"),
            cfApiToken: try require("CF_API_TOKEN")
        )
    }
}

enum EnvironmentError: Error, CustomStringConvertible {
    case missing(String)

    var description: String {
        switch self {
        case .missing(let key): "Required environment variable '\(key)' is not set"
        }
    }
}
