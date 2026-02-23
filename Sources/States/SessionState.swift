import Foundation
import Observation

@Observable
@MainActor
final class SessionState {
    var sessions: [Session] = []
    var currentSessionID: String?
    var sessionStatuses: [String: SessionStatus] = [:]
    var sessionActivities: [String: SessionActivity] = [:]

    var sessionStatusUpdatedAt: [String: Date] = [:]
    var activityTextLastChangeAt: [String: Date] = [:]
    var activityTextPendingTask: [String: Task<Void, Never>] = [:]

    var sessionLoadingID = UUID()
}
