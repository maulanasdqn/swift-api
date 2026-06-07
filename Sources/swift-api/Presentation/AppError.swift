import NIOHTTP1

enum AppError: Error, Sendable {
    case badRequest(String)
    case unauthorized(String)
    case forbidden(String)
    case notFound(String)
    case conflict(String)
    case internalError(String)

    var httpStatus: HTTPResponseStatus {
        switch self {
        case .badRequest: .badRequest
        case .unauthorized: .unauthorized
        case .forbidden: .forbidden
        case .notFound: .notFound
        case .conflict: .conflict
        case .internalError: .internalServerError
        }
    }

    var message: String {
        switch self {
        case .badRequest(let m), .unauthorized(let m), .forbidden(let m),
             .notFound(let m), .conflict(let m), .internalError(let m):
            return m
        }
    }

    func toResponse() -> Response {
        Response(
            status: httpStatus,
            encodable: APIErrorResponse(error: message, statusCode: Int(httpStatus.code))
        )
    }
}

extension RepositoryError {
    func toAppError() -> AppError {
        switch self {
        case .notFound: .notFound("Resource not found")
        case .conflict(let m): .conflict(m)
        case .database(let m): .internalError("Database error: \(m)")
        }
    }
}
