import Foundation

struct PermissionD1Repository: PermissionRepository, Sendable {
    let d1: D1Client

    func findById(_ id: String) async throws -> Permission? {
        do {
            let row = try await d1.queryOne("SELECT * FROM permissions WHERE id = ? LIMIT 1", params: [.text(id)])
            return row.map(mapPermission)
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func findBySlug(_ slug: String) async throws -> Permission? {
        do {
            let row = try await d1.queryOne("SELECT * FROM permissions WHERE slug = ? LIMIT 1", params: [.text(slug)])
            return row.map(mapPermission)
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func create(_ permission: NewPermission) async throws -> Permission {
        let now = ISO8601DateFormatter().string(from: .init())
        do {
            try await d1.execute(
                "INSERT INTO permissions (id, name, slug, description, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)",
                params: [.text(permission.id), .text(permission.name), .text(permission.slug), .text(permission.description), .text(now), .text(now)]
            )
            guard let created = try await findById(permission.id) else {
                throw RepositoryError.database("Insert succeeded but permission not found")
            }
            return created
        } catch let e as RepositoryError { throw e
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func update(_ id: String, patch: PermissionPatch) async throws -> Permission {
        let now = ISO8601DateFormatter().string(from: .init())
        var parts: [String] = []
        var params: [D1Param] = []

        if let name = patch.name { parts.append("name = ?"); params.append(.text(name)) }
        if let desc = patch.description { parts.append("description = ?"); params.append(.text(desc)) }
        parts.append("updated_at = ?"); params.append(.text(now))
        params.append(.text(id))

        do {
            try await d1.execute("UPDATE permissions SET \(parts.joined(separator: ", ")) WHERE id = ?", params: params)
            guard let updated = try await findById(id) else { throw RepositoryError.notFound }
            return updated
        } catch let e as RepositoryError { throw e
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func delete(_ id: String) async throws {
        do { try await d1.execute("DELETE FROM permissions WHERE id = ?", params: [.text(id)])
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func list(page: Int, perPage: Int) async throws -> PaginatedResponse<Permission> {
        let offset = (page - 1) * perPage
        do {
            let countRows = try await d1.query("SELECT COUNT(*) as cnt FROM permissions")
            let dataRows = try await d1.query(
                "SELECT * FROM permissions ORDER BY name ASC LIMIT ? OFFSET ?",
                params: [.int(perPage), .int(offset)]
            )
            let total = countRows.first?["cnt"]?.int ?? 0
            return PaginatedResponse(data: dataRows.map(mapPermission), meta: PaginationMeta(page: page, perPage: perPage, total: total))
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func forUser(_ userId: String) async throws -> [Permission] {
        do {
            let rows = try await d1.query(
                """
                SELECT DISTINCT p.* FROM permissions p
                INNER JOIN role_permissions rp ON p.id = rp.permission_id
                INNER JOIN user_roles ur ON rp.role_id = ur.role_id
                WHERE ur.user_id = ?
                """,
                params: [.text(userId)]
            )
            return rows.map(mapPermission)
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    func forRole(_ roleId: String) async throws -> [Permission] {
        do {
            let rows = try await d1.query(
                "SELECT p.* FROM permissions p INNER JOIN role_permissions rp ON p.id = rp.permission_id WHERE rp.role_id = ?",
                params: [.text(roleId)]
            )
            return rows.map(mapPermission)
        } catch { throw RepositoryError.database(error.localizedDescription) }
    }

    private func mapPermission(_ row: [String: D1Value]) -> Permission {
        Permission(
            id: row.string("id") ?? "",
            name: row.string("name") ?? "",
            slug: row.string("slug") ?? "",
            description: row.string("description") ?? "",
            createdAt: row.string("created_at") ?? "",
            updatedAt: row.string("updated_at") ?? ""
        )
    }
}
