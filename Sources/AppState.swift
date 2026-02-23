//
//  AppState.swift
//  OpenCode
//

import Foundation
import Observation
import os

@Observable
@MainActor
final class AppState {
    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "OpenCode",
        category: "AppState"
    )

    // MARK: - Server URL Validation

    struct ServerURLInfo {
        let raw: String
        let normalized: String?
        let scheme: String?
        let host: String?
        let isLocal: Bool
        let isAllowed: Bool
        let warning: String?
    }

    nonisolated static func serverURLInfo(_ raw: String) -> ServerURLInfo {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return .init(raw: raw, normalized: nil, scheme: nil, host: nil, isLocal: true, isAllowed: false, warning: L10n.t(.errorServerAddressEmpty))
        }

        func parseHost(_ s: String) -> String? {
            if let u = URL(string: s), let h = u.host { return h }
            if let u = URL(string: "http://\(s)"), let h = u.host { return h }
            return nil
        }

        func isPrivateIPv4(_ host: String) -> Bool {
            let parts = host.split(separator: ".")
            guard parts.count == 4, let a = Int(parts[0]), let b = Int(parts[1]) else { return false }
            if a == 10 || a == 127 { return true }
            if a == 192 && b == 168 { return true }
            if a == 172 && (16...31).contains(b) { return true }
            if a == 169 && b == 254 { return true }
            if host == "0.0.0.0" { return true }
            return false
        }

        let hasScheme = trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://")
        let host = parseHost(trimmed)
        let isLocal: Bool = {
            guard let host else { return true }
            if host == "localhost" { return true }
            if host.hasSuffix(".local") { return true }
            if isPrivateIPv4(host) { return true }
            return false
        }()

        let scheme: String = {
            if let u = URL(string: trimmed), let s = u.scheme { return s }
            return isLocal ? "http" : "https"
        }()

        if scheme == "http", !isLocal {
            return .init(raw: raw, normalized: hasScheme ? trimmed : nil, scheme: "http", host: host, isLocal: false, isAllowed: false, warning: L10n.t(.errorWanRequiresHttps))
        }

        let normalized = hasScheme ? trimmed : "\(scheme)://\(trimmed)"
        let parsed = URL(string: normalized)
        return .init(
            raw: raw, normalized: normalized, scheme: parsed?.scheme, host: parsed?.host,
            isLocal: isLocal, isAllowed: parsed != nil,
            warning: parsed == nil ? L10n.t(.errorInvalidBaseURL) : (scheme == "http" ? L10n.t(.errorUsingLanHttp) : nil)
        )
    }

    // MARK: - Persisted Properties

    private let connectionState = ConnectionState()
    private let sessionState = SessionState()
    private let chatState = ChatState()
    private let fileState = FileState()

    var serverURL: String {
        get { connectionState.serverURL }
        set { connectionState.serverURL = newValue; UserDefaults.standard.set(newValue, forKey: StorageKeys.serverURL) }
    }

    var username: String {
        get { connectionState.username }
        set { connectionState.username = newValue; UserDefaults.standard.set(newValue, forKey: StorageKeys.username) }
    }

    var password: String {
        get { connectionState.password }
        set {
            connectionState.password = newValue
            if newValue.isEmpty { KeychainHelper.delete(StorageKeys.password) }
            else { KeychainHelper.save(newValue, forKey: StorageKeys.password) }
        }
    }

    // MARK: - Init

    init() {
        if let stored = UserDefaults.standard.string(forKey: StorageKeys.serverURL) {
            connectionState.serverURL = (stored == APIConstants.legacyDefaultServer) ? APIClient.defaultServer : stored
        } else {
            connectionState.serverURL = APIClient.defaultServer
        }
        connectionState.username = UserDefaults.standard.string(forKey: StorageKeys.username) ?? ""
        connectionState.password = KeychainHelper.load(forKey: StorageKeys.password) ?? ""

        if let data = UserDefaults.standard.data(forKey: StorageKeys.draftInputsBySession),
           let decoded = try? JSONDecoder().decode([String: String].self, from: data) {
            chatState.draftInputsBySessionID = decoded
        }
        if let data = UserDefaults.standard.data(forKey: StorageKeys.selectedModelBySession),
           let decoded = try? JSONDecoder().decode([String: String].self, from: data) {
            chatState.selectedModelIDBySessionID = decoded
        }
        if let savedLang = UserDefaults.standard.string(forKey: StorageKeys.language),
           let lang = L10n.Language(rawValue: savedLang) {
            L10n.currentLanguage = lang
        }
    }

    // MARK: - Draft & Model Per Session

    private var draftInputsBySessionID: [String: String] {
        get { chatState.draftInputsBySessionID }
        set { chatState.draftInputsBySessionID = newValue }
    }

    private var selectedModelIDBySessionID: [String: String] {
        get { chatState.selectedModelIDBySessionID }
        set { chatState.selectedModelIDBySessionID = newValue }
    }

    private func persistSelectedModelMap() {
        if selectedModelIDBySessionID.isEmpty {
            UserDefaults.standard.removeObject(forKey: StorageKeys.selectedModelBySession); return
        }
        if let data = try? JSONEncoder().encode(selectedModelIDBySessionID) {
            UserDefaults.standard.set(data, forKey: StorageKeys.selectedModelBySession)
        }
    }

    func draftText(for sessionID: String?) -> String {
        guard let sessionID else { return "" }
        return draftInputsBySessionID[sessionID] ?? ""
    }

    func setDraftText(_ text: String, for sessionID: String?) {
        guard let sessionID else { return }
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            draftInputsBySessionID[sessionID] = nil
        } else {
            draftInputsBySessionID[sessionID] = text
        }
        if draftInputsBySessionID.isEmpty {
            UserDefaults.standard.removeObject(forKey: StorageKeys.draftInputsBySession); return
        }
        if let data = try? JSONEncoder().encode(draftInputsBySessionID) {
            UserDefaults.standard.set(data, forKey: StorageKeys.draftInputsBySession)
        }
    }

    // MARK: - Connection State

    var isConnected: Bool {
        get { connectionState.isConnected }
        set { connectionState.isConnected = newValue }
    }
    var serverVersion: String? {
        get { connectionState.serverVersion }
        set { connectionState.serverVersion = newValue }
    }
    var connectionError: String? {
        get { connectionState.connectionError }
        set { connectionState.connectionError = newValue }
    }
    var sendError: String? {
        get { connectionState.sendError }
        set { connectionState.sendError = newValue }
    }
    var lastAppError: AppError? {
        get { connectionState.lastAppError }
        set { connectionState.lastAppError = newValue }
    }

    func setError(_ error: Error, type: ErrorType = .connection) {
        let appError = AppError.from(error)
        lastAppError = appError
        switch type {
        case .connection: connectionError = appError.localizedDescription
        case .send: sendError = appError.localizedDescription
        }
    }

    func clearError() { lastAppError = nil; connectionError = nil; sendError = nil }

    enum ErrorType { case connection, send }

    // MARK: - State Facades

    // Session
    var sessions: [Session] { get { sessionState.sessions } set { sessionState.sessions = newValue } }
    var sortedSessions: [Session] { sessions.sorted { $0.time.updated > $1.time.updated } }
    var currentSessionID: String? { get { sessionState.currentSessionID } set { sessionState.currentSessionID = newValue } }
    var sessionStatuses: [String: SessionStatus] { get { sessionState.sessionStatuses } set { sessionState.sessionStatuses = newValue } }
    var sessionActivities: [String: SessionActivity] {
        get { sessionState.sessionActivities }
        set { sessionState.sessionActivities = newValue }
    }
    private var sessionStatusUpdatedAt: [String: Date] {
        get { sessionState.sessionStatusUpdatedAt }
        set { sessionState.sessionStatusUpdatedAt = newValue }
    }
    private var activityTextLastChangeAt: [String: Date] {
        get { sessionState.activityTextLastChangeAt }
        set { sessionState.activityTextLastChangeAt = newValue }
    }
    private var activityTextPendingTask: [String: Task<Void, Never>] {
        get { sessionState.activityTextPendingTask }
        set { sessionState.activityTextPendingTask = newValue }
    }
    private var sessionLoadingID: UUID {
        get { sessionState.sessionLoadingID }
        set { sessionState.sessionLoadingID = newValue }
    }

    // Messages
    var messages: [MessageWithParts] { get { chatState.messages } set { chatState.messages = newValue } }
    var partsByMessage: [String: [Part]] { get { chatState.partsByMessage } set { chatState.partsByMessage = newValue } }
    var streamingPartTexts: [String: String] { get { chatState.streamingPartTexts } set { chatState.streamingPartTexts = newValue } }
    var streamingReasoningPart: Part? {
        get { chatState.streamingReasoningPart }
        set { chatState.streamingReasoningPart = newValue }
    }
    private var streamingDraftMessageIDs: Set<String> {
        get { chatState.streamingDraftMessageIDs }
        set { chatState.streamingDraftMessageIDs = newValue }
    }
    private var loadedMessageLimitBySessionID: [String: Int] {
        get { chatState.loadedMessageLimitBySessionID }
        set { chatState.loadedMessageLimitBySessionID = newValue }
    }
    private var hasMoreHistoryBySessionID: [String: Bool] {
        get { chatState.hasMoreHistoryBySessionID }
        set { chatState.hasMoreHistoryBySessionID = newValue }
    }
    private var loadingOlderMessagesSessionIDs: Set<String> {
        get { chatState.loadingOlderMessagesSessionIDs }
        set { chatState.loadingOlderMessagesSessionIDs = newValue }
    }
    var sessionTodos: [String: [TodoItem]] { get { chatState.sessionTodos } set { chatState.sessionTodos = newValue } }
    var pendingPermissions: [PendingPermission] { get { chatState.pendingPermissions } set { chatState.pendingPermissions = newValue } }

    // Files
    var sessionDiffs: [FileDiff] { get { fileState.sessionDiffs } set { fileState.sessionDiffs = newValue } }
    var selectedDiffFile: String? { get { fileState.selectedDiffFile } set { fileState.selectedDiffFile = newValue } }
    var fileTreeRoot: [FileNode] { get { fileState.fileTreeRoot } set { fileState.fileTreeRoot = newValue } }
    var fileStatusMap: [String: String] { get { fileState.fileStatusMap } set { fileState.fileStatusMap = newValue } }
    var expandedPaths: Set<String> { get { fileState.expandedPaths } set { fileState.expandedPaths = newValue } }
    var fileChildrenCache: [String: [FileNode]] { get { fileState.fileChildrenCache } set { fileState.fileChildrenCache = newValue } }
    var fileSearchQuery: String { get { fileState.fileSearchQuery } set { fileState.fileSearchQuery = newValue } }
    var fileSearchResults: [String] { get { fileState.fileSearchResults } set { fileState.fileSearchResults = newValue } }
    var fileToOpenInFilesTab: String? { get { fileState.fileToOpenInFilesTab } set { fileState.fileToOpenInFilesTab = newValue } }
    var previewFilePath: String? { get { fileState.previewFilePath } set { fileState.previewFilePath = newValue } }

    // MARK: - Models & UI

    var modelPresets: [ModelPreset] { get { connectionState.modelPresets } set { connectionState.modelPresets = newValue } }
    var providersResponse: ProvidersResponse? { get { connectionState.providersResponse } set { connectionState.providersResponse = newValue } }
    var providerModelsIndex: [String: ProviderModel] { get { connectionState.providerModelsIndex } set { connectionState.providerModelsIndex = newValue } }
    var providerConfigError: String? { get { connectionState.providerConfigError } set { connectionState.providerConfigError = newValue } }
    var selectedModelIndex: Int { get { chatState.selectedModelIndex } set { chatState.selectedModelIndex = newValue } }
    var themePreference: String { get { connectionState.themePreference } set { connectionState.themePreference = newValue } }
    var languagePreference: String {
        get { L10n.currentLanguage.rawValue }
        set {
            L10n.currentLanguage = L10n.Language(rawValue: newValue) ?? .auto
            UserDefaults.standard.set(newValue, forKey: StorageKeys.language)
        }
    }
    var selectedTab: Int { get { chatState.selectedTab } set { chatState.selectedTab = newValue } }

    var currentSessionActivity: SessionActivity? {
        guard let sid = currentSessionID else { return nil }
        return sessionActivities[sid]
    }

    func activityTextForSession(_ sessionID: String) -> String {
        ActivityTracker.bestSessionActivityText(
            sessionID: sessionID, currentSessionID: currentSessionID,
            sessionStatuses: sessionStatuses, messages: messages,
            streamingReasoningPart: streamingReasoningPart, streamingPartTexts: streamingPartTexts
        )
    }

    // Paging
    nonisolated static let messagePageSize = 20

    private let apiClient = APIClient()
    private let sseClient = SSEClient()
    private var sseTask: Task<Void, Never>?

    // MARK: - Computed

    var selectedModel: ModelPreset? {
        guard modelPresets.indices.contains(selectedModelIndex) else { return nil }
        return modelPresets[selectedModelIndex]
    }

    var isCurrentSessionHistoryTruncated: Bool {
        guard let sessionID = currentSessionID else { return false }
        return hasMoreHistoryBySessionID[sessionID] ?? false
    }

    var isLoadingOlderMessagesInCurrentSession: Bool {
        guard let sessionID = currentSessionID else { return false }
        return loadingOlderMessagesSessionIDs.contains(sessionID)
    }

    var currentSession: Session? {
        guard let id = currentSessionID else { return nil }
        return sessions.first { $0.id == id }
    }

    var currentSessionStatus: SessionStatus? {
        guard let id = currentSessionID else { return nil }
        return sessionStatuses[id]
    }

    var isBusy: Bool { isBusySession(currentSessionStatus) }

    var currentTodos: [TodoItem] {
        guard let id = currentSessionID else { return [] }
        return sessionTodos[id] ?? []
    }

    // MARK: - Model Selection

    func setSelectedModelIndex(_ index: Int) {
        guard modelPresets.indices.contains(index) else { return }
        selectedModelIndex = index
        guard let sessionID = currentSessionID else { return }
        selectedModelIDBySessionID[sessionID] = modelPresets[index].id
        persistSelectedModelMap()
    }

    private func applySavedModelForCurrentSession() {
        guard let sessionID = currentSessionID else { return }
        guard let saved = selectedModelIDBySessionID[sessionID] else { return }
        guard let idx = modelPresets.firstIndex(where: { $0.id == saved }) else { return }
        selectedModelIndex = idx
    }

    private func inferAndStoreModelForCurrentSessionIfMissing() {
        guard let sessionID = currentSessionID else { return }
        guard selectedModelIDBySessionID[sessionID] == nil else { return }
        guard let info = messages.reversed().compactMap({ $0.info.resolvedModel }).first else { return }
        guard let idx = modelPresets.firstIndex(where: { $0.providerID == info.providerID && $0.modelID == info.modelID }) else { return }
        selectedModelIndex = idx
        selectedModelIDBySessionID[sessionID] = modelPresets[idx].id
        persistSelectedModelMap()
    }

    // MARK: - Configuration & Connection

    func configure(serverURL: String, username: String? = nil, password: String? = nil) {
        self.serverURL = serverURL
        self.username = username ?? ""
        self.password = password ?? ""
    }

    func testConnection() async {
        connectionError = nil
        let info = Self.serverURLInfo(serverURL)
        guard info.isAllowed, let baseURL = info.normalized else {
            isConnected = false
            connectionError = info.warning ?? L10n.t(.errorInvalidBaseURL)
            return
        }
        await apiClient.configure(baseURL: baseURL, username: username.isEmpty ? nil : username, password: password.isEmpty ? nil : password)
        do {
            let health = try await apiClient.health()
            isConnected = health.healthy
            serverVersion = health.version
        } catch {
            isConnected = false
            connectionError = error.localizedDescription
        }
    }

    // MARK: - Sessions

    func loadSessions() async {
        guard isConnected else { return }
        do {
            sessions = try await apiClient.sessions()
            if currentSessionID == nil, let first = sessions.first {
                currentSessionID = first.id
                applySavedModelForCurrentSession()
            }
        } catch { connectionError = error.localizedDescription }
    }

    func refreshSessions() async {
        guard isConnected else { return }
        await loadSessions()
        await syncSessionStatusesFromPoll()
    }

    func selectSession(_ session: Session) {
        guard currentSessionID != session.id else { return }
        let loadingID = UUID()
        sessionLoadingID = loadingID
        streamingReasoningPart = nil; streamingPartTexts = [:]
        messages = []; partsByMessage = [:]
        currentSessionID = session.id
        applySavedModelForCurrentSession()

        Task { [weak self] in
            guard let self else { return }
            guard self.sessionLoadingID == loadingID else { return }
            await self.refreshSessions()
            guard self.sessionLoadingID == loadingID else { return }
            await self.loadMessages()
            guard self.sessionLoadingID == loadingID else { return }
            await self.refreshPendingPermissions()
            guard self.sessionLoadingID == loadingID else { return }
            self.inferAndStoreModelForCurrentSessionIfMissing()
            await self.loadSessionDiff()
            guard self.sessionLoadingID == loadingID else { return }
            await self.loadSessionTodos()
        }
    }

    func createSession() async {
        guard isConnected else { return }
        let loadingID = UUID()
        sessionLoadingID = loadingID
        do {
            let session = try await apiClient.createSession()
            guard sessionLoadingID == loadingID else { return }
            sessions.insert(session, at: 0)
            currentSessionID = session.id
            if let m = selectedModel {
                selectedModelIDBySessionID[session.id] = m.id
                persistSelectedModelMap()
            }
            messages = []; partsByMessage = [:]
        } catch {
            guard sessionLoadingID == loadingID else { return }
            connectionError = error.localizedDescription
        }
    }

    // MARK: - Messages

    func loadMessages() async {
        guard let sessionID = currentSessionID else { return }
        do {
            let fetchLimit = Self.normalizedMessageFetchLimit(current: loadedMessageLimitBySessionID[sessionID])
            loadedMessageLimitBySessionID[sessionID] = fetchLimit
            let loaded = try await apiClient.messages(sessionID: sessionID, limit: fetchLimit)
            guard Self.shouldApplySessionScopedResult(requestedSessionID: sessionID, currentSessionID: currentSessionID) else { return }

            hasMoreHistoryBySessionID[sessionID] = loaded.count >= fetchLimit

            let loadedMessageIDs = Set(loaded.map { $0.info.id })
            let keepPending = isBusySession(currentSessionStatus)
            let pendingMessages: [MessageWithParts] = {
                guard keepPending else { return [] }
                let pending = messages.filter({ $0.info.id.hasPrefix("temp-user-") })
                guard let lastLoadedUser = loaded.last(where: { $0.info.isUser }) else { return pending }
                let lastLoadedText = (lastLoadedUser.parts.first(where: { $0.isText })?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                let lastLoadedCreated = Self.normalizeEpochMs(lastLoadedUser.info.time.created)
                return pending.filter { m in
                    guard m.info.isUser else { return true }
                    let text = (m.parts.first(where: { $0.isText })?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !text.isEmpty, text == lastLoadedText else { return true }
                    let created = Self.normalizeEpochMs(m.info.time.created)
                    if created == 0 || lastLoadedCreated == 0 { return false }
                    return abs(lastLoadedCreated - created) > 10 * 60 * 1000
                }
            }()

            let draftMessages = messages.filter {
                streamingDraftMessageIDs.contains($0.info.id) && !loadedMessageIDs.contains($0.info.id)
            }

            var merged: [MessageWithParts] = loaded
            for message in pendingMessages where !loadedMessageIDs.contains(message.info.id) { merged.append(message) }
            for message in draftMessages where !merged.contains(where: { $0.info.id == message.info.id }) { merged.append(message) }

            // Dedupe
            var dedupedMessages: [MessageWithParts] = []
            var dedupedIndexByMessageID: [String: Int] = [:]
            for message in merged {
                if let existingIndex = dedupedIndexByMessageID[message.info.id] {
                    dedupedMessages[existingIndex] = message
                } else {
                    dedupedIndexByMessageID[message.info.id] = dedupedMessages.count
                    dedupedMessages.append(message)
                }
            }

            messages = dedupedMessages
            var partsByMessageID: [String: [Part]] = [:]
            for message in messages { partsByMessageID[message.info.id] = message.parts }
            partsByMessage = partsByMessageID
            streamingDraftMessageIDs.subtract(loadedMessageIDs)

            if isBusySession(currentSessionStatus) { refreshSessionActivityText(sessionID: sessionID) }
        } catch is DecodingError {
            Self.logger.error("loadMessages decode failed: session=\(sessionID, privacy: .public)")
        } catch {
            guard Self.shouldApplySessionScopedResult(requestedSessionID: sessionID, currentSessionID: currentSessionID) else { return }
            connectionError = error.localizedDescription
        }
    }

    func loadOlderMessagesForCurrentSession() async {
        guard let sessionID = currentSessionID else { return }
        guard hasMoreHistoryBySessionID[sessionID] ?? true else { return }
        guard !loadingOlderMessagesSessionIDs.contains(sessionID) else { return }
        loadingOlderMessagesSessionIDs.insert(sessionID)
        loadedMessageLimitBySessionID[sessionID] = Self.nextMessageFetchLimit(current: loadedMessageLimitBySessionID[sessionID])
        await loadMessages()
        loadingOlderMessagesSessionIDs.remove(sessionID)
    }

    nonisolated static func normalizedMessageFetchLimit(current: Int?, pageSize: Int = messagePageSize) -> Int {
        let fallback = max(pageSize, 1)
        guard let current else { return fallback }
        return max(current, fallback)
    }

    nonisolated static func nextMessageFetchLimit(current: Int?, pageSize: Int = messagePageSize) -> Int {
        normalizedMessageFetchLimit(current: current, pageSize: pageSize) + max(pageSize, 1)
    }

    private nonisolated static func normalizeEpochMs(_ raw: Int) -> Int {
        if raw > 0 && raw < 10_000_000_000 { return raw * 1000 }
        return raw
    }

    // MARK: - Diffs, Files, Todos

    func loadSessionDiff() async {
        guard let sessionID = currentSessionID else { sessionDiffs = []; return }
        do {
            let loaded = try await apiClient.sessionDiff(sessionID: sessionID)
            guard Self.shouldApplySessionScopedResult(requestedSessionID: sessionID, currentSessionID: currentSessionID) else { return }
            sessionDiffs = loaded
        } catch {
            guard Self.shouldApplySessionScopedResult(requestedSessionID: sessionID, currentSessionID: currentSessionID) else { return }
            sessionDiffs = []
        }
    }

    func loadSessionTodos() async {
        guard let sessionID = currentSessionID else { return }
        do {
            sessionTodos[sessionID] = try await apiClient.sessionTodos(sessionID: sessionID)
        } catch {
            Self.logger.error("loadSessionTodos failed: session=\(sessionID, privacy: .public), error=\(error.localizedDescription, privacy: .public)")
        }
    }

    func loadFileTree() async {
        do { fileTreeRoot = try await apiClient.fileList(path: ""); fileChildrenCache = [:] } catch { fileTreeRoot = [] }
    }

    func loadFileStatus() async {
        do {
            let entries = try await apiClient.fileStatus()
            var map: [String: String] = [:]
            for entry in entries { guard let path = entry.path else { continue }; map[path] = entry.status ?? "" }
            fileStatusMap = map
        } catch { fileStatusMap = [:] }
    }

    func loadFileChildren(path: String) async -> [FileNode] {
        do { let c = try await apiClient.fileList(path: path); fileChildrenCache[path] = c; return c }
        catch { fileChildrenCache[path] = []; return [] }
    }

    func cachedChildren(for path: String) -> [FileNode]? { fileChildrenCache[path] }

    func searchFiles(query: String) async {
        guard !query.isEmpty else { fileSearchResults = []; return }
        do { fileSearchResults = try await apiClient.findFile(query: query) } catch { fileSearchResults = [] }
    }

    func loadFileContent(path: String) async throws -> FileContent {
        let resolved = PathNormalizer.resolveWorkspaceRelativePath(path, workspaceDirectory: currentSession?.directory)
        return try await apiClient.fileContent(path: resolved)
    }

    func toggleFileExpanded(_ path: String) {
        if expandedPaths.contains(path) { expandedPaths.remove(path) } else { expandedPaths.insert(path) }
    }

    func isFileExpanded(_ path: String) -> Bool { expandedPaths.contains(path) }

    // MARK: - Send Message

    func sendMessage(_ text: String) async -> Bool {
        sendError = nil
        guard let sessionID = currentSessionID else { sendError = L10n.t(.chatSelectSessionFirst); return false }
        let tempMessageID = appendOptimisticUserMessage(text)
        let model = selectedModel.map { Message.ModelInfo(providerID: $0.providerID, modelID: $0.modelID) }
        do {
            try await apiClient.promptAsync(sessionID: sessionID, text: text, model: model)
            return true
        } catch {
            sendError = error.localizedDescription
            removeMessage(id: tempMessageID)
            return false
        }
    }

    @discardableResult
    func appendOptimisticUserMessage(_ text: String) -> String {
        guard let sessionID = currentSessionID else { return "" }
        let now = Int(Date().timeIntervalSince1970 * 1000)
        let messageID = "temp-user-\(UUID().uuidString)"
        let partID = "temp-part-\(messageID)"
        let message = Message(id: messageID, sessionID: sessionID, role: "user", parentID: messages.last?.info.id,
                              providerID: nil, modelID: nil, model: nil, error: nil,
                              time: Message.TimeInfo(created: now, completed: now), finish: nil, tokens: nil, cost: nil)
        let part = Part(id: partID, messageID: messageID, sessionID: sessionID, type: "text",
                        text: text, tool: nil, callID: nil, state: nil, metadata: nil, files: nil)
        let row = MessageWithParts(info: message, parts: [part])
        messages.append(row)
        partsByMessage[messageID] = [part]
        return messageID
    }

    func removeMessage(id: String) {
        messages.removeAll { $0.info.id == id }
        partsByMessage[id] = nil
    }

    // MARK: - Abort & Permissions

    func abortSession() async {
        guard let sessionID = currentSessionID else { return }
        do { try await apiClient.abort(sessionID: sessionID) } catch { connectionError = error.localizedDescription }
        await syncSessionStatusesFromPoll(markMissingBusyAsIdle: true)
        await loadMessages()
        await loadSessionDiff()
    }

    func updateSessionTitle(sessionID: String, title: String) async {
        do { _ = try await apiClient.updateSession(sessionID: sessionID, title: title); await refreshSessions() }
        catch { connectionError = error.localizedDescription }
    }

    func respondPermission(_ perm: PendingPermission, response: APIClient.PermissionResponse) async {
        do {
            try await apiClient.respondPermission(sessionID: perm.sessionID, permissionID: perm.permissionID, response: response)
            pendingPermissions.removeAll { $0.id == perm.id }
            await refreshPendingPermissions()
        } catch { connectionError = error.localizedDescription }
    }

    func refreshPendingPermissions() async {
        guard isConnected else { return }
        do {
            pendingPermissions = PermissionController.fromPendingRequests(try await apiClient.pendingPermissions())
        } catch {
            Self.logger.error("refreshPendingPermissions failed: error=\(error.localizedDescription, privacy: .public)")
        }
    }

    // MARK: - SSE

    func connectSSE() {
        sseTask?.cancel()
        sseTask = Task {
            var attempt = 0
            while !Task.isCancelled {
                let info = Self.serverURLInfo(serverURL)
                guard info.isAllowed, let baseURL = info.normalized else { return }
                let stream = await sseClient.connect(baseURL: baseURL, username: username.isEmpty ? nil : username, password: password.isEmpty ? nil : password)
                do {
                    await bootstrapSyncCurrentSession(reason: "sse.reconnect")
                    for try await event in stream {
                        attempt = 0
                        await handleSSEEvent(event)
                    }
                } catch {
                    attempt += 1
                    let base = min(30.0, pow(2.0, Double(attempt)))
                    try? await Task.sleep(for: .seconds(base))
                }
            }
        }
    }

    func disconnectSSE() { sseTask?.cancel(); sseTask = nil }

    // MARK: - SSE Event Handling

    nonisolated static func shouldProcessMessageEvent(eventSessionID: String?, currentSessionID: String?) -> Bool {
        guard currentSessionID != nil else { return false }
        if let sid = eventSessionID { return sid == currentSessionID }
        return true
    }

    nonisolated static func shouldApplySessionScopedResult(requestedSessionID: String, currentSessionID: String?) -> Bool {
        requestedSessionID == currentSessionID
    }

    private func handleSSEEvent(_ event: SSEEvent) async {
        let type = event.payload.type
        let props = event.payload.properties ?? [:]

        switch type {
        case "server.connected":
            await syncSessionStatusesFromPoll(markMissingBusyAsIdle: true)
        case "session.status":
            if let sessionID = props["sessionID"]?.value as? String,
               let statusObj = props["status"]?.value as? [String: Any],
               let status = try? JSONSerialization.data(withJSONObject: statusObj),
               let decoded = try? JSONDecoder().decode(SessionStatus.self, from: status) {
                let prev = sessionStatuses[sessionID]
                sessionStatuses[sessionID] = decoded
                sessionStatusUpdatedAt[sessionID] = Date()
                updateSessionActivity(sessionID: sessionID, previous: prev, current: decoded)
                if sessionID == currentSessionID, !isBusySession(decoded) {
                    streamingReasoningPart = nil; streamingPartTexts = [:]; streamingDraftMessageIDs.removeAll()
                }
            }
        case "session.updated":
            let infoVal = props["info"]?.value ?? props["session"]?.value
            if let infoObj = infoVal, JSONSerialization.isValidJSONObject(infoObj),
               let data = try? JSONSerialization.data(withJSONObject: infoObj),
               let session = try? JSONDecoder().decode(Session.self, from: data) {
                if let idx = sessions.firstIndex(where: { $0.id == session.id }) { sessions[idx] = session }
                else { sessions.insert(session, at: 0) }
            }
        case "message.updated":
            let eventSessionID = props["sessionID"]?.value as? String
            if Self.shouldProcessMessageEvent(eventSessionID: eventSessionID, currentSessionID: currentSessionID) {
                streamingReasoningPart = nil; streamingPartTexts = [:]; streamingDraftMessageIDs.removeAll()
                await loadMessages(); await loadSessionDiff()
            }
        case "message.part.updated":
            if let sessionID = props["sessionID"]?.value as? String, sessionID == currentSessionID {
                let partObj = props["part"]?.value as? [String: Any]
                let msgID = partObj?["messageID"] as? String
                let partID = partObj?["id"] as? String
                let partType = (partObj?["type"] as? String) ?? "text"
                if let msgID, let partID {
                    let key = "\(msgID):\(partID)"
                    if let delta = props["delta"]?.value as? String, !delta.isEmpty {
                        let text = (streamingPartTexts[key] ?? "") + delta
                        streamingPartTexts[key] = text
                        if partType == "reasoning" {
                            streamingReasoningPart = Part(id: partID, messageID: msgID, sessionID: sessionID,
                                                          type: "reasoning", text: nil, tool: nil, callID: nil, state: nil, metadata: nil, files: nil)
                        } else {
                            upsertStreamingMessage(messageID: msgID, partID: partID, sessionID: sessionID, type: partType, text: text)
                        }
                        refreshSessionActivityText(sessionID: sessionID)
                    } else {
                        clearStreamingState(messageID: msgID)
                        await loadMessages(); await loadSessionDiff()
                    }
                }
            }
        case "permission.asked":
            if let perm = PermissionController.parseAskedEvent(properties: props),
               !pendingPermissions.contains(where: { $0.id == perm.id }) {
                pendingPermissions.append(perm)
            }
        case "permission.replied":
            PermissionController.applyRepliedEvent(properties: props, to: &pendingPermissions)
        case "todo.updated":
            if let sessionID = props["sessionID"]?.value as? String,
               let todosObj = props["todos"]?.value, JSONSerialization.isValidJSONObject(todosObj),
               let todosData = try? JSONSerialization.data(withJSONObject: todosObj),
               let decoded = try? JSONDecoder().decode([TodoItem].self, from: todosData) {
                sessionTodos[sessionID] = decoded
            }
        default: break
        }
    }

    // MARK: - Internal Helpers

    private func isBusySession(_ status: SessionStatus?) -> Bool {
        guard let type = status?.type else { return false }
        return type == "busy" || type == "retry"
    }

    private func bootstrapSyncCurrentSession(reason: String) async {
        guard currentSessionID != nil else { return }
        await loadMessages()
        await refreshPendingPermissions()
        await syncSessionStatusesFromPoll()
    }

    private func syncSessionStatusesFromPoll(markMissingBusyAsIdle: Bool = true) async {
        guard isConnected else { return }
        guard let statuses = try? await apiClient.sessionStatus() else { return }
        mergePolledSessionStatuses(statuses, markMissingBusyAsIdle: markMissingBusyAsIdle)
    }

    private func mergePolledSessionStatuses(_ statuses: [String: SessionStatus], markMissingBusyAsIdle: Bool) {
        let now = Date()
        for (sid, st) in statuses {
            if let updatedAt = sessionStatusUpdatedAt[sid], now.timeIntervalSince(updatedAt) < 5 { continue }
            let prev = sessionStatuses[sid]
            sessionStatuses[sid] = st
            updateSessionActivity(sessionID: sid, previous: prev, current: st)
            if sid == currentSessionID, !isBusySession(st) {
                streamingReasoningPart = nil; streamingPartTexts = [:]; streamingDraftMessageIDs.removeAll()
            }
        }
        guard markMissingBusyAsIdle else { return }
        for (sid, prev) in sessionStatuses {
            guard statuses[sid] == nil else { continue }
            guard prev.type == "busy" || prev.type == "retry" else { continue }
            if let updatedAt = sessionStatusUpdatedAt[sid], now.timeIntervalSince(updatedAt) < 5 { continue }
            let idle = SessionStatus(type: "idle", attempt: nil, message: nil, next: nil)
            sessionStatuses[sid] = idle
            updateSessionActivity(sessionID: sid, previous: prev, current: idle)
            if sid == currentSessionID {
                streamingReasoningPart = nil; streamingPartTexts = [:]; streamingDraftMessageIDs.removeAll()
            }
        }
    }

    private func updateSessionActivity(sessionID: String, previous: SessionStatus?, current: SessionStatus) {
        sessionActivities[sessionID] = ActivityTracker.updateSessionActivity(
            sessionID: sessionID, previous: previous, current: current,
            existing: sessionActivities[sessionID], messages: messages,
            currentSessionID: currentSessionID,
            hasActiveStreaming: streamingReasoningPart?.sessionID == sessionID || !streamingPartTexts.isEmpty || !streamingDraftMessageIDs.isEmpty
        )
    }

    private func refreshSessionActivityText(sessionID: String) {
        guard isBusySession(sessionStatuses[sessionID]) else { return }
        guard sessionActivities[sessionID]?.state == .running else { return }
        let next = ActivityTracker.bestSessionActivityText(
            sessionID: sessionID, currentSessionID: currentSessionID,
            sessionStatuses: sessionStatuses, messages: messages,
            streamingReasoningPart: streamingReasoningPart, streamingPartTexts: streamingPartTexts
        )
        setSessionActivityText(sessionID: sessionID, next)
    }

    private func setSessionActivityText(sessionID: String, _ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard var a = sessionActivities[sessionID], a.state == .running else { return }
        if a.text == trimmed { return }
        let now = Date()
        let delay = ActivityTracker.debounceDelay(lastChangeAt: activityTextLastChangeAt[sessionID], now: now)
        if delay == 0 {
            a.text = trimmed; sessionActivities[sessionID] = a; activityTextLastChangeAt[sessionID] = now
            activityTextPendingTask[sessionID]?.cancel(); activityTextPendingTask[sessionID] = nil
            return
        }
        activityTextPendingTask[sessionID]?.cancel()
        activityTextPendingTask[sessionID] = Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled else { return }
            guard self.isBusySession(self.sessionStatuses[sessionID]) else { return }
            let best = ActivityTracker.bestSessionActivityText(
                sessionID: sessionID, currentSessionID: self.currentSessionID,
                sessionStatuses: self.sessionStatuses, messages: self.messages,
                streamingReasoningPart: self.streamingReasoningPart, streamingPartTexts: self.streamingPartTexts
            )
            self.setSessionActivityText(sessionID: sessionID, best)
        }
    }

    private func upsertStreamingMessage(messageID: String, partID: String, sessionID: String, type: String, text: String) {
        let part = Part(id: partID, messageID: messageID, sessionID: sessionID, type: type,
                        text: text, tool: nil, callID: nil, state: nil, metadata: nil, files: nil)
        if let idx = messages.firstIndex(where: { $0.info.id == messageID }) {
            var updatedParts = messages[idx].parts
            if let partIdx = updatedParts.firstIndex(where: { $0.id == partID }) { updatedParts[partIdx] = part }
            else { updatedParts.append(part) }
            messages[idx] = MessageWithParts(info: messages[idx].info, parts: updatedParts)
            partsByMessage[messageID] = updatedParts
            streamingDraftMessageIDs.insert(messageID)
            return
        }
        let now = Int(Date().timeIntervalSince1970 * 1000)
        let message = Message(id: messageID, sessionID: sessionID, role: "assistant", parentID: messages.last?.info.id,
                              providerID: nil, modelID: nil, model: nil, error: nil,
                              time: Message.TimeInfo(created: now, completed: now), finish: nil, tokens: nil, cost: nil)
        messages.append(MessageWithParts(info: message, parts: [part]))
        partsByMessage[messageID] = [part]
        streamingDraftMessageIDs.insert(messageID)
    }

    private func clearStreamingState(messageID: String) {
        for key in streamingPartTexts.keys where key.hasPrefix("\(messageID):") { streamingPartTexts.removeValue(forKey: key) }
        if streamingReasoningPart?.messageID == messageID { streamingReasoningPart = nil }
        streamingDraftMessageIDs.remove(messageID)
    }

#if DEBUG
    func processSSEEventForTesting(_ event: SSEEvent) async {
        await handleSSEEvent(event)
    }
#endif

    // MARK: - Full Refresh

    func refresh() async {
        await testConnection()
        if isConnected {
            await loadProvidersConfig()
            await loadSessions()
            await loadMessages()
            await refreshPendingPermissions()
            await loadSessionDiff()
            await loadSessionTodos()
            await loadFileTree()
            await loadFileStatus()
            await syncSessionStatusesFromPoll()
        }
    }

    func loadProvidersConfig() async {
        do {
            let resp = try await apiClient.providers()
            providersResponse = resp; providerConfigError = nil
            var idx: [String: ProviderModel] = [:]
            var presets: [ModelPreset] = []
            for p in resp.providers {
                for (modelID, m) in p.models {
                    let key = "\(p.id)/\(modelID)"
                    idx[key] = m
                    let displayName = m.name ?? modelID
                    presets.append(ModelPreset(displayName: displayName, providerID: p.id, modelID: modelID))
                }
            }
            providerModelsIndex = idx
            // Sort: provider name then model name
            presets.sort { ($0.providerID, $0.displayName) < ($1.providerID, $1.displayName) }
            modelPresets = presets

            // Select default model if none selected yet
            if let def = resp.default, selectedModelIndex == 0 || selectedModelIndex >= presets.count {
                if let defaultIdx = presets.firstIndex(where: { $0.providerID == def.providerID && $0.modelID == def.modelID }) {
                    selectedModelIndex = defaultIdx
                }
            }
        } catch { providerConfigError = error.localizedDescription }
    }
}

// MARK: - Supporting Types

struct PendingPermission: Identifiable {
    var id: String { "\(sessionID)/\(permissionID)" }
    let sessionID: String
    let permissionID: String
    let permission: String?
    let patterns: [String]
    let allowAlways: Bool
    let tool: String?
    let description: String
}

struct SessionActivity: Identifiable {
    enum State { case running, completed }
    var id: String { sessionID }
    let sessionID: String
    var state: State
    var text: String
    let startedAt: Date
    var endedAt: Date?
    var anchorMessageID: String?

    func elapsedSeconds(now: Date = Date()) -> Int {
        max(0, Int((endedAt ?? now).timeIntervalSince(startedAt)))
    }

    func elapsedString(now: Date = Date()) -> String {
        let secs = elapsedSeconds(now: now)
        return String(format: "%d:%02d", secs / 60, secs % 60)
    }
}
