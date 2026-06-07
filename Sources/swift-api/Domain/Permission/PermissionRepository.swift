protocol PermissionRepository: Sendable {
    func findById(_ id: String) async throws -> Permission?
    func findBySlug(_ slug: String) async throws -> Permission?
    func create(_ permission: NewPermission) async throws -> Permission
    func update(_ id: String, patch: PermissionPatch) async throws -> Permission
    func delete(_ id: String) async throws
    func list(page: Int, perPage: Int) async throws -> PaginatedResponse<Permission>
    func forUser(_ userId: String) async throws -> [Permission]
    func forRole(_ roleId: String) async throws -> [Permission]
}
