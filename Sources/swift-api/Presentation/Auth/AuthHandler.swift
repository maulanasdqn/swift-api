struct AuthHandler: Sendable {
    let state: AppState

    func login(_ req: Request) async throws -> Response {
        let dto = try req.decode(AuthLoginRequest.self)
        let tokens = try await LoginUseCase(
            userRepo: state.userRepository,
            passwordService: state.passwordService,
            jwtService: state.jwtService
        ).execute(email: dto.email, password: dto.password)

        return Response.ok(AuthTokenResponse(
            accessToken: tokens.accessToken,
            refreshToken: tokens.refreshToken,
            user: UserResponse(from: tokens.user)
        ))
    }

    func register(_ req: Request) async throws -> Response {
        let dto = try req.decode(AuthRegisterRequest.self)
        let tokens = try await RegisterUseCase(
            userRepo: state.userRepository,
            passwordService: state.passwordService,
            jwtService: state.jwtService
        ).execute(email: dto.email, password: dto.password, fullName: dto.fullName)

        return Response.created(AuthTokenResponse(
            accessToken: tokens.accessToken,
            refreshToken: tokens.refreshToken,
            user: UserResponse(from: tokens.user)
        ))
    }

    func me(_ req: Request) async throws -> Response {
        guard let userId = req.userId else {
            throw AppError.unauthorized("Not authenticated")
        }
        guard let user = try await state.userRepository.findById(userId) else {
            throw AppError.notFound("User not found")
        }
        return Response.ok(UserResponse(from: user))
    }
}
