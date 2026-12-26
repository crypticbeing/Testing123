import Foundation

/// A follow-up item: something to remember, chase down, or review.
struct FollowUp: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var notes: String
    var brandId: UUID?
    var designerId: UUID?
    var referenceId: UUID?
    var status: Status
    var priority: Priority
    var dueDate: Date?
    var createdAt: Date
    var completedAt: Date?

    enum Status: String, Codable, CaseIterable {
        case open = "Open"
        case inProgress = "In Progress"
        case review = "Ready for Review"
        case done = "Done"
    }

    enum Priority: String, Codable, CaseIterable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        case urgent = "Urgent"

        var color: Color {
            switch self {
            case .low: return .secondary
            case .medium: return .blue
            case .high: return .orange
            case .urgent: return .red
            }
        }
    }

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        brandId: UUID? = nil,
        designerId: UUID? = nil,
        referenceId: UUID? = nil,
        status: Status = .open,
        priority: Priority = .medium,
        dueDate: Date? = nil,
        createdAt: Date = .now,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.brandId = brandId
        self.designerId = designerId
        self.referenceId = referenceId
        self.status = status
        self.priority = priority
        self.dueDate = dueDate
        self.createdAt = createdAt
        self.completedAt = completedAt
    }

    var isOverdue: Bool {
        guard let dueDate, status != .done else { return false }
        return dueDate < .now
    }
}
