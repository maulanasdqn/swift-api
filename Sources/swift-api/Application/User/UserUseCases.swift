import Foundation

struct ListUsersUseCase: Sendable {
    let userRepo: any UserRepository

    func execute(page: Int, perPage: Int, search: String?) async throws -> PaginatedResponse<User> {
        try await userRepo.list(page: page, perPage: perPage, search: search)
    }
}

struct GetUserUseCase: Sendable {
    let userRepo: any UserRepository

    func execute(id: String) async throws -> User {
        guard let user = try await userRepo.findById(id) else {
            throw AppError.notFound("User not found")
        }
        return user
    }
}

struct CreateUserUseCase: Sendable {
    let userRepo: any UserRepository
    let passwordService: any PasswordServiceProtocol

    func execute(email: String, fullName: String, password: String) async throws -> User {
        if let _ = try await userRepo.findByEmail(email) {
            throw AppError.conflict("Email is already in use")
        }
        let hash = try passwordService.hash(password)
        return try await userRepo.create(NewUser(
            id: UUID().uuidString,
            email: email,
            fullName: fullName,
            passwordHash: hash
        ))
    }
}

struct UpdateUserUseCase: Sendable {
    let userRepo: any UserRepository

    func execute(id: String, fullName: String?, isActive: Bool?) async throws -> User {
        guard let _ = try await userRepo.findById(id) else {
            throw AppError.notFound("User not found")
        }
        return try await userRepo.update(id, patch: UserPatch(fullName: fullName, isActive: isActive))
    }
}

struct DeleteUserUseCase: Sendable {
    let userRepo: any UserRepository

    func execute(id: String) async throws {
        guard let _ = try await userRepo.findById(id) else {
            throw AppError.notFound("User not found")
        }
        try await userRepo.delete(id)
    }
}
