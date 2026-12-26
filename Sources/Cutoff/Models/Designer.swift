import Foundation

/// A designer on your team (4 of them).
struct Designer: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var email: String
    var avatarInitials: String
    var isActive: Bool

    init(
        id: UUID = UUID(),
        name: String,
        email: String = "",
        avatarInitials: String = "",
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.avatarInitials = avatarInitials.isEmpty ? String(name.prefix(2).uppercased()) : avatarInitials
        self.isActive = isActive
    }
}
