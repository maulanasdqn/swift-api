struct RoleHandler: Sendable {
    let state: AppState

    func list(_ req: Request) async throws -> Response {
        let (page, perPage) = req.paginationParams()
        let result = try await ListRolesUseCase(roleRepo: state.roleRepository)
            .execute(page: page, perPage: perPage)
        let dto = PaginatedResponse(data: result.data.map(RoleResponse.init), meta: result.meta)
        return Response.ok(dto)
    }

    func detail(_ req: Request) async throws -> Response {
        let id = try requireParam(req, "id")
        let role = try await GetRoleUseCase(roleRepo: state.roleRepository).execute(id: id)
        return Response.ok(RoleResponse(from: role))
    }

    func create(_ req: Request) async throws -> Response {
        let dto = try req.decode(CreateRoleRequest.self)
        let role = try await CreateRoleUseCase(roleRepo: state.roleRepository)
            .execute(name: dto.name, slug: dto.slug, description: dto.description)
        return Response.created(RoleResponse(from: role))
    }

    func update(_ req: Request) async throws -> Response {
        let id = try requireParam(req, "id")
        let dto = try req.decode(UpdateRoleRequest.self)
        let role = try await UpdateRoleUseCase(roleRepo: state.roleRepository)
            .execute(id: id, name: dto.name, description: dto.description)
        return Response.ok(RoleResponse(from: role))
    }

    func delete(_ req: Request) async throws -> Response {
        let id = try requireParam(req, "id")
        try await DeleteRoleUseCase(roleRepo: state.roleRepository).execute(id: id)
        return Response.noContent()
    }

    func attachPermission(_ req: Request) async throws -> Response {
        let roleId = try requireParam(req, "roleId")
        let permissionId = try requireParam(req, "permissionId")
        try await AttachPermissionToRoleUseCase(
            roleRepo: state.roleRepository,
            permissionRepo: state.permissionRepository
        ).execute(roleId: roleId, permissionId: permissionId)
        return Response.ok(EmptyResponse(), message: "Permission attached")
    }

    func detachPermission(_ req: Request) async throws -> Response {
        let roleId = try requireParam(req, "roleId")
        let permissionId = try requireParam(req, "permissionId")
        try await DetachPermissionFromRoleUseCase(roleRepo: state.roleRepository)
            .execute(roleId: roleId, permissionId: permissionId)
        return Response.ok(EmptyResponse(), message: "Permission detached")
    }
}

private func requireParam(_ req: Request, _ key: String) throws -> String {
    guard let value = req.pathParams[key] else {
        throw AppError.badRequest("Missing path parameter: \(key)")
    }
    return value
}
