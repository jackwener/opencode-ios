//
//  PermissionCardView.swift
//  OpenCode
//

import SwiftUI

struct PermissionCardView: View {
    let permission: PendingPermission
    let onRespond: (APIClient.PermissionResponse) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.shield.fill")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(AppTheme.warning.gradient)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                VStack(alignment: .leading, spacing: 1) {
                    Text(L10n.t(.permissionRequired))
                        .font(.subheadline.weight(.semibold))
                    if let name = permission.permission, !name.isEmpty {
                        Text(name)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Text(permission.description)
                .font(.callout)
                .foregroundStyle(.secondary)

            if !permission.patterns.isEmpty {
                Text(permission.patterns.joined(separator: ", "))
                    .font(AppTheme.monoFont)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray5).opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            // Action buttons
            HStack(spacing: 10) {
                Button {
                    onRespond(.once)
                } label: {
                    Label(L10n.t(.permissionAllowOnce), systemImage: "checkmark")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.success)

                Button {
                    onRespond(.always)
                } label: {
                    Text(L10n.t(.permissionAllowAlways))
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.primary)
                .disabled(!permission.allowAlways)
            }

            Button {
                onRespond(.reject)
            } label: {
                Text(L10n.t(.permissionReject))
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(AppTheme.danger)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius + 2, style: .continuous))
        .shadow(color: AppTheme.cardShadow, radius: AppTheme.cardShadowRadius + 2, y: AppTheme.cardShadowY)
    }
}
