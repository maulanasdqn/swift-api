import NIOHTTP1

typealias Handler = @Sendable (Request) async throws -> Response

protocol Middleware: Sendable {
    func handle(_ request: Request, next: @Sendable (Request) async throws -> Response) async throws -> Response
}

struct Route: Sendable {
    let method: HTTPMethod
    let pattern: String
    let middlewares: [any Middleware]
    let handler: Handler
}

struct RouteBuilder: Sendable {
    private(set) var routes: [Route] = []

    mutating func get(_ pattern: String, middlewares: [any Middleware] = [], handler: @escaping Handler) {
        routes.append(Route(method: .GET, pattern: pattern, middlewares: middlewares, handler: handler))
    }

    mutating func post(_ pattern: String, middlewares: [any Middleware] = [], handler: @escaping Handler) {
        routes.append(Route(method: .POST, pattern: pattern, middlewares: middlewares, handler: handler))
    }

    mutating func put(_ pattern: String, middlewares: [any Middleware] = [], handler: @escaping Handler) {
        routes.append(Route(method: .PUT, pattern: pattern, middlewares: middlewares, handler: handler))
    }

    mutating func patch(_ pattern: String, middlewares: [any Middleware] = [], handler: @escaping Handler) {
        routes.append(Route(method: .PATCH, pattern: pattern, middlewares: middlewares, handler: handler))
    }

    mutating func delete(_ pattern: String, middlewares: [any Middleware] = [], handler: @escaping Handler) {
        routes.append(Route(method: .DELETE, pattern: pattern, middlewares: middlewares, handler: handler))
    }
}

struct Router: Sendable {
    let routes: [Route]

    func handle(_ request: Request) async -> Response {
        for route in routes {
            guard route.method == request.method else { continue }
            guard let params = matchPath(pattern: route.pattern, path: request.path) else { continue }

            var enriched = request
            enriched.pathParams = params

            do {
                let handler = applyMiddlewares(route.middlewares, to: route.handler)
                return try await handler(enriched)
            } catch let error as AppError {
                return error.toResponse()
            } catch {
                return AppError.internalError("Unexpected error: \(error)").toResponse()
            }
        }
        return AppError.notFound("Route \(request.method) \(request.path) not found").toResponse()
    }

    private func applyMiddlewares(_ middlewares: [any Middleware], to handler: @escaping Handler) -> Handler {
        middlewares.reversed().reduce(handler) { next, middleware in
            { request in try await middleware.handle(request, next: next) }
        }
    }

    private func matchPath(pattern: String, path: String) -> [String: String]? {
        let patternParts = pattern.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        let pathParts = path.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        guard patternParts.count == pathParts.count else { return nil }

        var params: [String: String] = [:]
        for (p, v) in zip(patternParts, pathParts) {
            if p.hasPrefix(":") {
                params[String(p.dropFirst())] = v
            } else if p != v {
                return nil
            }
        }
        return params
    }
}
