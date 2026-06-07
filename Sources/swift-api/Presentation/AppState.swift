struct AppState: Sendable {
    let userRepository: any UserRepository
    let roleRepository: any RoleRepository
    let permissionRepository: any PermissionRepository
    let passwordService: any PasswordServiceProtocol
    let jwtService: any TokenServiceProtocol
}
