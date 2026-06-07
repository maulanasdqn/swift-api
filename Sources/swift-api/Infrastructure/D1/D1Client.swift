import AsyncHTTPClient
import Foundation
import NIOCore

final class D1Client: Sendable {
    private let endpoint: String
    private let apiToken: String
    private let httpClient: HTTPClient

    init(accountId: String, databaseId: String, apiToken: String, httpClient: HTTPClient) {
        self.endpoint = "https://api.cloudflare.com/client/v4/accounts/\(accountId)/d1/database/\(databaseId)/query"
        self.apiToken = apiToken
        self.httpClient = httpClient
    }

    func query(_ sql: String, params: [D1Param] = []) async throws -> [[String: D1Value]] {
        let body = D1QueryRequest(sql: sql, params: params)
        let bodyData = try JSONEncoder().encode(body)

        var request = HTTPClientRequest(url: endpoint)
        request.method = .POST
        request.headers.add(name: "Authorization", value: "Bearer \(apiToken)")
        request.headers.add(name: "Content-Type", value: "application/json")
        request.body = .bytes(ByteBuffer(bytes: bodyData))

        let response = try await httpClient.execute(request, timeout: .seconds(30))

        var buffer = try await response.body.collect(upTo: 1024 * 1024)
        let responseData = Data(buffer.readableBytesView)
        let decoded = try JSONDecoder().decode(D1QueryResponse.self, from: responseData)

        if !decoded.success || decoded.errors.isEmpty == false {
            let messages = decoded.errors.map { "\($0.code): \($0.message)" }
            throw D1Error.apiError(messages)
        }

        guard let firstResult = decoded.result.first else {
            return []
        }

        return firstResult.results
    }

    func execute(_ sql: String, params: [D1Param] = []) async throws {
        _ = try await query(sql, params: params)
    }

    func queryOne(_ sql: String, params: [D1Param] = []) async throws -> [String: D1Value]? {
        let rows = try await query(sql, params: params)
        return rows.first
    }
}

