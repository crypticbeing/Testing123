import Foundation
import SwiftUI

/// A brand you manage. You handle 8 of these simultaneously.
struct Brand: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    /// Hex color used to visually distinguish this brand across the app.
    var accentColorHex: String
    var designerIds: [UUID]
    var isArchived: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        accentColorHex: String = "#007AFF",
        designerIds: [UUID] = [],
        isArchived: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.accentColorHex = accentColorHex
        self.designerIds = designerIds
        self.isArchived = isArchived
        self.createdAt = createdAt
    }

    var accentColor: Color {
        Color(hex: accentColorHex) ?? .accentColor
    }
}
