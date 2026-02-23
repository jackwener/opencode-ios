//
//  PatchPartView.swift
//  OpenCode
//

import SwiftUI

struct PatchPartView: View {
    let part: Part
    let workspaceDirectory: String?
    let onOpenResolvedPath: (String) -> Void
    let onOpenFilesTab: () -> Void
    @State private var showOpenFileSheet = false

    var body: some View {
        let fileCount = part.files?.count ?? 0
        Button {
            let paths = part.filePathsForNavigation
            if paths.count == 1 { openFile(paths[0]) }
            else if paths.count > 1 { showOpenFileSheet = true }
            else { onOpenFilesTab() }
        } label: {
            HStack(spacing: 10) {
                // Icon with gradient background
                Image(systemName: "doc.badge.gearshape.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(AppTheme.warning.gradient)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                VStack(alignment: .leading, spacing: 1) {
                    Text(L10n.patchFilesChanged(fileCount))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(L10n.t(.toolOpenFile))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius, style: .continuous))
            .shadow(color: AppTheme.cardShadow, radius: AppTheme.cardShadowRadius, y: AppTheme.cardShadowY)
        }
        .buttonStyle(.plain)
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
