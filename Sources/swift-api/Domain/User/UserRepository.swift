protocol UserRepository: Sendable {
    func findById(_ id: String) async throws -> User?
    func findByEmail(_ email: String) async throws -> User?
    func create(_ user: NewUser) async throws -> User
    func update(_ id: String, patch: UserPatch) async throws -> User
    func delete(_ id: String) async throws
    func list(page: Int, perPage: Int, search: String?) async throws -> PaginatedResponse<User>
}
