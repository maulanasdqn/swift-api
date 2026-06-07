# swift-api

A REST API written in Swift using raw SwiftNIO and Cloudflare D1. No web framework. Clean architecture modeled after [axum-clean-architecture](https://github.com/maulanasdqn/axum-clean-architecture).

## Stack

- **HTTP server** - SwiftNIO (NIOCore, NIOPosix, NIOHTTP1) with NIOAsyncChannel
- **Database** - Cloudflare D1 via REST API
- **Auth** - HS256 JWT (manual implementation), HMAC-SHA256 password hashing
- **Dependencies** - swift-nio, async-http-client, swift-crypto

## Architecture

```
Domain          entities + repository protocols + auth port protocols
Application     use-case structs, one per operation
Infrastructure  D1 repositories, JWTService, PasswordService
Presentation    HTTP handlers, DTOs, middleware, route registration
```

No framework imports in Domain or Application layers. Dependencies flow inward only.

## Requirements

- Swift 6.0+
- macOS 14+
- A Cloudflare account with D1 enabled
- `wrangler` CLI (for running migrations)

## Environment Variables

| Variable | Required | Default | Description |
|---|---|---|---|
| `CF_ACCOUNT_ID` | yes | - | Cloudflare account ID |
| `CF_DATABASE_ID` | yes | - | D1 database ID |
| `CF_API_TOKEN` | yes | - | Cloudflare API token with D1 write access |
| `JWT_SECRET` | yes | - | Secret key for signing JWT tokens |
| `JWT_ACCESS_EXPIRY` | no | 900 | Access token lifetime in seconds |
| `JWT_REFRESH_EXPIRY` | no | 604800 | Refresh token lifetime in seconds |
| `HOST` | no | 127.0.0.1 | Bind address |
| `PORT` | no | 8080 | Listen port |

## Setup

```bash
# Create a D1 database
wrangler d1 create swift-api-db

# Run migrations
wrangler d1 execute swift-api-db --file=Migrations/schema.sql

# Set environment variables
export CF_ACCOUNT_ID=your_account_id
export CF_DATABASE_ID=your_database_id
export CF_API_TOKEN=your_api_token
export JWT_SECRET=your_secret_key

# Build and run
swift run
```

## API

### Auth

```
POST   /api/v1/auth/login      { email, password }
POST   /api/v1/auth/register   { email, password, fullName }
GET    /api/v1/auth/me         requires Bearer token
```

### Users

```
GET    /api/v1/users
POST   /api/v1/users                        { email, fullName, password }
GET    /api/v1/users/:id
PATCH  /api/v1/users/:id                    { fullName?, isActive? }
DELETE /api/v1/users/:id
POST   /api/v1/users/:userId/roles/:roleId
DELETE /api/v1/users/:userId/roles/:roleId
```

### Roles

```
GET    /api/v1/roles
POST   /api/v1/roles                                    { name, slug, description }
GET    /api/v1/roles/:id
PATCH  /api/v1/roles/:id                                { name?, description? }
DELETE /api/v1/roles/:id
POST   /api/v1/roles/:roleId/permissions/:permissionId
DELETE /api/v1/roles/:roleId/permissions/:permissionId
```

### Permissions

```
GET    /api/v1/permissions
POST   /api/v1/permissions          { name, slug, description }
GET    /api/v1/permissions/:id
PATCH  /api/v1/permissions/:id      { name?, description? }
DELETE /api/v1/permissions/:id
```

All routes except `/health`, `/api/v1/auth/login`, and `/api/v1/auth/register` require an `Authorization: Bearer <token>` header.

### Pagination

List endpoints accept `?page=1&per_page=20` query parameters. Response shape:

```json
{
  "data": [...],
  "message": "Success",
  "meta": {
    "page": 1,
    "perPage": 20,
    "total": 100,
    "totalPages": 5
  }
}
```

## Project Structure

```
Sources/swift-api/
  EntryPoint.swift
  Config/
    Environment.swift
  HTTP/
    HTTPServer.swift
    Router.swift
    Request.swift
    Response.swift
  Domain/
    Common/          Pagination.swift, RepositoryError.swift
    User/            UserEntity.swift, UserRepository.swift
    Role/            RoleEntity.swift, RoleRepository.swift
    Permission/      PermissionEntity.swift, PermissionRepository.swift
    Auth/            AuthPorts.swift
  Application/
    Auth/            AuthUseCases.swift
    User/            UserUseCases.swift
    Role/            RoleUseCases.swift
    Permission/      PermissionUseCases.swift
  Infrastructure/
    D1/              D1Client.swift, D1Models.swift
    Repository/      UserD1Repository.swift, RoleD1Repository.swift, PermissionD1Repository.swift
    Auth/            JWTService.swift, PasswordService.swift
  Presentation/
    AppState.swift
    AppError.swift
    Routes.swift
    Middleware/      AuthMiddleware.swift
    Auth/            AuthHandler.swift, AuthDTOs.swift
    User/            UserHandler.swift, UserDTOs.swift
    Role/            RoleHandler.swift, RoleDTOs.swift
    Permission/      PermissionHandler.swift, PermissionDTOs.swift
  Extensions/
    Data+Base64URL.swift
Migrations/
  schema.sql
```
