import Foundation
import NIOHTTP1

struct Response: Sendable {
    let status: HTTPResponseStatus
    let headers: HTTPHeaders
    let body: Data?

    init(status: HTTPResponseStatus, encodable: some Encodable) {
        self.status = status
        let data = (try? JSONEncoder().encode(encodable)) ?? Data()
        var h = HTTPHeaders()
        h.add(name: "Content-Type", value: "application/json; charset=utf-8")
        h.add(name: "Content-Length", value: "\(data.count)")
        self.headers = h
        self.body = data
    }

    init(status: HTTPResponseStatus, raw: String) {
        self.status = status
        let data = Data(raw.utf8)
        var h = HTTPHeaders()
        h.add(name: "Content-Type", value: "application/json; charset=utf-8")
        h.add(name: "Content-Length", value: "\(data.count)")
        self.headers = h
        self.body = data
    }

    static func ok<T: Encodable>(_ data: T, message: String = "Success") -> Response {
        Response(status: .ok, encodable: APIResponse(data: data, message: message))
    }

    static func created<T: Encodable>(_ data: T, message: String = "Created") -> Response {
        Response(status: .created, encodable: APIResponse(data: data, message: message))
    }

    static func noContent() -> Response {
        var h = HTTPHeaders()
        h.add(name: "Content-Length", value: "0")
        return Response(status: .noContent, headers: h, body: nil)
    }

    private init(status: HTTPResponseStatus, headers: HTTPHeaders, body: Data?) {
        self.status = status
        self.headers = headers
        self.body = body
    }
}

struct APIResponse<T: Encodable>: Encodable {
    let data: T
    let message: String
}

struct APIErrorResponse: Encodable {
    let error: String
    let statusCode: Int
}
