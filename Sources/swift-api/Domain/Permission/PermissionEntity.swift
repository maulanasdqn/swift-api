struct Permission: Sendable {
    let id: String
    let name: String
    let slug: String
    let description: String
    let createdAt: String
    let updatedAt: String
}

struct NewPermission: Sendable {
    let id: String
    let name: String
    let slug: String
    let description: String
}

struct PermissionPatch: Sendable {
    let name: String?
    let description: String?
}
