import Foundation

struct UserD1Repository: UserRepository, Sendable {
    let d1: D1Client

    func findById(_ id: String) async throws -> User? {
        do {
            let row = try await d1.queryOne(
                "SELECT * FROM users WHERE id = ? LIMIT 1",
                params: [.text(id)]
            )
            return row.map(mapUser)
        } catch {
            throw RepositoryError.database(error.localizedDescription)
        }
    }

    func findByEmail(_ email: String) async throws -> User? {
        do {
            let row = try await d1.queryOne(
                "SELECT * FROM users WHERE email = ? LIMIT 1",
                params: [.text(email)]
            )
            return row.map(mapUser)
        } catch {
            throw RepositoryError.database(error.localizedDescription)
        }
    }

    func create(_ user: NewUser) async throws -> User {
        let now = ISO8601DateFormatter().string(from: .init())
        do {
            try await d1.execute(
                "INSERT INTO users (id, email, full_name, password_hash, is_active, created_at, updated_at) VALUES (?, ?, ?, ?, 1, ?, ?)",
                params: [.text(user.id), .text(user.email), .text(user.fullName), .text(user.passwordHash), .text(now), .text(now)]
            )
            guard let created = try await findById(user.id) else {
                throw RepositoryError.database("Insert succeeded but user not found")
            }
            return created
        } catch let e as RepositoryError {
            throw e
        } catch {
            throw RepositoryError.database(error.localizedDescription)
        }
    }

    func update(_ id: String, patch: UserPatch) async throws -> User {
        let now = ISO8601DateFormatter().string(from: .init())
        var parts: [String] = []
        var params: [D1Param] = []

        if let fullName = patch.fullName {
            parts.append("full_name = ?")
            params.append(.text(fullName))
        }
        if let isActive = patch.isActive {
            parts.append("is_active = ?")
            params.append(.int(isActive ? 1 : 0))
        }
        parts.append("updated_at = ?")
        params.append(.text(now))
        params.append(.text(id))

        let sql = "UPDATE users SET \(parts.joined(separator: ", ")) WHERE id = ?"
        do {
            try await d1.execute(sql, params: params)
            guard let updated = try await findById(id) else {
                throw RepositoryError.notFound
            }
            return updated
        } catch let e as RepositoryError {
            throw e
        } catch {
            throw RepositoryError.database(error.localizedDescription)
        }
    }

    func delete(_ id: String) async throws {
        do {
            try await d1.execute("DELETE FROM users WHERE id = ?", params: [.text(id)])
        } catch {
            throw RepositoryError.database(error.localizedDescription)
        }
    }

    func list(page: Int, perPage: Int, search: String?) async throws -> PaginatedResponse<User> {
        let offset = (page - 1) * perPage
        do {
            let countRows: [[String: D1Value]]
            let dataRows: [[String: D1Value]]

            if let search, !search.isEmpty {
                let like = "%\(search)%"
                countRows = try await d1.query(
                    "SELECT COUNT(*) as cnt FROM users WHERE email LIKE ? OR full_name LIKE ?",
                    params: [.text(like), .text(like)]
                )
                dataRows = try await d1.query(
                    "SELECT * FROM users WHERE email LIKE ? OR full_name LIKE ? ORDER BY created_at DESC LIMIT ? OFFSET ?",
                    params: [.text(like), .text(like), .int(perPage), .int(offset)]
                )
            } else {
                countRows = try await d1.query("SELECT COUNT(*) as cnt FROM users")
                dataRows = try await d1.query(
                    "SELECT * FROM users ORDER BY created_at DESC LIMIT ? OFFSET ?",
                    params: [.int(perPage), .int(offset)]
                )
            }

            let total = countRows.first?["cnt"]?.int ?? 0
            let users = dataRows.map(mapUser)
            return PaginatedResponse(data: users, meta: PaginationMeta(page: page, perPage: perPage, total: total))
        } catch {
            throw RepositoryError.database(error.localizedDescription)
        }
    }

    private func mapUser(_ row: [String: D1Value]) -> User {
        User(
            id: row.string("id") ?? "",
            email: row.string("email") ?? "",
            fullName: row.string("full_name") ?? "",
            passwordHash: row.string("password_hash") ?? "",
            isActive: row.bool("is_active"),
            createdAt: row.string("created_at") ?? "",
            updatedAt: row.string("updated_at") ?? ""
        )
    }
}
