//
//  StreamingReasoningView.swift
//  OpenCode
//

import SwiftUI

struct StreamingReasoningView: View {
    let part: Part
    @Bindable var state: AppState

    private var displayText: String {
        let key = "\(part.messageID):\(part.id)"
        return state.streamingPartTexts[key] ?? part.text ?? ""
    }

    var body: some View {
        if !displayText.isEmpty {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "brain.head.profile")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.accent.opacity(0.6))
                    .frame(width: 16, height: 16)
                Text(displayText)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .italic()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(AppTheme.accent.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }
}
