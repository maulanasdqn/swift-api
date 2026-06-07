struct UserResponse: Encodable, Sendable {
    let id: String
    let email: String
    let fullName: String
    let isActive: Bool
    let createdAt: String
    let updatedAt: String

    init(from user: User) {
        self.id = user.id
        self.email = user.email
        self.fullName = user.fullName
        self.isActive = user.isActive
        self.createdAt = user.createdAt
        self.updatedAt = user.updatedAt
    }
}

struct CreateUserRequest: Decodable, Sendable {
    let email: String
    let fullName: String
    let password: String
}

struct UpdateUserRequest: Decodable, Sendable {
    let fullName: String?
    let isActive: Bool?
}
