struct PermissionResponse: Encodable, Sendable {
    let id: String
    let name: String
    let slug: String
    let description: String
    let createdAt: String
    let updatedAt: String

    init(from permission: Permission) {
        self.id = permission.id
        self.name = permission.name
        self.slug = permission.slug
        self.description = permission.description
        self.createdAt = permission.createdAt
        self.updatedAt = permission.updatedAt
    }
}

struct CreatePermissionRequest: Decodable, Sendable {
    let name: String
    let slug: String
    let description: String
}

struct UpdatePermissionRequest: Decodable, Sendable {
    let name: String?
    let description: String?
}
