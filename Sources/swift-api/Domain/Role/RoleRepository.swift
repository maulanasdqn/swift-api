protocol RoleRepository: Sendable {
    func findById(_ id: String) async throws -> Role?
    func findBySlug(_ slug: String) async throws -> Role?
    func create(_ role: NewRole) async throws -> Role
    func update(_ id: String, patch: RolePatch) async throws -> Role
    func delete(_ id: String) async throws
    func list(page: Int, perPage: Int) async throws -> PaginatedResponse<Role>
    func assignToUser(roleId: String, userId: String) async throws
    func removeFromUser(roleId: String, userId: String) async throws
    func forUser(_ userId: String) async throws -> [Role]
    func attachPermission(roleId: String, permissionId: String) async throws
    func detachPermission(roleId: String, permissionId: String) async throws
}
