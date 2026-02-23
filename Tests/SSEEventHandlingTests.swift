import XCTest
@testable import OpenCode

@MainActor
final class SSEEventHandlingTests: XCTestCase {
    func testPermissionAskedEventAppendsPendingPermission() async {
        let state = AppState()

        let event = SSEEvent(
            directory: nil,
            payload: SSEPayload(
                type: "permission.asked",
                properties: [
                    "request": AnyCodable([
                        "sessionID": "s1",
                        "permissionID": "perm-1",
                        "permission": "file.write",
                        "always": true,
                        "patterns": ["*.swift"]
                    ])
                ]
            )
        )

        await state.processSSEEventForTesting(event)

        XCTAssertEqual(state.pendingPermissions.count, 1)
        XCTAssertEqual(state.pendingPermissions.first?.sessionID, "s1")
        XCTAssertEqual(state.pendingPermissions.first?.permissionID, "perm-1")
    }

    func testSessionStatusEventUpdatesCurrentStatus() async {
        let state = AppState()
        state.currentSessionID = "s1"

        let event = SSEEvent(
            directory: nil,
            payload: SSEPayload(
                type: "session.status",
                properties: [
                    "sessionID": AnyCodable("s1"),
                    "status": AnyCodable([
                        "type": "busy",
                        "attempt": 1,
                        "message": "working"
                    ])
                ]
            )
        )

        await state.processSSEEventForTesting(event)

        XCTAssertEqual(state.sessionStatuses["s1"]?.type, "busy")
        XCTAssertEqual(state.sessionStatuses["s1"]?.attempt, 1)
        XCTAssertEqual(state.sessionStatuses["s1"]?.message, "working")
    }
}
