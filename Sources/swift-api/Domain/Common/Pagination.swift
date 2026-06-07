struct PaginatedResponse<T: Sendable>: Sendable {
    let data: [T]
    let meta: PaginationMeta
}

extension PaginatedResponse: Encodable where T: Encodable {}

struct PaginationMeta: Encodable, Sendable {
    let page: Int
    let perPage: Int
    let total: Int
    let totalPages: Int

    init(page: Int, perPage: Int, total: Int) {
        self.page = page
        self.perPage = perPage
        self.total = total
        self.totalPages = perPage > 0 ? (total + perPage - 1) / perPage : 0
    }
}
