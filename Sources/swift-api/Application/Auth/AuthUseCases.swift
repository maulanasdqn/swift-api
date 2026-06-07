import Foundation

struct LoginUseCase: Sendable {
    let userRepo: any UserRepository
    let passwordService: any PasswordServiceProtocol
    let jwtService: any TokenServiceProtocol

    func execute(email: String, password: String) async throws -> AuthTokens {
        guard let user = try await userRepo.findByEmail(email) else {
            throw AppError.unauthorized("Invalid email or password")
        }
        guard try passwordService.verify(password, against: user.passwordHash) else {
            throw AppError.unauthorized("Invalid email or password")
        }
        guard user.isActive else {
            throw AppError.forbidden("Account is deactivated")
        }
        let accessToken = try jwtService.signAccess(userId: user.id)
        let refreshToken = try jwtService.signRefresh(userId: user.id)
        return AuthTokens(accessToken: accessToken, refreshToken: refreshToken, user: user)
    }
}

struct RegisterUseCase: Sendable {
    let userRepo: any UserRepository
    let passwordService: any PasswordServiceProtocol
    let jwtService: any TokenServiceProtocol

    func execute(email: String, password: String, fullName: String) async throws -> AuthTokens {
        if let _ = try await userRepo.findByEmail(email) {
            throw AppError.conflict("Email is already in use")
        }
        let hash = try passwordService.hash(password)
        let newUser = NewUser(
            id: UUID().uuidString,
            email: email,
            fullName: fullName,
            passwordHash: hash
        )
        let user = try await userRepo.create(newUser)
        let accessToken = try jwtService.signAccess(userId: user.id)
        let refreshToken = try jwtService.signRefresh(userId: user.id)
        return AuthTokens(accessToken: accessToken, refreshToken: refreshToken, user: user)
    }
}

struct AuthTokens: Sendable {
    let accessToken: String
    let refreshToken: String
    let user: User
}
