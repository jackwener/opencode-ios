//
//  MessageRowView.swift
//  OpenCode
//

import SwiftUI
import MarkdownUI

struct MessageRowView: View {
    let message: MessageWithParts
    let sessionTodos: [TodoItem]
    let workspaceDirectory: String?
    let onOpenResolvedPath: (String) -> Void
    let onOpenFilesTab: () -> Void
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.colorScheme) private var colorScheme

    private var cardGridColumnCount: Int { sizeClass == .regular ? 3 : 2 }
    private var cardGridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 10), count: cardGridColumnCount)
    }

    private enum AssistantBlock: Identifiable {
        case text(Part)
        case cards([Part])

        var id: String {
            switch self {
            case .text(let p): return "text-\(p.id)"
            case .cards(let parts):
                let first = parts.first?.id ?? "nil"
                let last = parts.last?.id ?? "nil"
                return "cards-\(first)-\(last)"
            }
        }
    }

    private var assistantBlocks: [AssistantBlock] {
        var blocks: [AssistantBlock] = []
        var buffer: [Part] = []

        func flushBuffer() {
            guard !buffer.isEmpty else { return }
            blocks.append(.cards(buffer))
            buffer.removeAll(keepingCapacity: true)
        }

        for part in message.parts {
            if part.isReasoning { continue }
            if part.isTool || part.isPatch { buffer.append(part); continue }
            if part.isStepStart || part.isStepFinish { continue }
            if part.isText { flushBuffer(); blocks.append(.text(part)) }
            else { flushBuffer() }
        }
        flushBuffer()
        return blocks
    }

    @ViewBuilder
    private func markdownText(_ text: String) -> some View {
        if MessageRowView.hasMarkdownSyntax(text) {
            Markdown(text).textSelection(.enabled)
        } else {
            Text(text).textSelection(.enabled)
        }
    }

    static func hasMarkdownSyntax(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        let signals = ["```", "`", "**", "__", "#", "- ", "* ", "+ ", "1. ", "[", "](", "> ", "|", "~~"]
        if signals.contains(where: { trimmed.contains($0) }) { return true }
        return trimmed.contains("\n\n")
    }

    var body: some View {
        if message.info.isUser {
            userMessageView
        } else {
            assistantMessageView
        }
    }


    private var userBubbleColor: Color {
        colorScheme == .dark ? AppTheme.userBubble : AppTheme.userBubbleLight
    }

    private var userMessageView: some View {
        HStack(alignment: .top, spacing: 8) {
            Spacer(minLength: 48)

            VStack(alignment: .trailing, spacing: 4) {
                ForEach(message.parts.filter { $0.isText }, id: \.id) { part in
                    markdownText(part.text ?? "")
                        .font(.body)
                        .foregroundStyle(colorScheme == .dark ? .white : .primary)
                        .padding(.horizontal, AppTheme.bubbleHPadding)
                        .padding(.vertical, AppTheme.bubbleVPadding)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .background(userBubbleColor)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.bubbleRadius, style: .continuous))

                if let model = message.info.resolvedModel {
                    Text("\(model.providerID)/\(model.modelID)")
                        .font(.caption2).foregroundStyle(.tertiary)
                }
            }

            // User avatar indicator
            Circle()
                .fill(AppTheme.primary.opacity(0.15))
                .frame(width: 28, height: 28)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(AppTheme.primary)
                )
        }
    }

    // MARK: - Assistant Message (Left-aligned)

    private var assistantMessageView: some View {
        HStack(alignment: .top, spacing: 8) {
            // AI avatar indicator
            Circle()
                .fill(
                    LinearGradient(
                        colors: [AppTheme.primary.opacity(0.15), AppTheme.accent.opacity(0.15)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .frame(width: 28, height: 28)
                .overlay(
                    Image(systemName: "sparkles")
                        .font(.system(size: 13))
                        .foregroundStyle(AppTheme.primary)
                )

            VStack(alignment: .leading, spacing: 8) {
                ForEach(assistantBlocks) { block in
                    switch block {
                    case .text(let part):
                        markdownText(part.text ?? "")
                            .font(.body)
                            .padding(.horizontal, AppTheme.bubbleHPadding)
                            .padding(.vertical, AppTheme.bubbleVPadding)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                colorScheme == .dark
                                    ? Color.white.opacity(0.06)
                                    : AppTheme.assistantBubble
                            )
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.bubbleRadius, style: .continuous))
                    case .cards(let parts):
                        VStack(spacing: 6) {
                            ForEach(parts, id: \.id) { part in cardView(part) }
                        }
                    }
                }
                if let err = message.info.errorMessageForDisplay {
                    Text(err)
                        .font(.caption).foregroundStyle(.white)
                        .padding(.horizontal, 12).padding(.vertical, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppTheme.danger.gradient)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
                }
            }
        }
    }

    @ViewBuilder
    private func cardView(_ part: Part) -> some View {
        if part.isTool {
            ToolPartView(part: part, sessionTodos: sessionTodos, workspaceDirectory: workspaceDirectory, onOpenResolvedPath: onOpenResolvedPath)
        } else if part.isPatch {
            PatchPartView(part: part, workspaceDirectory: workspaceDirectory, onOpenResolvedPath: onOpenResolvedPath, onOpenFilesTab: onOpenFilesTab)
        } else {
            EmptyView()
        }
    }
}
