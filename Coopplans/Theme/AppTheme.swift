//
//  AppTheme.swift
//  Coopplans
//
//  Typography, spacing tokens and shared view modifiers for the blueprint look.
//

import SwiftUI

enum AppFont {
    static func title(_ size: CGFloat = 26) -> Font { .system(size: size, weight: .heavy, design: .rounded) }
    static func heading(_ size: CGFloat = 19) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func body(_ size: CGFloat = 15) -> Font { .system(size: size, weight: .regular, design: .rounded) }
    static func semibody(_ size: CGFloat = 15) -> Font { .system(size: size, weight: .semibold, design: .rounded) }
    /// Monospaced "drafting" digits used for measurements.
    static func mono(_ size: CGFloat = 15, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
    static func caption(_ size: CGFloat = 12) -> Font { .system(size: size, weight: .semibold, design: .rounded) }
}

enum Space {
    static let xs: CGFloat = 6
    static let sm: CGFloat = 10
    static let md: CGFloat = 16
    static let lg: CGFloat = 22
    static let xl: CGFloat = 30
    static let radius: CGFloat = 18
    static let radiusSm: CGFloat = 12
}

// MARK: - Card styling

struct BlueprintCard: ViewModifier {
    var padding: CGFloat = Space.md
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: Space.radius, style: .continuous)
                    .fill(AppColor.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Space.radius, style: .continuous)
                    .stroke(AppColor.border, lineWidth: 1)
            )
            .shadow(color: AppColor.shadow, radius: 10, x: 0, y: 6)
    }
}

extension View {
    func blueprintCard(padding: CGFloat = Space.md) -> some View {
        modifier(BlueprintCard(padding: padding))
    }

    /// Convenience to read the rounded heading style.
    func sectionTitleStyle() -> some View {
        font(AppFont.heading()).foregroundColor(AppColor.textPrimary)
    }
}

// MARK: - Press animation

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
