//
//  BlueprintBackground.swift
//  Coopplans
//
//  The signature drafting background: a soft blueprint gradient with a fine
//  grid and a couple of glow accents. iOS 14 safe (Shape + Path, no Canvas).
//

import SwiftUI

/// Fine drafting grid drawn with Path.
struct GridShape: Shape {
    var spacing: CGFloat = 26
    func path(in rect: CGRect) -> Path {
        var p = Path()
        var x: CGFloat = 0
        while x <= rect.width {
            p.move(to: CGPoint(x: x, y: 0))
            p.addLine(to: CGPoint(x: x, y: rect.height))
            x += spacing
        }
        var y: CGFloat = 0
        while y <= rect.height {
            p.move(to: CGPoint(x: 0, y: y))
            p.addLine(to: CGPoint(x: rect.width, y: y))
            y += spacing
        }
        return p
    }
}

/// Heavier grid every N cells for a real blueprint feel.
struct MajorGridShape: Shape {
    var spacing: CGFloat = 104
    func path(in rect: CGRect) -> Path {
        var p = Path()
        var x: CGFloat = 0
        while x <= rect.width {
            p.move(to: CGPoint(x: x, y: 0)); p.addLine(to: CGPoint(x: x, y: rect.height)); x += spacing
        }
        var y: CGFloat = 0
        while y <= rect.height {
            p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: rect.width, y: y)); y += spacing
        }
        return p
    }
}

struct BlueprintBackground: View {
    var showGlow: Bool = true
    var body: some View {
        ZStack {
            AppGradient.blueprint.ignoresSafeArea()

            GridShape(spacing: 26)
                .stroke(AppColor.gridLine, lineWidth: 0.6)
                .ignoresSafeArea()

            MajorGridShape(spacing: 104)
                .stroke(AppColor.blueprintLine.opacity(0.10), lineWidth: 1)
                .ignoresSafeArea()

            if showGlow {
                Circle()
                    .fill(AppColor.glow)
                    .frame(width: 260, height: 260)
                    .blur(radius: 80)
                    .offset(x: -130, y: -250)
                Circle()
                    .fill(AppColor.accent.opacity(0.12))
                    .frame(width: 220, height: 220)
                    .blur(radius: 90)
                    .offset(x: 150, y: 320)
            }
        }
    }
}
