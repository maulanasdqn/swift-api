import Crypto
import Foundation

struct PasswordService: PasswordServiceProtocol, Sendable {
    func hash(_ password: String) throws -> String {
        var saltBytes = [UInt8](repeating: 0, count: 32)
        for i in saltBytes.indices {
            saltBytes[i] = UInt8.random(in: 0...255)
        }
        let salt = Data(saltBytes)
        let key = SymmetricKey(data: salt)
        let mac = HMAC<SHA256>.authenticationCode(for: Data(password.utf8), using: key)
        return "\(salt.base64EncodedString()).\(Data(mac).base64EncodedString())"
    }

    func verify(_ password: String, against stored: String) throws -> Bool {
        let parts = stored.split(separator: ".", maxSplits: 1).map(String.init)
        guard parts.count == 2, let saltData = Data(base64Encoded: parts[0]) else {
            return false
        }
        let key = SymmetricKey(data: saltData)
        let mac = HMAC<SHA256>.authenticationCode(for: Data(password.utf8), using: key)
        return Data(mac).base64EncodedString() == parts[1]
    }
}
