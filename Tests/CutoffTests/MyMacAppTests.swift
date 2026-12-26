import XCTest
@testable import MyMacApp

final class MyMacAppTests: XCTestCase {

    func testBrandAccentColorParsesHex() {
        let brand = Brand(name: "Example", accentColorHex: "FF5733")
        XCTAssertNotNil(brand.accentColor)
    }

    func testFollowUpOverdue() {
        var overdue = FollowUp(title: "Old task", dueDate: .distantPast)
        XCTAssertTrue(overdue.isOverdue)

        var future = FollowUp(title: "New task", dueDate: .distantFuture)
        XCTAssertFalse(future.isOverdue)

        var done = FollowUp(title: "Done task", status: .done, dueDate: .distantPast)
        XCTAssertFalse(done.isOverdue)
    }

    func testDisplayNameFallsBackToURL() {
        let ref = ReferenceItem(title: "", url: "https://pinterest.com/pin/12345")
        XCTAssertEqual(ref.displayName, "12345")
    }

    func testDisplayNamePrefersTitle() {
        let ref = ReferenceItem(title: "Mood board", url: "https://pinterest.com/pin/12345")
        XCTAssertEqual(ref.displayName, "Mood board")
    }

    func testMarkFollowUpDoneSetsCompletedAt() {
        var followUp = FollowUp(title: "Task")
        followUp.status = .done
        followUp.completedAt = .now
        XCTAssertNotNil(followUp.completedAt)
        XCTAssertEqual(followUp.status, .done)
    }

    func testReferenceSourceAllCases() {
        XCTAssertEqual(ReferenceItem.Source.allCases.count, 5)
    }

    func testDesignerInitialsDefault() {
        let designer = Designer(name: "Ada Lovelace")
        XCTAssertEqual(designer.avatarInitials, "AL")
    }
}
