struct RoleResponse: Encodable, Sendable {
    let id: String
    let name: String
    let slug: String
    let description: String
    let createdAt: String
    let updatedAt: String

    init(from role: Role) {
        self.id = role.id
        self.name = role.name
        self.slug = role.slug
        self.description = role.description
        self.createdAt = role.createdAt
        self.updatedAt = role.updatedAt
    }
}

struct CreateRoleRequest: Decodable, Sendable {
    let name: String
    let slug: String
    let description: String
}

struct UpdateRoleRequest: Decodable, Sendable {
    let name: String?
    let description: String?
}
