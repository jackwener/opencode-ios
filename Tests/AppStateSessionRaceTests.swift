import XCTest
@testable import OpenCode

@MainActor
final class AppStateSessionRaceTests: XCTestCase {
    func testSessionScopedGuardRejectsStaleResultAfterSessionSwitch() {
        let oldSessionID = "session-old"
        let newSessionID = "session-new"

        XCTAssertTrue(
            AppState.shouldApplySessionScopedResult(
                requestedSessionID: oldSessionID,
                currentSessionID: oldSessionID
            )
        )

        XCTAssertFalse(
            AppState.shouldApplySessionScopedResult(
                requestedSessionID: oldSessionID,
                currentSessionID: newSessionID
            )
        )

        XCTAssertTrue(
            AppState.shouldApplySessionScopedResult(
                requestedSessionID: newSessionID,
                currentSessionID: newSessionID
            )
        )
    }
}
