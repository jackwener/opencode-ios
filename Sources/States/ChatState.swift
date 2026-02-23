import Foundation
import Observation

@Observable
@MainActor
final class ChatState {
    var messages: [MessageWithParts] = []
    var partsByMessage: [String: [Part]] = [:]
    var streamingPartTexts: [String: String] = [:]
    var streamingReasoningPart: Part? = nil
    var streamingDraftMessageIDs: Set<String> = []

    var sessionTodos: [String: [TodoItem]] = [:]
    var pendingPermissions: [PendingPermission] = []

    var selectedModelIndex: Int = 0
    var selectedModelIDBySessionID: [String: String] = [:]
    var draftInputsBySessionID: [String: String] = [:]

    var loadedMessageLimitBySessionID: [String: Int] = [:]
    var hasMoreHistoryBySessionID: [String: Bool] = [:]
    var loadingOlderMessagesSessionIDs: Set<String> = []

    var selectedTab: Int = 0
}
