enum RepositoryError: Error, Sendable {
    case notFound
    case conflict(String)
    case database(String)
}
