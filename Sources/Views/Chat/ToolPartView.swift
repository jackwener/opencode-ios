//
//  ToolPartView.swift
//  OpenCode
//

import SwiftUI

struct ToolPartView: View {
    let part: Part
    let sessionTodos: [TodoItem]
    let workspaceDirectory: String?
    let onOpenResolvedPath: (String) -> Void
    @State private var isExpanded: Bool
    @State private var showOpenFileSheet = false

    init(part: Part, sessionTodos: [TodoItem], workspaceDirectory: String?, onOpenResolvedPath: @escaping (String) -> Void) {
        self.part = part
        self.sessionTodos = sessionTodos
        self.workspaceDirectory = workspaceDirectory
        self.onOpenResolvedPath = onOpenResolvedPath
        self._isExpanded = State(initialValue: part.stateDisplay?.lowercased() == "running")
    }

    private var toolDisplayName: String {
        let raw = part.tool ?? "tool"
        if raw == "apply_patch" { return "patch" }
        return raw
    }

    private var isRunning: Bool { part.stateDisplay?.lowercased() == "running" }

    private var toolIcon: String {
        switch part.tool {
        case "todowrite": return "checklist"
        case "apply_patch": return "doc.badge.gearshape.fill"
        case "read": return "doc.text.fill"
        case "write": return "square.and.pencil"
        case "bash", "shell": return "terminal.fill"
        case "glob", "grep", "find": return "magnifyingglass"
        default: return "wrench.and.screwdriver.fill"
        }
    }

    private var toolAccentColor: Color {
        switch part.tool {
        case "todowrite": return AppTheme.success
        case "bash", "shell": return AppTheme.accent
        default: return AppTheme.primary
        }
    }

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            VStack(alignment: .leading, spacing: 8) {
                if let reason = part.toolReason ?? part.metadata?.title, !reason.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.t(.toolReason)).font(.caption2).foregroundStyle(.secondary)
                        Text(reason).font(.caption2).frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                if part.tool == "todowrite" {
                    let todos = part.toolTodos.isEmpty ? sessionTodos : part.toolTodos
                    if !todos.isEmpty { TodoListInlineView(todos: todos) }
                }
                if part.tool != "todowrite",
                   let input = part.toolInputSummary ?? part.metadata?.input, !input.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.t(.toolCommandInput)).font(.caption2).foregroundStyle(.secondary)
                        Text(input).font(AppTheme.monoFont)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.systemGray5).opacity(0.5))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }
                if let path = part.metadata?.path {
                    LabeledContent(L10n.t(.toolPath), value: path)
                }
                if part.tool != "todowrite", let output = part.toolOutput, !output.isEmpty {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L10n.t(.toolOutput)).font(.caption2).foregroundStyle(.secondary)
                        Text(output).font(AppTheme.monoFont)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.systemGray5).opacity(0.5))
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }
                if !part.filePathsForNavigation.isEmpty {
                    ForEach(part.filePathsForNavigation, id: \.self) { path in
                        Button { openFile(path) } label: {
                            Label(L10n.toolOpenFileLabel(path: path), systemImage: "folder.badge.plus").font(.caption2)
                        }
                    }
                }
            }
            .font(.caption2)
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: toolIcon)
                    .font(.caption)
                    .foregroundStyle(toolAccentColor)
                    .frame(width: 18, height: 18)
                Text(toolDisplayName)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(toolAccentColor)
                if let reason = part.toolReason ?? part.metadata?.title, !reason.isEmpty {
                    Text(reason)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                } else if let status = part.stateDisplay, !status.isEmpty {
                    Text(status)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if isRunning {
                    ProgressView().scaleEffect(0.5)
                } else if part.stateDisplay?.lowercased() == "completed" {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.success)
                }
                if !part.filePathsForNavigation.isEmpty {
                    Button {
                        if part.filePathsForNavigation.count == 1 { openFile(part.filePathsForNavigation[0]) }
                        else { showOpenFileSheet = true }
                    } label: {
                        Image(systemName: "arrow.up.right.square").font(.caption2).foregroundStyle(.secondary)
                    }.buttonStyle(.plain)
                }
            }
        }
        .onChange(of: part.stateDisplay) { _, newValue in
            if newValue?.lowercased() == "completed" { isExpanded = false }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
        .shadow(color: AppTheme.cardShadow, radius: AppTheme.cardShadowRadius, y: AppTheme.cardShadowY)
        .confirmationDialog(L10n.t(.toolOpenFile), isPresented: $showOpenFileSheet) {
            ForEach(part.filePathsForNavigation, id: \.self) { path in
                Button(L10n.toolOpenFileLabel(path: path)) { openFile(path) }
            }
            Button(L10n.t(.commonCancel), role: .cancel) {}
        } message: { Text(L10n.t(.toolSelectFile)) }
    }

    private func openFile(_ path: String) {
        let raw = path.trimmingCharacters(in: .whitespacesAndNewlines)
        let p = PathNormalizer.resolveWorkspaceRelativePath(raw, workspaceDirectory: workspaceDirectory)
        guard !p.isEmpty else { return }
        onOpenResolvedPath(p)
    }
}
