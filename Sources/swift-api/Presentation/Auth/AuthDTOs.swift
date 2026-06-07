struct AuthLoginRequest: Decodable, Sendable {
    let email: String
    let password: String
}

struct AuthRegisterRequest: Decodable, Sendable {
    let email: String
    let password: String
    let fullName: String
}

struct AuthTokenResponse: Encodable, Sendable {
    let accessToken: String
    let refreshToken: String
    let user: UserResponse
}
