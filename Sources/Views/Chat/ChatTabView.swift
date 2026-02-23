//
//  ChatTabView.swift
//  OpenCode
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

private enum MessageGroupItem: Identifiable {
    case user(MessageWithParts)
    case assistantMerged([MessageWithParts])

    var id: String {
        switch self {
        case .user(let m): return m.info.id
        case .assistantMerged(let msgs): return msgs.map { $0.info.id }.joined(separator: "+")
        }
    }

    var messageIDs: [String] {
        switch self {
        case .user(let m): return [m.info.id]
        case .assistantMerged(let msgs): return msgs.map { $0.info.id }
        }
    }
}

struct ChatTabView: View {
    @Bindable var state: AppState
    var showSettingsInToolbar: Bool = false
    var onSettingsTap: (() -> Void)?
    @State private var inputText = ""
    @State private var isSending = false
    @State private var showSessionList = false
    @State private var showRenameAlert = false
    @State private var renameText = ""
    @State private var scrollTarget: String?

    private var isCurrentSessionBusy: Bool { state.isBusy }

    private var lastUserMessageIDInCurrentSession: String? {
        guard let sid = state.currentSessionID else { return nil }
        return state.messages.last(where: { $0.info.sessionID == sid && $0.info.isUser })?.info.id
    }

    private struct TurnActivity: Identifiable {
        let id: String
        let state: SessionActivity.State
        let text: String
        let startedAt: Date
        let endedAt: Date?

        func elapsedSeconds(now: Date = Date()) -> Int {
            max(0, Int((endedAt ?? now).timeIntervalSince(startedAt)))
        }
        func elapsedString(now: Date = Date()) -> String {
            let secs = elapsedSeconds(now: now)
            return String(format: "%d:%02d", secs / 60, secs % 60)
        }
    }

    private enum ChatItem: Identifiable {
        case group(MessageGroupItem)
        case activity(TurnActivity)

        var id: String {
            switch self {
            case .group(let g): return "g-\(g.id)"
            case .activity(let a): return "a-\(a.id)"
            }
        }
    }

    private enum TurnActivityMode { case completedOnly, runningOnly }

    private func turnActivitiesForCurrentSession(_ mode: TurnActivityMode) -> [TurnActivity] {
        guard let sid = state.currentSessionID else { return [] }
        let msgs = state.messages
        var userIndices: [Int] = []
        for (i, m) in msgs.enumerated() {
            if m.info.sessionID == sid && m.info.isUser { userIndices.append(i) }
        }
        if userIndices.isEmpty { return [] }
        let lastUserID = lastUserMessageIDInCurrentSession
        var result: [TurnActivity] = []
        for (pos, ui) in userIndices.enumerated() {
            let userMsg = msgs[ui]
            let nextUserIndex = (pos + 1 < userIndices.count) ? userIndices[pos + 1] : msgs.count
            var lastAssistant: Message? = nil
            for j in (ui + 1)..<nextUserIndex {
                if msgs[j].info.isAssistant { lastAssistant = msgs[j].info }
            }
            let startedAt = Date(timeIntervalSince1970: Double(userMsg.info.time.created) / 1000.0)
            let completedAt: Date? = {
                guard let a = lastAssistant, let c = a.time.completed else { return nil }
                return Date(timeIntervalSince1970: Double(c) / 1000.0)
            }()
            let fallbackEndAt: Date? = {
                guard let a = lastAssistant else { return nil }
                return Date(timeIntervalSince1970: Double(a.time.created) / 1000.0)
            }()
            let endedAt = completedAt ?? fallbackEndAt
            let isLatestTurn = (userMsg.info.id == lastUserID)
            let isRunning = isLatestTurn && isCurrentSessionBusy
            switch mode {
            case .runningOnly:
                guard isRunning else { continue }
                result.append(TurnActivity(id: userMsg.info.id, state: .running,
                                           text: state.activityTextForSession(sid), startedAt: startedAt, endedAt: nil))
            case .completedOnly:
                guard !isRunning, endedAt != nil else { continue }
                result.append(TurnActivity(id: userMsg.info.id, state: .completed,
                                           text: L10n.t(.chatTurnCompleted), startedAt: startedAt, endedAt: endedAt))
            }
        }
        return result
    }

