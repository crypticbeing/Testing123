import Foundation
import SwiftUI

/// A visual reference: a screenshot, Pinterest pin, Basecamp attachment, etc.
struct ReferenceItem: Identifiable, Codable, Equatable {
    var id: UUID
    /// Human-readable title, e.g. "Pinterest — mood board for Brand X"
    var title: String
    /// Local file path or remote URL string.
    var url: String
    var brandId: UUID?
    var designerId: UUID?
    var tags: [String]
    var source: Source
    var notes: String
    var createdAt: Date

    enum Source: String, Codable, CaseIterable {
        case pinterest = "Pinterest"
        case basecamp = "Basecamp"
        case whatsapp = "WhatsApp"
        case local = "Local file"
        case other = "Other"
    }

    init(
        id: UUID = UUID(),
        title: String,
        url: String,
        brandId: UUID? = nil,
        designerId: UUID? = nil,
        tags: [String] = [],
        source: Source = .local,
        notes: String = "",
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.url = url
        self.brandId = brandId
        self.designerId = designerId
        self.tags = tags
        self.source = source
        self.notes = notes
        self.createdAt = createdAt
    }
}

extension ReferenceItem {
    /// A short display label derived from the URL/file path.
    var displayName: String {
        if !title.isEmpty { return title }
        if let url = URL(string: url), !url.lastPathComponent.isEmpty {
            return url.lastPathComponent
        }
        return url
    }
}
