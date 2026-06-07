import AsyncHTTPClient
import NIOCore
import NIOPosix

@main
struct App {
    static func main() async throws {
        let env = try Environment.load()

        let httpClient = HTTPClient(eventLoopGroupProvider: .singleton)

        let d1 = D1Client(
            accountId: env.cfAccountId,
            databaseId: env.cfDatabaseId,
            apiToken: env.cfApiToken,
            httpClient: httpClient
        )

        let state = AppState(
            userRepository: UserD1Repository(d1: d1),
            roleRepository: RoleD1Repository(d1: d1),
            permissionRepository: PermissionD1Repository(d1: d1),
            passwordService: PasswordService(),
            jwtService: JWTService(
                secret: env.jwtSecret,
                accessExpiry: env.jwtAccessExpiry,
                refreshExpiry: env.jwtRefreshExpiry
            )
        )

        let routes = buildRoutes(state: state)
        let router = Router(routes: routes)
        let server = HTTPServer(host: env.host, port: env.port, router: router)

        print("Starting swift-api on \(env.host):\(env.port)")
        do {
            try await server.run()
        } catch {
            try await httpClient.shutdown()
            throw error
        }
        try await httpClient.shutdown()
    }
}