    private var chatItems: [ChatItem] {
        let activities = turnActivitiesForCurrentSession(.completedOnly)
        let activityByUserID = Dictionary(uniqueKeysWithValues: activities.map { ($0.id, $0) })
        let groups = messageGroups
        var items: [ChatItem] = []
        var currentUserID: String? = nil
        var seenAssistantForCurrentUser = false
        for group in groups {
            switch group {
            case .user(let m):
                if let uid = currentUserID, seenAssistantForCurrentUser, let a = activityByUserID[uid] {
                    items.append(.activity(a))
                }
                currentUserID = m.info.id
                seenAssistantForCurrentUser = false
                items.append(.group(group))
            case .assistantMerged:
                seenAssistantForCurrentUser = true
                items.append(.group(group))
            }
        }
        if let uid = currentUserID, seenAssistantForCurrentUser, let a = activityByUserID[uid] {
            items.append(.activity(a))
        }
        return items
    }

    private var runningTurnActivity: TurnActivity? {
        turnActivitiesForCurrentSession(.runningOnly).last
    }

    private var showLoadMoreHint: Bool {
        state.isCurrentSessionHistoryTruncated || state.isLoadingOlderMessagesInCurrentSession
    }

    private var messageGroups: [MessageGroupItem] {
        var result: [MessageGroupItem] = []
        var assistantBatch: [MessageWithParts] = []
        for msg in state.messages {
            if msg.info.isUser {
                if !assistantBatch.isEmpty { result.append(.assistantMerged(assistantBatch)); assistantBatch = [] }
                result.append(.user(msg))
            } else if msg.info.isAssistant {
                assistantBatch.append(msg)
                if msg.parts.contains(where: { $0.isText }) { break }
            }
            if msg.parts.contains(where: { $0.isText }) && !assistantBatch.isEmpty {
                // flush
            }
        }
        // Re-process properly
        result = []
        assistantBatch = []
        for msg in state.messages {
            if msg.info.isUser {
                if !assistantBatch.isEmpty { result.append(.assistantMerged(assistantBatch)); assistantBatch = [] }
                result.append(.user(msg))
            } else if msg.info.isAssistant {
                assistantBatch.append(msg)
            }
        }
        if !assistantBatch.isEmpty { result.append(.assistantMerged(assistantBatch)) }
        return result
    }

