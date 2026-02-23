//
//  SessionListView.swift
//  OpenCode
//
//  Note: SessionListView is no longer used (replaced by SessionDrawerView).
//  Only SessionRowView remains, used by SplitSidebarView on iPad.
//

import SwiftUI

struct SessionRowView: View {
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
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.title.isEmpty ? L10n.t(.sessionsUntitled) : session.title)
                        .font(.headline)
                        .foregroundStyle(isBusy ? AppTheme.primary : .primary)
                    HStack(spacing: 8) {
                        Text(formattedDate(session.time.updated))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let status {
                            Text(statusLabel(status))
                                .font(.caption)
                                .foregroundStyle(statusColor(status))
                        }
                    }
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(AppTheme.primary)
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
        .listRowBackground(isSelected ? AppTheme.primary.opacity(0.08) : Color.clear)
    }

    private func formattedDate(_ timestamp: Int) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000)
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        formatter.locale = Locale.current
        return formatter.localizedString(for: date, relativeTo: Date())
    }

    private func statusLabel(_ status: SessionStatus) -> String {
        switch status.type {
        case "busy": return L10n.t(.sessionsStatusBusy)
        case "retry": return L10n.t(.sessionsStatusRetry)
        default: return L10n.t(.sessionsStatusIdle)
        }
    }

    private func statusColor(_ status: SessionStatus) -> Color {
        switch status.type {
        case "busy", "retry": return AppTheme.primary
        default: return .secondary
        }
    }
}
