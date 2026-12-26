import SwiftUI
import Foundation

/// Central view model: owns AppData, persists via DataStore, exposes collections to views.
@MainActor
class AppViewModel: ObservableObject {
    @Published private(set) var appData: AppData = AppData()

    private let store = DataStore.shared

    init() {
        Task {
            await load()
        }
    }

    func load() async {
        do {
            appData = try await store.load()
        } catch {
            appData = AppData()
            print("Failed to load data: \(error)")
        }
    }

    func save() async {
        do {
            try await store.save(appData)
        } catch {
            print("Failed to save data: \(error)")
        }
    }

    // MARK: - Brands

    var brands: [Brand] { appData.brands }

    func addBrand(_ brand: Brand) {
        appData.brands.append(brand)
        Task { await save() }
    }

    func updateBrand(_ brand: Brand) {
        guard let index = appData.brands.firstIndex(where: { $0.id == brand.id }) else { return }
        appData.brands[index] = brand
        Task { await save() }
    }

    func deleteBrand(_ brand: Brand) {
        appData.brands.removeAll { $0.id == brand.id }
        appData.references.removeAll { $0.brandId == brand.id }
        appData.followUps.removeAll { $0.brandId == brand.id }
        appData.notes.removeAll { $0.brandId == brand.id }
        Task { await save() }
    }

    // MARK: - Designers

    var designers: [Designer] { appData.designers }

    func addDesigner(_ designer: Designer) {
        appData.designers.append(designer)
        Task { await save() }
    }

    func updateDesigner(_ designer: Designer) {
        guard let index = appData.designers.firstIndex(where: { $0.id == designer.id }) else { return }
        appData.designers[index] = designer
        Task { await save() }
    }

    func deleteDesigner(_ designer: Designer) {
        appData.designers.removeAll { $0.id == designer.id }
        // Unassign designer from brands and items
        appData.brands = appData.brands.map {
            var b = $0
            b.designerIds.removeAll { $0 == designer.id }
            return b
        }
        appData.references = appData.references.map {
            var r = $0
            if r.designerId == designer.id { r.designerId = nil }
            return r
        }
        appData.followUps = appData.followUps.map {
            var f = $0
            if f.designerId == designer.id { f.designerId = nil }
            return f
        }
        Task { await save() }
    }

    // MARK: - References

    var references: [ReferenceItem] { appData.references }

    func addReference(_ reference: ReferenceItem) {
        appData.references.append(reference)
        Task { await save() }
    }

    func updateReference(_ reference: ReferenceItem) {
        guard let index = appData.references.firstIndex(where: { $0.id == reference.id }) else { return }
        appData.references[index] = reference
        Task { await save() }
    }

    func deleteReference(_ reference: ReferenceItem) {
        appData.references.removeAll { $0.id == reference.id }
        Task { await save() }
    }

    // MARK: - Follow-ups

    var followUps: [FollowUp] { appData.followUps }

    var openFollowUps: [FollowUp] {
        appData.followUps.filter { $0.status != .done }
    }

    func addFollowUp(_ followUp: FollowUp) {
        appData.followUps.append(followUp)
        Task { await save() }
    }

    func updateFollowUp(_ followUp: FollowUp) {
        guard let index = appData.followUps.firstIndex(where: { $0.id == followUp.id }) else { return }
        appData.followUps[index] = followUp
        Task { await save() }
    }

    func deleteFollowUp(_ followUp: FollowUp) {
        appData.followUps.removeAll { $0.id == followUp.id }
        Task { await save() }
    }

    func markFollowUpDone(_ followUp: FollowUp) {
        var updated = followUp
        updated.status = .done
        updated.completedAt = .now
        updateFollowUp(updated)
    }

    // MARK: - Notes

    var notes: [Note] { appData.notes }

    func addNote(_ note: Note) {
        appData.notes.append(note)
        Task { await save() }
    }

    func updateNote(_ note: Note) {
        guard let index = appData.notes.firstIndex(where: { $0.id == note.id }) else { return }
        var updated = note
        updated.updatedAt = .now
        appData.notes[index] = updated
        Task { await save() }
    }

    func deleteNote(_ note: Note) {
        appData.notes.removeAll { $0.id == note.id }
        Task { await save() }
    }

    // MARK: - Helpers

    func brand(named name: String) -> Brand? {
        appData.brands.first { $0.name == name }
    }

    func designer(named name: String) -> Designer? {
        appData.designers.first { $0.name == name }
    }

    func references(for brand: Brand) -> [ReferenceItem] {
        appData.references.filter { $0.brandId == brand.id }
    }

    func followUps(for brand: Brand) -> [FollowUp] {
        appData.followUps.filter { $0.brandId == brand.id }
    }

    func notes(for brand: Brand) -> [Note] {
        appData.notes.filter { $0.brandId == brand.id }
    }
}
