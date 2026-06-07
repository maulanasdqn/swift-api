struct UserHandler: Sendable {
    let state: AppState

    func list(_ req: Request) async throws -> Response {
        let (page, perPage) = req.paginationParams()
        let search = req.queryParam("search")
        let result = try await ListUsersUseCase(userRepo: state.userRepository)
            .execute(page: page, perPage: perPage, search: search)
        let dto = PaginatedResponse(data: result.data.map(UserResponse.init), meta: result.meta)
        return Response.ok(dto)
    }

    func detail(_ req: Request) async throws -> Response {
        let id = try requirePathParam(req, "id")
        let user = try await GetUserUseCase(userRepo: state.userRepository).execute(id: id)
        return Response.ok(UserResponse(from: user))
    }

    func create(_ req: Request) async throws -> Response {
        let dto = try req.decode(CreateUserRequest.self)
        let user = try await CreateUserUseCase(
            userRepo: state.userRepository,
            passwordService: state.passwordService
        ).execute(email: dto.email, fullName: dto.fullName, password: dto.password)
        return Response.created(UserResponse(from: user))
    }

    func update(_ req: Request) async throws -> Response {
        let id = try requirePathParam(req, "id")
        let dto = try req.decode(UpdateUserRequest.self)
        let user = try await UpdateUserUseCase(userRepo: state.userRepository)
            .execute(id: id, fullName: dto.fullName, isActive: dto.isActive)
        return Response.ok(UserResponse(from: user))
    }

    func delete(_ req: Request) async throws -> Response {
        let id = try requirePathParam(req, "id")
        try await DeleteUserUseCase(userRepo: state.userRepository).execute(id: id)
        return Response.noContent()
    }

    func assignRole(_ req: Request) async throws -> Response {
        let userId = try requirePathParam(req, "userId")
        let roleId = try requirePathParam(req, "roleId")
        try await AssignRoleToUserUseCase(
            roleRepo: state.roleRepository,
            userRepo: state.userRepository
        ).execute(roleId: roleId, userId: userId)
        return Response.ok(EmptyResponse(), message: "Role assigned")
    }

    func removeRole(_ req: Request) async throws -> Response {
        let userId = try requirePathParam(req, "userId")
        let roleId = try requirePathParam(req, "roleId")
        try await RemoveRoleFromUserUseCase(roleRepo: state.roleRepository)
            .execute(roleId: roleId, userId: userId)
        return Response.ok(EmptyResponse(), message: "Role removed")
    }
}

private func requirePathParam(_ req: Request, _ key: String) throws -> String {
    guard let value = req.pathParams[key] else {
        throw AppError.badRequest("Missing path parameter: \(key)")
    }
    return value
}

struct EmptyResponse: Encodable {}
