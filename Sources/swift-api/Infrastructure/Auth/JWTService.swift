import Crypto
import Foundation

struct JWTService: TokenServiceProtocol, Sendable {
    let secret: String
    let accessExpiry: Int
    let refreshExpiry: Int

    func signAccess(userId: String) throws -> String {
        let now = Int(Date().timeIntervalSince1970)
        let payload = JWTClaims(sub: userId, exp: now + accessExpiry, iat: now, type: "access")
        return try sign(payload)
    }

    func signRefresh(userId: String) throws -> String {
        let now = Int(Date().timeIntervalSince1970)
        let payload = JWTClaims(sub: userId, exp: now + refreshExpiry, iat: now, type: "refresh")
        return try sign(payload)
    }

    func verifyAccess(_ token: String) throws -> TokenPayload {
        let claims = try verify(token)
        guard claims.type == "access" else {
            throw JWTServiceError.wrongTokenType
        }
        return TokenPayload(sub: claims.sub, exp: claims.exp)
    }

    private func sign(_ claims: JWTClaims) throws -> String {
        let header = #"{"alg":"HS256","typ":"JWT"}"#
        let headerB64 = Data(header.utf8).base64URLEncoded()
        let payloadData = try JSONEncoder().encode(claims)
        let payloadB64 = payloadData.base64URLEncoded()
        let signingInput = "\(headerB64).\(payloadB64)"
        let key = SymmetricKey(data: Data(secret.utf8))
        let mac = HMAC<SHA256>.authenticationCode(for: Data(signingInput.utf8), using: key)
        let sigB64 = Data(mac).base64URLEncoded()
        return "\(signingInput).\(sigB64)"
    }

    private func verify(_ token: String) throws -> JWTClaims {
        let parts = token.split(separator: ".").map(String.init)
        guard parts.count == 3 else { throw JWTServiceError.malformed }

        let signingInput = "\(parts[0]).\(parts[1])"
        let key = SymmetricKey(data: Data(secret.utf8))

        guard
            let sigData = Data(base64URLEncoded: parts[2]),
            HMAC<SHA256>.isValidAuthenticationCode(sigData, authenticating: Data(signingInput.utf8), using: key)
        else {
            throw JWTServiceError.invalidSignature
        }

        guard let payloadData = Data(base64URLEncoded: parts[1]) else {
            throw JWTServiceError.malformed
        }

        let claims = try JSONDecoder().decode(JWTClaims.self, from: payloadData)
        let now = Int(Date().timeIntervalSince1970)
        guard claims.exp > now else { throw JWTServiceError.expired }

        return claims
    }
}

private struct JWTClaims: Codable {
    let sub: String
    let exp: Int
    let iat: Int
    let type: String
}

enum JWTServiceError: Error {
    case malformed
    case invalidSignature
    case expired
    case wrongTokenType
}
