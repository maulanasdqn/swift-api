struct PermissionHandler: Sendable {
    let state: AppState

    func list(_ req: Request) async throws -> Response {
        let (page, perPage) = req.paginationParams()
        let result = try await ListPermissionsUseCase(permissionRepo: state.permissionRepository)
            .execute(page: page, perPage: perPage)
        let dto = PaginatedResponse(data: result.data.map(PermissionResponse.init), meta: result.meta)
        return Response.ok(dto)
    }

    func detail(_ req: Request) async throws -> Response {
        let id = try requireParam(req, "id")
        let perm = try await GetPermissionUseCase(permissionRepo: state.permissionRepository).execute(id: id)
        return Response.ok(PermissionResponse(from: perm))
    }

    func create(_ req: Request) async throws -> Response {
        let dto = try req.decode(CreatePermissionRequest.self)
        let perm = try await CreatePermissionUseCase(permissionRepo: state.permissionRepository)
            .execute(name: dto.name, slug: dto.slug, description: dto.description)
        return Response.created(PermissionResponse(from: perm))
    }

    func update(_ req: Request) async throws -> Response {
        let id = try requireParam(req, "id")
        let dto = try req.decode(UpdatePermissionRequest.self)
        let perm = try await UpdatePermissionUseCase(permissionRepo: state.permissionRepository)
            .execute(id: id, name: dto.name, description: dto.description)
        return Response.ok(PermissionResponse(from: perm))
    }

    func delete(_ req: Request) async throws -> Response {
        let id = try requireParam(req, "id")
        try await DeletePermissionUseCase(permissionRepo: state.permissionRepository).execute(id: id)
        return Response.noContent()
    }
}

private func requireParam(_ req: Request, _ key: String) throws -> String {
    guard let value = req.pathParams[key] else {
        throw AppError.badRequest("Missing path parameter: \(key)")
    }
    return value
}