    private var emptySessionStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.sendButtonGradient)
            Text(L10n.t(.chatNoMessages))
                .font(.title3.weight(.semibold))
            Text(L10n.t(.chatSendPlaceholder))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 32)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ChatToolbarView(
                    state: state, showSessionList: $showSessionList,
                    showRenameAlert: $showRenameAlert, renameText: $renameText,
                    showSettingsInToolbar: showSettingsInToolbar, onSettingsTap: onSettingsTap
                )

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            if showLoadMoreHint {
                                HStack(spacing: 8) {
                                    if state.isLoadingOlderMessagesInCurrentSession { ProgressView().scaleEffect(0.7) }
                                    Text(state.isLoadingOlderMessagesInCurrentSession ? L10n.t(.chatLoadingMoreHistory) : L10n.t(.chatPullToLoadMore))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity).padding(.top, 2)
                            }

                            if messageGroups.isEmpty {
                                emptySessionStateView
                            } else {
                                ForEach(chatItems) { item in
                                    switch item {
                                    case .group(let group):
                                        switch group {
                                        case .user(let msg):
                                            MessageRowView(
                                                message: msg, sessionTodos: state.currentTodos,
                                                workspaceDirectory: state.currentSession?.directory,
                                                onOpenResolvedPath: openFileInChat, onOpenFilesTab: openFilesTab
                                            )
                                        case .assistantMerged(let msgs):
                                            ForEach(msgs) { msg in
                                                MessageRowView(
                                                    message: msg, sessionTodos: state.currentTodos,
                                                    workspaceDirectory: state.currentSession?.directory,
                                                    onOpenResolvedPath: openFileInChat, onOpenFilesTab: openFilesTab
                                                )
                                            }
                                        }
                                    case .activity(let activity):
                                        activityRow(activity)
                                    }
                                }
                            }

                            // Streaming reasoning
                            if let reasoningPart = state.streamingReasoningPart {
                                StreamingReasoningView(part: reasoningPart, state: state)
                                    .padding(.horizontal, 14)
                            }

                            // Pending permissions
                            ForEach(state.pendingPermissions) { perm in
                                PermissionCardView(permission: perm) { response in
                                    Task { await state.respondPermission(perm, response: response) }
                                }
                            }

                            // Running activity
                            if let running = runningTurnActivity {
                                activityRow(running)
                            }

                            Color.clear.frame(height: 1).id("bottom")
                        }
                        .padding(.horizontal, LayoutConstants.MessageList.horizontalPadding)
                        .padding(.vertical, LayoutConstants.MessageList.verticalPadding)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onChange(of: state.messages.count) { _, _ in
                        withAnimation { proxy.scrollTo("bottom") }
                    }
                }

                Divider()
                inputBar
            }
        }
        .overlay {
            SessionDrawerView(state: state, isOpen: $showSessionList)
        }
        .alert("Rename Session", isPresented: $showRenameAlert) {
            TextField("Title", text: $renameText)
            Button(L10n.t(.commonCancel), role: .cancel) {}
            Button(L10n.t(.commonOk)) {
                guard let sessionID = state.currentSessionID else { return }
                Task { await state.updateSessionTitle(sessionID: sessionID, title: renameText) }
            }
        }
        .onAppear {
            inputText = state.draftText(for: state.currentSessionID)
        }
        .onChange(of: state.currentSessionID) { oldSID, newSID in
            // Save draft for old session
            state.setDraftText(inputText, for: oldSID)
            // Restore draft for new session
            inputText = state.draftText(for: newSID)
        }
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(alignment: .bottom, spacing: 10) {
            if isCurrentSessionBusy {
                Button {
                    Task { await state.abortSession() }
                } label: {
                    Image(systemName: "stop.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(AppTheme.danger)
                        .symbolEffect(.pulse, options: .repeating)
                }
            }

            // Custom input field
            TextField(L10n.t(.chatSendPlaceholder), text: $inputText, axis: .vertical)
                .lineLimit(1...6)
                .disabled(isSending)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(AppTheme.inputBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.inputRadius, style: .continuous))
                .onSubmit { sendIfNotEmpty() }

            // Gradient send button
            let canSend = !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSending
            Button {
                sendIfNotEmpty()
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(
                        canSend
                            ? AnyShapeStyle(AppTheme.sendButtonGradient)
                            : AnyShapeStyle(Color(.systemGray4))
                    )
                    .clipShape(Circle())
            }
            .disabled(!canSend)
            .scaleEffect(canSend ? 1.0 : 0.9)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: canSend)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private func sendIfNotEmpty() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isSending else { return }
        isSending = true
        inputText = ""
        Task {
            _ = await state.sendMessage(text)
            isSending = false
        }
    }

    // MARK: - Activity Row

    @ViewBuilder
    private func activityRow(_ activity: TurnActivity) -> some View {
        HStack(spacing: 10) {
            if activity.state == .running {
                ProgressView()
                    .scaleEffect(0.6)
                    .frame(width: 18, height: 18)
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(AppTheme.success)
                    .font(.caption)
                    .frame(width: 18, height: 18)
            }
            Text(activity.text)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            TimelineView(.animation(minimumInterval: 1, paused: activity.state != .running)) { context in
                Text(activity.elapsedString(now: context.date))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 8)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - Navigation

    private func openFileInChat(_ path: String) {
        state.fileToOpenInFilesTab = path
        state.selectedTab = 1
    }

    private func openFilesTab() {
        state.selectedTab = 1
    }
}
