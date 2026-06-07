protocol PasswordServiceProtocol: Sendable {
    func hash(_ password: String) throws -> String
    func verify(_ password: String, against hash: String) throws -> Bool
}

protocol TokenServiceProtocol: Sendable {
    func signAccess(userId: String) throws -> String
    func signRefresh(userId: String) throws -> String
    func verifyAccess(_ token: String) throws -> TokenPayload
}

struct TokenPayload: Sendable {
    let sub: String
    let exp: Int
}
