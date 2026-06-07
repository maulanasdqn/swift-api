import Foundation

struct ListRolesUseCase: Sendable {
    let roleRepo: any RoleRepository

    func execute(page: Int, perPage: Int) async throws -> PaginatedResponse<Role> {
        try await roleRepo.list(page: page, perPage: perPage)
    }
}

struct GetRoleUseCase: Sendable {
    let roleRepo: any RoleRepository

    func execute(id: String) async throws -> Role {
        guard let role = try await roleRepo.findById(id) else {
            throw AppError.notFound("Role not found")
        }
        return role
    }
}

struct CreateRoleUseCase: Sendable {
    let roleRepo: any RoleRepository

    func execute(name: String, slug: String, description: String) async throws -> Role {
        if let _ = try await roleRepo.findBySlug(slug) {
            throw AppError.conflict("Role with slug '\(slug)' already exists")
        }
        return try await roleRepo.create(NewRole(
            id: UUID().uuidString,
            name: name,
            slug: slug,
            description: description
        ))
    }
}

struct UpdateRoleUseCase: Sendable {
    let roleRepo: any RoleRepository

    func execute(id: String, name: String?, description: String?) async throws -> Role {
        guard let _ = try await roleRepo.findById(id) else {
            throw AppError.notFound("Role not found")
        }
        return try await roleRepo.update(id, patch: RolePatch(name: name, description: description))
    }
}

struct DeleteRoleUseCase: Sendable {
    let roleRepo: any RoleRepository

    func execute(id: String) async throws {
        guard let _ = try await roleRepo.findById(id) else {
            throw AppError.notFound("Role not found")
        }
        try await roleRepo.delete(id)
    }
}

struct AssignRoleToUserUseCase: Sendable {
    let roleRepo: any RoleRepository
    let userRepo: any UserRepository

    func execute(roleId: String, userId: String) async throws {
        guard let _ = try await roleRepo.findById(roleId) else {
            throw AppError.notFound("Role not found")
        }
        guard let _ = try await userRepo.findById(userId) else {
            throw AppError.notFound("User not found")
        }
        try await roleRepo.assignToUser(roleId: roleId, userId: userId)
    }
}

struct RemoveRoleFromUserUseCase: Sendable {
    let roleRepo: any RoleRepository

    func execute(roleId: String, userId: String) async throws {
        try await roleRepo.removeFromUser(roleId: roleId, userId: userId)
    }
}

struct AttachPermissionToRoleUseCase: Sendable {
    let roleRepo: any RoleRepository
    let permissionRepo: any PermissionRepository

    func execute(roleId: String, permissionId: String) async throws {
        guard let _ = try await roleRepo.findById(roleId) else {
            throw AppError.notFound("Role not found")
        }
        guard let _ = try await permissionRepo.findById(permissionId) else {
            throw AppError.notFound("Permission not found")
        }
        try await roleRepo.attachPermission(roleId: roleId, permissionId: permissionId)
    }
}

struct DetachPermissionFromRoleUseCase: Sendable {
    let roleRepo: any RoleRepository

    func execute(roleId: String, permissionId: String) async throws {
        try await roleRepo.detachPermission(roleId: roleId, permissionId: permissionId)
    }
}
