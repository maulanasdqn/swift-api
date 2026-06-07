import Foundation

struct RoleD1Repository: RoleRepository, Sendable {
    let d1: D1Client

    func findById(_ id: String) async throws -> Role? {
        do {
            let row = try await d1.queryOne("SELECT * FROM roles WHERE id = ? LIMIT 1", params: [.text(id)])
            return row.map(mapRole)
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func findBySlug(_ slug: String) async throws -> Role? {
        do {
            let row = try await d1.queryOne("SELECT * FROM roles WHERE slug = ? LIMIT 1", params: [.text(slug)])
            return row.map(mapRole)
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func create(_ role: NewRole) async throws -> Role {
        let now = ISO8601DateFormatter().string(from: .init())
        do {
            try await d1.execute(
                "INSERT INTO roles (id, name, slug, description, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)",
                params: [.text(role.id), .text(role.name), .text(role.slug), .text(role.description), .text(now), .text(now)]
            )
            guard let created = try await findById(role.id) else {
                throw RepositoryError.database("Insert succeeded but role not found")
            }
            return created
        } catch let e as RepositoryError { throw e
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func update(_ id: String, patch: RolePatch) async throws -> Role {
        let now = ISO8601DateFormatter().string(from: .init())
        var parts: [String] = []
        var params: [D1Param] = []

        if let name = patch.name { parts.append("name = ?"); params.append(.text(name)) }
        if let desc = patch.description { parts.append("description = ?"); params.append(.text(desc)) }
        parts.append("updated_at = ?"); params.append(.text(now))
        params.append(.text(id))

        do {
            try await d1.execute("UPDATE roles SET \(parts.joined(separator: ", ")) WHERE id = ?", params: params)
            guard let updated = try await findById(id) else { throw RepositoryError.notFound }
            return updated
        } catch let e as RepositoryError { throw e
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func delete(_ id: String) async throws {
        do { try await d1.execute("DELETE FROM roles WHERE id = ?", params: [.text(id)])
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func list(page: Int, perPage: Int) async throws -> PaginatedResponse<Role> {
        let offset = (page - 1) * perPage
        do {
            let countRows = try await d1.query("SELECT COUNT(*) as cnt FROM roles")
            let dataRows = try await d1.query(
                "SELECT * FROM roles ORDER BY name ASC LIMIT ? OFFSET ?",
                params: [.int(perPage), .int(offset)]
            )
            let total = countRows.first?["cnt"]?.int ?? 0
            return PaginatedResponse(data: dataRows.map(mapRole), meta: PaginationMeta(page: page, perPage: perPage, total: total))
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func assignToUser(roleId: String, userId: String) async throws {
        do {
            try await d1.execute(
                "INSERT OR IGNORE INTO user_roles (user_id, role_id) VALUES (?, ?)",
                params: [.text(userId), .text(roleId)]
            )
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func removeFromUser(roleId: String, userId: String) async throws {
        do {
            try await d1.execute(
                "DELETE FROM user_roles WHERE user_id = ? AND role_id = ?",
                params: [.text(userId), .text(roleId)]
            )
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func forUser(_ userId: String) async throws -> [Role] {
        do {
            let rows = try await d1.query(
                "SELECT r.* FROM roles r INNER JOIN user_roles ur ON r.id = ur.role_id WHERE ur.user_id = ?",
                params: [.text(userId)]
            )
            return rows.map(mapRole)
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func attachPermission(roleId: String, permissionId: String) async throws {
        do {
            try await d1.execute(
                "INSERT OR IGNORE INTO role_permissions (role_id, permission_id) VALUES (?, ?)",
                params: [.text(roleId), .text(permissionId)]
            )
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func detachPermission(roleId: String, permissionId: String) async throws {
        do {
            try await d1.execute(
                "DELETE FROM role_permissions WHERE role_id = ? AND permission_id = ?",
                params: [.text(roleId), .text(permissionId)]
            )
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    private func mapRole(_ row: [String: D1Value]) -> Role {
        Role(
            id: row.string("id") ?? "",
            name: row.string("name") ?? "",
            slug: row.string("slug") ?? "",
            description: row.string("description") ?? "",
            createdAt: row.string("created_at") ?? "",
            updatedAt: row.string("updated_at") ?? ""
        )
    }
}
