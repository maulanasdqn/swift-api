struct User: Sendable {
    let id: String
    let email: String
    let fullName: String
    let passwordHash: String
    let isActive: Bool
    let createdAt: String
    let updatedAt: String
}

struct NewUser: Sendable {
    let id: String
    let email: String
    let fullName: String
    let passwordHash: String
}

struct UserPatch: Sendable {
    let fullName: String?
    let isActive: Bool?
}
