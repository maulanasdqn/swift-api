import Foundation

enum D1Param: Encodable, Sendable {
    case null
    case int(Int)
    case double(Double)
    case text(String)

    func encode(to encoder: any Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .null: try c.encodeNil()
        case .int(let v): try c.encode(v)
        case .double(let v): try c.encode(v)
        case .text(let v): try c.encode(v)
        }
    }
}

enum D1Value: Decodable, Sendable {
    case null
    case bool(Bool)
    case int(Int)
    case double(Double)
    case text(String)

    init(from decoder: any Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() {
            self = .null
        } else if let v = try? c.decode(Bool.self) {
            self = .bool(v)
        } else if let v = try? c.decode(Int.self) {
            self = .int(v)
        } else if let v = try? c.decode(Double.self) {
            self = .double(v)
        } else {
            self = .text(try c.decode(String.self))
        }
    }

    var string: String? {
        if case .text(let v) = self { return v }
        return nil
    }

    var int: Int? {
        if case .int(let v) = self { return v }
        return nil
    }

    var double: Double? {
        if case .double(let v) = self { return v }
        if case .int(let v) = self { return Double(v) }
        return nil
    }

    var bool: Bool? {
        if case .bool(let v) = self { return v }
        if case .int(let v) = self { return v != 0 }
        return nil
    }
}

extension [String: D1Value] {
    func string(_ key: String) -> String? { self[key]?.string }
    func int(_ key: String) -> Int? { self[key]?.int }
    func bool(_ key: String) -> Bool { self[key]?.bool ?? false }
}

struct D1QueryRequest: Encodable {
    let sql: String
    let params: [D1Param]
}

struct D1QueryResponse: Decodable {
    struct Result: Decodable {
        let results: [[String: D1Value]]
        let success: Bool
        let meta: D1Meta
    }

    struct D1Error: Decodable {
        let code: Int
        let message: String
    }

    let result: [Result]
    let success: Bool
    let errors: [D1Error]
}

struct D1Meta: Decodable {
    let duration: Double?
    let changes: Int?
    let rowsRead: Int?
    let rowsWritten: Int?

    enum CodingKeys: String, CodingKey {
        case duration, changes
        case rowsRead = "rows_read"
        case rowsWritten = "rows_written"
    }
}

enum D1Error: Error {
    case requestFailed(String)
    case apiError([String])
    case noResult
}
