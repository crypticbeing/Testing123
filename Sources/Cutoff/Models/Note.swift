import Foundation

/// A quick captured note — thoughts, creative experiments, meeting bits.
struct Note: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var content: String
    var brandId: UUID?
    var tags: [String]
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        content: String,
        brandId: UUID? = nil,
        tags: [String] = [],
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.brandId = brandId
        self.tags = tags
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
