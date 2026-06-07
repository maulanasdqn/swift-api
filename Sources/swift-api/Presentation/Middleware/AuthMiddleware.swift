struct AuthMiddleware: Middleware {
    let jwtService: any TokenServiceProtocol

    func handle(_ request: Request, next: @Sendable (Request) async throws -> Response) async throws -> Response {
        guard let authHeader = request.headers.first(name: "Authorization"),
              authHeader.hasPrefix("Bearer ") else {
            throw AppError.unauthorized("Missing or invalid Authorization header")
        }
        let token = String(authHeader.dropFirst(7))
        do {
            let payload = try jwtService.verifyAccess(token)
            var authedRequest = request
            authedRequest.userId = payload.sub
            return try await next(authedRequest)
        } catch let e as JWTServiceError {
            switch e {
            case .expired: throw AppError.unauthorized("Token has expired")
            default: throw AppError.unauthorized("Invalid token")
            }
        }
    }
}
