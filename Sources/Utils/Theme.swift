//
//  Theme.swift
//  OpenCode
//
//  Design tokens and brand colors for a modern, premium look.
//

import SwiftUI

// MARK: - Brand Colors

enum AppTheme {

    // MARK: Primary Palette

    /// Primary brand color — a rich indigo-blue
    static let primary = Color(hue: 0.63, saturation: 0.72, brightness: 0.92)
    /// Lighter variant for backgrounds / highlights
    static let primaryLight = Color(hue: 0.63, saturation: 0.30, brightness: 0.96)
    /// Darker variant for pressed states
    static let primaryDark = Color(hue: 0.63, saturation: 0.80, brightness: 0.72)

    // MARK: Accent / Secondary

    /// A warm accent for secondary elements
    static let accent = Color(hue: 0.78, saturation: 0.55, brightness: 0.88) // soft purple
    /// Success / green
    static let success = Color(hue: 0.38, saturation: 0.65, brightness: 0.78)
    /// Warning / orange
    static let warning = Color(hue: 0.08, saturation: 0.75, brightness: 0.95)
    /// Error / red
    static let danger = Color(hue: 0.0, saturation: 0.65, brightness: 0.90)

    // MARK: Gradients

    /// User message bubble background — a calm, muted tone
    static let userBubble = Color(hue: 0.58, saturation: 0.12, brightness: 0.30) // dark slate
    static let userBubbleLight = Color(hue: 0.58, saturation: 0.08, brightness: 0.92) // light mode subtle

    /// Gradient for the send button
    static let sendButtonGradient = LinearGradient(
        colors: [primary, Color(hue: 0.70, saturation: 0.65, brightness: 0.90)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: Surface Colors (adaptive light/dark)

    /// Assistant bubble background
    static let assistantBubble = Color(.systemGray6)
    /// Card background (tool/patch cards)
    static let cardSurface = Color(.systemGray6)
    /// Input bar background
    static let inputBackground = Color(.systemGray6)
    /// Page background
    static let pageBackground = Color(.systemBackground)

    // MARK: Typography

    /// Primary body text for chat
    static let bodyFont: Font = .body
    /// Smaller metadata text
    static let captionFont: Font = .caption
    /// Monospaced for code/tool output
    static let monoFont: Font = .system(.caption2, design: .monospaced)

    // MARK: Corner Radii

    static let bubbleRadius: CGFloat = 20
    static let cardRadius: CGFloat = 14
    static let inputRadius: CGFloat = 22
    static let buttonRadius: CGFloat = 22

    // MARK: Shadows

    static let cardShadow: Color = .black.opacity(0.06)
    static let cardShadowRadius: CGFloat = 6
    static let cardShadowY: CGFloat = 2

    // MARK: Spacing

    static let bubbleHPadding: CGFloat = 14
    static let bubbleVPadding: CGFloat = 10
    static let messageFontSize: CGFloat = 15.5
}

// MARK: - Reusable View Modifiers

extension View {
    /// Apply card-like styling: rounded corners, subtle shadow, background.
    func cardStyle(
        background: Color = AppTheme.cardSurface,
        radius: CGFloat = AppTheme.cardRadius
    ) -> some View {
        self
            .padding(12)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: AppTheme.cardShadow, radius: AppTheme.cardShadowRadius, y: AppTheme.cardShadowY)
    }

    /// Floating toolbar background
    func floatingToolbar() -> some View {
        self
            .background(.ultraThinMaterial)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color(.separator).opacity(0.3)).frame(height: 0.5)
            }
    }
}
