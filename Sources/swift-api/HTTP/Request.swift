import Foundation
import NIOHTTP1

struct Request: Sendable {
    let method: HTTPMethod
    let path: String
    let query: [String: String]
    let headers: HTTPHeaders
    let body: Data?
    var pathParams: [String: String]
    var userId: String?

    init(head: HTTPRequestHead, body: Data?) {
        self.method = head.method
        let uri = head.uri
        if let qIndex = uri.firstIndex(of: "?") {
            self.path = String(uri[uri.startIndex..<qIndex])
            self.query = Request.parseQuery(String(uri[uri.index(after: qIndex)...]))
        } else {
            self.path = uri
            self.query = [:]
        }
        self.headers = head.headers
        self.body = body
        self.pathParams = [:]
        self.userId = nil
    }

    func decode<T: Decodable>(_ type: T.Type) throws -> T {
        guard let data = body else {
            throw AppError.badRequest("Request body is empty")
        }
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            throw AppError.badRequest("Invalid JSON: \(error.localizedDescription)")
        }
    }

    func queryParam(_ key: String) -> String? {
        query[key]
    }

    func paginationParams() -> (page: Int, perPage: Int) {
        let page = query["page"].flatMap(Int.init) ?? 1
        let perPage = min(query["per_page"].flatMap(Int.init) ?? 20, 100)
        return (max(1, page), max(1, perPage))
    }

    private static func parseQuery(_ raw: String) -> [String: String] {
        var result: [String: String] = [:]
        for pair in raw.split(separator: "&") {
            let parts = pair.split(separator: "=", maxSplits: 1).map(String.init)
            if parts.count == 2 {
                let key = parts[0].removingPercentEncoding ?? parts[0]
                let value = parts[1].removingPercentEncoding ?? parts[1]
                result[key] = value
            }
        }
        return result
    }
}
