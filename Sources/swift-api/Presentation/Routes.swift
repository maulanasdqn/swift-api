func buildRoutes(state: AppState) -> [Route] {
    let auth = AuthHandler(state: state)
    let users = UserHandler(state: state)
    let roles = RoleHandler(state: state)
    let permissions = PermissionHandler(state: state)
    let authMiddleware = AuthMiddleware(jwtService: state.jwtService)

    var r = RouteBuilder()

    // Health
    r.get("/health") { _ in Response(status: .ok, raw: #"{"status":"ok"}"#) }

    // Auth
    r.post("/api/v1/auth/login", handler: auth.login)
    r.post("/api/v1/auth/register", handler: auth.register)
    r.get("/api/v1/auth/me", middlewares: [authMiddleware], handler: auth.me)

    // Users
    r.get("/api/v1/users", middlewares: [authMiddleware], handler: users.list)
    r.post("/api/v1/users", middlewares: [authMiddleware], handler: users.create)
    r.get("/api/v1/users/:id", middlewares: [authMiddleware], handler: users.detail)
    r.patch("/api/v1/users/:id", middlewares: [authMiddleware], handler: users.update)
    r.delete("/api/v1/users/:id", middlewares: [authMiddleware], handler: users.delete)
    r.post("/api/v1/users/:userId/roles/:roleId", middlewares: [authMiddleware], handler: users.assignRole)
    r.delete("/api/v1/users/:userId/roles/:roleId", middlewares: [authMiddleware], handler: users.removeRole)

    // Roles
    r.get("/api/v1/roles", middlewares: [authMiddleware], handler: roles.list)
    r.post("/api/v1/roles", middlewares: [authMiddleware], handler: roles.create)
    r.get("/api/v1/roles/:id", middlewares: [authMiddleware], handler: roles.detail)
    r.patch("/api/v1/roles/:id", middlewares: [authMiddleware], handler: roles.update)
    r.delete("/api/v1/roles/:id", middlewares: [authMiddleware], handler: roles.delete)
    r.post("/api/v1/roles/:roleId/permissions/:permissionId", middlewares: [authMiddleware], handler: roles.attachPermission)
    r.delete("/api/v1/roles/:roleId/permissions/:permissionId", middlewares: [authMiddleware], handler: roles.detachPermission)

    // Permissions
    r.get("/api/v1/permissions", middlewares: [authMiddleware], handler: permissions.list)
    r.post("/api/v1/permissions", middlewares: [authMiddleware], handler: permissions.create)
    r.get("/api/v1/permissions/:id", middlewares: [authMiddleware], handler: permissions.detail)
    r.patch("/api/v1/permissions/:id", middlewares: [authMiddleware], handler: permissions.update)
    r.delete("/api/v1/permissions/:id", middlewares: [authMiddleware], handler: permissions.delete)

    return r.routes
}
