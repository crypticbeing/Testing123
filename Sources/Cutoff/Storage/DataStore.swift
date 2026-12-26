import Foundation

/// Persists AppData to a JSON file in Application Support.
actor DataStore {
    static let shared = DataStore()

    private let fileURL: URL

    private init() {
        let support = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!
        let appDir = support.appendingPathComponent("MyMacApp", isDirectory: true)
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        self.fileURL = appDir.appendingPathComponent("data.json")
    }

    func load() async throws -> AppData {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return AppData()
        }
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode(AppData.self, from: data)
    }

    func save(_ appData: AppData) async throws {
        let data = try JSONEncoder().encode(appData)
        try data.write(to: fileURL, options: [.atomic])
    }
}
