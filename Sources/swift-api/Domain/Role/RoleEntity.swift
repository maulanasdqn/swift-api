struct Role: Sendable {
    let id: String
    let name: String
    let slug: String
    let description: String
    let createdAt: String
    let updatedAt: String
}

struct NewRole: Sendable {
    let id: String
    let name: String
    let slug: String
    let description: String
}

struct RolePatch: Sendable {
    let name: String?
    let description: String?
}
