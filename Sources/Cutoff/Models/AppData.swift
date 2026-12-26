import Foundation

/// The whole app database in one codable struct, persisted to a single JSON file.
struct AppData: Codable {
    var brands: [Brand] = []
    var designers: [Designer] = []
    var references: [ReferenceItem] = []
    var followUps: [FollowUp] = []
    var notes: [Note] = []

    init() {}
}
