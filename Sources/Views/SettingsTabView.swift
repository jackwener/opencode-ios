//
//  SettingsTabView.swift
//  OpenCode
//

import SwiftUI

struct SettingsTabView: View {
    @Bindable var state: AppState

    var body: some View {
        NavigationStack {
            Form {
                // Server section
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "server.rack")
                            .font(.system(size: 14))
                            .foregroundStyle(.white)
                            .frame(width: 28, height: 28)
                            .background(AppTheme.primary.gradient)
                            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        TextField(L10n.t(.settingsServerAddress), text: $state.serverURL)
                            .textContentType(.URL)
                            .autocapitalization(.none)
                    }

                    TextField(L10n.t(.settingsUsername), text: $state.username)
                        .textContentType(.username)
                        .autocapitalization(.none)

                    SecureField(L10n.t(.settingsPassword), text: $state.password)
                        .textContentType(.password)

                    HStack {
                        Text(L10n.t(.settingsStatus))
                        Spacer()
                        if state.isConnected {
                            Label(L10n.t(.settingsConnected), systemImage: "checkmark.circle.fill")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.success)
                        } else {
                            Label(L10n.t(.settingsDisconnected), systemImage: "xmark.circle.fill")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.danger)
                        }
                    }

                    if let error = state.connectionError {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(AppTheme.danger)
                    }

                    Button {
                        Task { await state.refresh() }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.triangle.2.circlepath")
                            Text(L10n.t(.settingsTestConnection))
                        }
                        .font(.subheadline.weight(.medium))
                    }
                    .tint(AppTheme.primary)
                } header: {
                    Label(L10n.t(.settingsServerAddress), systemImage: "network")
                        .font(.caption.weight(.semibold))
                        .textCase(.uppercase)
                        .foregroundStyle(.secondary)
                }

                // Model section
                Section {
                    if state.modelPresets.isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: state.isConnected ? "arrow.clockwise" : "wifi.slash")
                                .foregroundStyle(.secondary)
                            Text(state.isConnected ? L10n.t(.appLoading) : L10n.t(.settingsDisconnected))
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Picker("Model", selection: $state.selectedModelIndex) {
                            ForEach(Array(state.modelPresets.enumerated()), id: \.element.id) { index, preset in
                                Text("\(preset.providerID) / \(preset.displayName)")
                                    .tag(index)
                            }
                        }
                        .pickerStyle(.navigationLink)
                    }
                } header: {
                    Label("Model", systemImage: "cpu")
                        .font(.caption.weight(.semibold))
                        .textCase(.uppercase)
                        .foregroundStyle(.secondary)
                }

                // Appearance section
                Section {
                    Picker(L10n.t(.settingsTheme), selection: $state.themePreference) {
                        Text(L10n.t(.settingsAutoTheme)).tag("auto")
                        Text(L10n.t(.settingsLightTheme)).tag("light")
                        Text(L10n.t(.settingsDarkTheme)).tag("dark")
                    }
                    Picker(L10n.t(.settingsLanguage), selection: $state.languagePreference) {
                        ForEach(L10n.Language.allCases) { lang in
                            Text(lang.displayName).tag(lang.rawValue)
                        }
                    }
                } header: {
                    Label(L10n.t(.settingsAppearance), systemImage: "paintbrush")
                        .font(.caption.weight(.semibold))
                        .textCase(.uppercase)
                        .foregroundStyle(.secondary)
                }

                // About section
                Section {
                    if let version = state.serverVersion {
                        LabeledContent("Server Version", value: version)
                    }
                    LabeledContent("Client", value: "OpenCode iOS")
                } header: {
                    Label("About", systemImage: "info.circle")
                        .font(.caption.weight(.semibold))
                        .textCase(.uppercase)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(L10n.t(.settingsTitle))
        }
    }
}
