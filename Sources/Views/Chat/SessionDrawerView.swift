//
//  SessionDrawerView.swift
//  OpenCode
//
//  Left-side drawer sidebar for session list (ChatGPT-style)
//

import SwiftUI

struct SessionDrawerView: View {
    @Bindable var state: AppState
    @Binding var isOpen: Bool

    @State private var dragOffset: CGFloat = 0

    private let drawerWidth: CGFloat = 300

    var body: some View {
        ZStack(alignment: .leading) {
            // Dimmed overlay
            if isOpen {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture { close() }
                    .transition(.opacity)
            }

            // Drawer panel
            HStack(spacing: 0) {
                drawerContent
                    .frame(width: drawerWidth)
                    .background(.regularMaterial)
                    .offset(x: isOpen ? dragOffset : -drawerWidth)

                Spacer(minLength: 0)
            }
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.86), value: isOpen)
        .gesture(
            DragGesture()
                .onChanged { value in
                    if isOpen {
                        dragOffset = min(0, value.translation.width)
                    }
                }
                .onEnded { value in
                    if isOpen {
                        if value.translation.width < -80 || value.predictedEndTranslation.width < -120 {
                            close()
                        }
                        dragOffset = 0
                    }
                }
        )
    }

    private var drawerContent: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text(L10n.t(.sessionsTitle))
                    .font(.title2.bold())
                Spacer()
                Button {
                    Task { await state.createSession(); close() }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(AppTheme.primary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 12)

            Divider()

            // Session list
            if state.sessions.isEmpty {
                Spacer()
                VStack(spacing: 8) {
                    Image(systemName: "bubble.left.and.bubble.right")
                        .font(.largeTitle)
                        .foregroundStyle(.quaternary)
                    Text(L10n.t(.sessionsEmptyDescription))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 20)
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(state.sortedSessions) { session in
                            DrawerSessionRow(
                                session: session,
                                status: state.sessionStatuses[session.id],
                                isSelected: state.currentSessionID == session.id
                            ) {
                                state.selectSession(session)
                                close()
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                .refreshable { await state.refreshSessions() }
            }
        }
    }

    private func close() {
        withAnimation { isOpen = false }
    }
}

// MARK: - Drawer Session Row

private struct DrawerSessionRow: View {
    let session: Session
    let status: SessionStatus?
    let isSelected: Bool
    let onSelect: () -> Void

    private var isBusy: Bool {
        guard let status else { return false }
        return status.type == "busy" || status.type == "retry"
    }

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                // Activity indicator
                Circle()
                    .fill(isSelected ? AppTheme.primary : (isBusy ? AppTheme.primary.opacity(0.6) : Color(.systemGray4)))
                    .frame(width: 8, height: 8)

                VStack(alignment: .leading, spacing: 2) {
                    Text(session.title.isEmpty ? L10n.t(.sessionsUntitled) : session.title)
                        .font(.subheadline.weight(isSelected ? .semibold : .regular))
                        .foregroundStyle(isSelected ? AppTheme.primary : .primary)
                        .lineLimit(1)

                    Text(formattedDate(session.time.updated))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)

                if isBusy {
                    ProgressView()
                        .scaleEffect(0.6)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? AppTheme.primary.opacity(0.1) : Color.clear)
            )
            .padding(.horizontal, 8)
        }
        .buttonStyle(.plain)
    }

    private func formattedDate(_ timestamp: Int) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000)
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.locale = Locale.current
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
