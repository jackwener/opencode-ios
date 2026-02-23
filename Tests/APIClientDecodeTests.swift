import XCTest
@testable import OpenCode

final class APIClientDecodeTests: XCTestCase {
    func testDecodeMessagesPayloadFromWrappedMessagesArray() throws {
        let payload = """
        {
          "messages": [
            {
              "info": {
                "id": "m1",
                "sessionID": "s1",
                "role": "assistant",
                "time": { "created": 1730000000000, "completed": 1730000001000 }
              },
              "parts": [
                {
                  "id": "p1",
                  "messageID": "m1",
                  "sessionID": "s1",
                  "type": "text",
                  "text": "hello"
                }
              ]
            }
          ]
        }
        """.data(using: .utf8)!

        let decoded = try APIClient.decodeMessagesPayloadForTesting(payload)

        XCTAssertEqual(decoded.count, 1)
        XCTAssertEqual(decoded[0].info.id, "m1")
        XCTAssertEqual(decoded[0].parts.first?.text, "hello")
    }

    func testDecodeMessagesPayloadFromInfoMessageShape() throws {
        let payload = """
        {
          "info": {
            "id": "m2",
            "sessionID": "s2",
            "role": "user",
            "time": { "created": 1730000002000, "completed": 1730000002000 }
          },
          "parts": [
            {
              "id": "p2",
              "messageID": "m2",
              "sessionID": "s2",
              "type": "text",
              "text": "question"
            }
          ]
        }
        """.data(using: .utf8)!

        let decoded = try APIClient.decodeMessagesPayloadForTesting(payload)

        XCTAssertEqual(decoded.count, 1)
        XCTAssertEqual(decoded[0].info.role, "user")
        XCTAssertEqual(decoded[0].parts.first?.id, "p2")
    }
}
