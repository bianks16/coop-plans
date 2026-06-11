//
//  AppColors.swift
//  Coopplans
//
//  Blueprint colour system. Colours are defined as dynamic UIColors so they
//  adapt automatically between the light "white-on-blue" blueprint and a deep
//  navy dark variant without per-view colorScheme checks.
//

import SwiftUI
import UIKit

private extension UIColor {
    /// Build a dynamic colour from two hex strings (light, dark).
    static func dynamic(light: String, dark: String) -> UIColor {
        UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        }
    }

    convenience init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        var rgb: UInt64 = 0
        Scanner(string: s).scanHexInt64(&rgb)
        let r, g, b, a: Double
        if s.count == 8 {
            r = Double((rgb & 0xFF000000) >> 24) / 255
            g = Double((rgb & 0x00FF0000) >> 16) / 255
            b = Double((rgb & 0x0000FF00) >> 8) / 255
            a = Double(rgb & 0x000000FF) / 255
        } else {
            r = Double((rgb & 0xFF0000) >> 16) / 255
            g = Double((rgb & 0x00FF00) >> 8) / 255
            b = Double(rgb & 0x0000FF) / 255
            a = 1
        }
        self.init(red: r, green: g, blue: b, alpha: a)
    }
}

/// Central palette. Use `AppColor.xxx` everywhere instead of literal colours.
enum AppColor {
    // Surfaces
    static let bg       = Color(UIColor.dynamic(light: "#EEF4FB", dark: "#0A1730"))
    static let depth    = Color(UIColor.dynamic(light: "#DCE8F5", dark: "#0E2142"))
    static let card     = Color(UIColor.dynamic(light: "#FFFFFF", dark: "#122A4F"))
    static let cardHover = Color(UIColor.dynamic(light: "#F1F6FC", dark: "#16335E"))
    static let border   = Color(UIColor.dynamic(light: "#C9DBEF", dark: "#244A80"))

    // Primary blueprint blue
    static let primary  = Color(UIColor.dynamic(light: "#2563EB", dark: "#3B82F6"))
    static let primaryActive = Color(UIColor.dynamic(light: "#1D4ED8", dark: "#2563EB"))
    static let highlight = Color(UIColor.dynamic(light: "#60A5FA", dark: "#7DA8FF"))

    // Second accent — dimension lines
    static let accent   = Color(UIColor.dynamic(light: "#0EA5E9", dark: "#38BDF8"))
    static let accentHi = Color(UIColor.dynamic(light: "#7DD3FC", dark: "#A5E2FF"))

    // Status
    static let success  = Color(UIColor.dynamic(light: "#22C55E", dark: "#34D77A"))
    static let warn     = Color(UIColor.dynamic(light: "#F59E0B", dark: "#FBB23E"))
    static let danger   = Color(UIColor.dynamic(light: "#EF4444", dark: "#F66A6A"))

    // Text
    static let textPrimary   = Color(UIColor.dynamic(light: "#14315C", dark: "#E7EEFB"))
    static let textSecondary = Color(UIColor.dynamic(light: "#3F5A82", dark: "#A8C1E6"))
    static let textMuted     = Color(UIColor.dynamic(light: "#8AA0BE", dark: "#6E87AE"))

    // On-primary text
    static let onPrimary = Color.white
    static let onSecondary = Color(UIColor.dynamic(light: "#15315C", dark: "#E7EEFB"))
    static let secondaryFill = Color(UIColor.dynamic(light: "#DCE8F5", dark: "#16335E"))

    // Blueprint line / grid colour (the schematic lines)
    static let blueprintLine = Color(UIColor.dynamic(light: "#2563EB", dark: "#7DA8FF"))
    static let gridLine = Color(UIColor.dynamic(light: "#2563EB", dark: "#5B8CD6")).opacity(0.10)
    static let glow = Color(UIColor.dynamic(light: "#2563EB", dark: "#3B82F6")).opacity(0.18)
    static let shadow = Color(UIColor.dynamic(light: "#14315C", dark: "#000000")).opacity(0.10)

    static func status(_ s: ComplianceStatus) -> Color {
        switch s {
        case .meets:     return success
        case .calc:      return primary
        case .short:     return warn
        case .violation: return danger
        }
    }
}

// MARK: - Gradients

enum AppGradient {
    static var blueprint: LinearGradient {
        LinearGradient(
            colors: [AppColor.bg, AppColor.depth],
            startPoint: .top, endPoint: .bottom
        )
    }

    static var primary: LinearGradient {
        LinearGradient(
            colors: [AppColor.primary, AppColor.primaryActive],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    static var accent: LinearGradient {
        LinearGradient(
            colors: [AppColor.accent, AppColor.primary],
            startPoint: .leading, endPoint: .trailing
        )
    }
}
