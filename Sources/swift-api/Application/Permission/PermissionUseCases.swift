import Foundation

struct ListPermissionsUseCase: Sendable {
    let permissionRepo: any PermissionRepository

    func execute(page: Int, perPage: Int) async throws -> PaginatedResponse<Permission> {
        try await permissionRepo.list(page: page, perPage: perPage)
    }
}

struct GetPermissionUseCase: Sendable {
    let permissionRepo: any PermissionRepository

    func execute(id: String) async throws -> Permission {
        guard let perm = try await permissionRepo.findById(id) else {
            throw AppError.notFound("Permission not found")
        }
        return perm
    }
}

struct CreatePermissionUseCase: Sendable {
    let permissionRepo: any PermissionRepository

    func execute(name: String, slug: String, description: String) async throws -> Permission {
        if let _ = try await permissionRepo.findBySlug(slug) {
            throw AppError.conflict("Permission with slug '\(slug)' already exists")
        }
        return try await permissionRepo.create(NewPermission(
            id: UUID().uuidString,
            name: name,
            slug: slug,
            description: description
        ))
    }
}

struct UpdatePermissionUseCase: Sendable {
    let permissionRepo: any PermissionRepository

    func execute(id: String, name: String?, description: String?) async throws -> Permission {
        guard let _ = try await permissionRepo.findById(id) else {
            throw AppError.notFound("Permission not found")
        }
        return try await permissionRepo.update(id, patch: PermissionPatch(name: name, description: description))
    }
}

struct DeletePermissionUseCase: Sendable {
    let permissionRepo: any PermissionRepository

    func execute(id: String) async throws {
        guard let _ = try await permissionRepo.findById(id) else {
            throw AppError.notFound("Permission not found")
        }
        try await permissionRepo.delete(id)
    }
}
