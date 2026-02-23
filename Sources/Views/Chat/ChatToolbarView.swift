//
//  ChatToolbarView.swift
//  OpenCode
//

import SwiftUI

struct ChatToolbarView: View {
    @Bindable var state: AppState
    @Binding var showSessionList: Bool
    @Binding var showRenameAlert: Bool
    @Binding var renameText: String
    var showSettingsInToolbar: Bool
    var onSettingsTap: (() -> Void)?

    private var sessionTitle: String {
        state.currentSession?.title ?? L10n.t(.sessionsUntitled)
    }

    var body: some View {
        HStack(spacing: 12) {
            // Left: sidebar button
            Button { showSessionList = true } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.primary)
            }

            Spacer()

            // Center: session title (tappable to rename)
            Button {
                renameText = state.currentSession?.title ?? ""
                showRenameAlert = true
            } label: {
                HStack(spacing: 5) {
                    Text(sessionTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.tertiary)
                }
            }

            Spacer()

            // Right: actions
            HStack(spacing: 14) {
                Button { Task { await state.createSession() } } label: {
                    Image(systemName: "square.and.pencil")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.primary)
                }

                ContextUsageButton(state: state)

                if showSettingsInToolbar, let onSettingsTap {
                    Button { onSettingsTap() } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.primary)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .floatingToolbar()
    }
}
