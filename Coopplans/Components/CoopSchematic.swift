//
//  CoopSchematic.swift
//  Coopplans
//
//  A scaled top-down blueprint of the coop (+ run) with dimension lines and
//  fittings. Pure SwiftUI Shapes — iOS 14 safe.
//

import SwiftUI

struct CoopSchematicView: View {
    var layout: LayoutInput
    var requirements: CoopRequirements
    var system: UnitSystem
    var showFittings: Bool = true

    var body: some View {
        GeometryReader { geo in
            schematic(in: geo.size)
        }
    }

    private func schematic(in size: CGSize) -> some View {
        let pad: CGFloat = 34   // room for dimension labels
        let hasRun = requirements.housing == .coopAndRun
        let coopW = max(layout.coopWidth, 0.5)
        let coopL = max(layout.coopLength, 0.5)
        let runW = hasRun ? max(layout.runWidth, 0.5) : 0
        let runL = hasRun ? max(layout.runLength, 0.5) : 0

        // World extents (metres). Coop drawn at top, run below it.
        let worldW = max(coopW, runW)
        let worldH = coopL + (hasRun ? runL : 0)

        let availW = size.width - pad * 2
        let availH = size.height - pad * 2
        let scale = min(availW / CGFloat(worldW), availH / CGFloat(worldH))

        let originX = (size.width - CGFloat(worldW) * scale) / 2
        let originY = pad

        // Coop rect
        let coopRect = CGRect(
            x: originX + (CGFloat(worldW - coopW) / 2) * scale,
            y: originY,
            width: CGFloat(coopW) * scale,
            height: CGFloat(coopL) * scale)

        // Run rect (below)
        let runRect = CGRect(
            x: originX + (CGFloat(worldW - runW) / 2) * scale,
            y: coopRect.maxY,
            width: CGFloat(runW) * scale,
            height: CGFloat(runL) * scale)

        return ZStack(alignment: .topLeading) {
            // Run
            if hasRun {
                blueprintRect(runRect, dashed: true, fill: AppColor.accent.opacity(0.06))
                Text("RUN")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundColor(AppColor.accent)
                    .position(x: runRect.midX, y: runRect.midY)
            }

            // Coop
            blueprintRect(coopRect, dashed: false, fill: AppColor.primary.opacity(0.08))
            Text("COOP")
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .foregroundColor(AppColor.primary)
                .position(x: coopRect.midX, y: coopRect.minY + 12)

            if showFittings {
                fittings(coopRect: coopRect)
            }

            // Dimension lines
            DimensionLineH(rect: coopRect, label: Units.length(coopW, system: system))
                .position(x: coopRect.midX, y: coopRect.minY - 16)
            DimensionLineV(rect: coopRect, label: Units.length(coopL, system: system))
                .position(x: coopRect.minX - 16, y: coopRect.midY)

            if hasRun {
                DimensionLineV(rect: runRect, label: Units.length(runL, system: system))
                    .position(x: runRect.maxX + 16, y: runRect.midY)
            }
        }
    }

    private func blueprintRect(_ rect: CGRect, dashed: Bool, fill: Color) -> some View {
        Group {
            RoundedRectangle(cornerRadius: 4)
                .fill(fill)
                .frame(width: rect.width, height: rect.height)
                .position(x: rect.midX, y: rect.midY)
            RoundedRectangle(cornerRadius: 4)
                .stroke(dashed ? AppColor.accent : AppColor.primary,
                        style: StrokeStyle(lineWidth: 2, dash: dashed ? [5, 4] : []))
                .frame(width: rect.width, height: rect.height)
                .position(x: rect.midX, y: rect.midY)
        }
    }

    private func fittings(coopRect: CGRect) -> some View {
        ZStack(alignment: .topLeading) {
            // Roost bar (horizontal line near bottom of coop)
            if requirements.roostLength > 0 {
                Path { p in
                    let y = coopRect.maxY - 14
                    p.move(to: CGPoint(x: coopRect.minX + 8, y: y))
                    p.addLine(to: CGPoint(x: coopRect.maxX - 8, y: y))
                }
                .stroke(AppColor.textSecondary, style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }

            // Nest boxes (small squares along the right wall)
            if requirements.nestBoxCount > 0 {
                let n = min(requirements.nestBoxCount, 6)
                ForEach(0..<n, id: \.self) { i in
                    let boxH = min(14, (coopRect.height - 24) / CGFloat(max(n,1)))
                    let y = coopRect.minY + 20 + CGFloat(i) * (boxH + 3)
                    RoundedRectangle(cornerRadius: 2)
                        .stroke(AppColor.accent, lineWidth: 1.5)
                        .frame(width: 12, height: boxH)
                        .position(x: coopRect.maxX - 9, y: y + boxH/2)
                }
            }

            // Door gap (bottom center)
            Path { p in
                p.move(to: CGPoint(x: coopRect.midX - 12, y: coopRect.maxY))
                p.addLine(to: CGPoint(x: coopRect.midX + 12, y: coopRect.maxY))
            }
            .stroke(AppColor.bg, lineWidth: 3)
        }
    }
}

// MARK: - Dimension line helpers

struct DimensionLineH: View {
    var rect: CGRect
    var label: String
    var body: some View {
        ZStack {
            Path { p in
                let w = rect.width
                p.move(to: CGPoint(x: -w/2, y: 0)); p.addLine(to: CGPoint(x: w/2, y: 0))
                // ticks
                p.move(to: CGPoint(x: -w/2, y: -4)); p.addLine(to: CGPoint(x: -w/2, y: 4))
                p.move(to: CGPoint(x: w/2, y: -4)); p.addLine(to: CGPoint(x: w/2, y: 4))
            }
            .stroke(AppColor.accent, lineWidth: 1)
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(AppColor.accent)
                .padding(.horizontal, 4)
                .background(AppColor.bg)
        }
        .frame(width: rect.width, height: 16)
    }
}

struct DimensionLineV: View {
    var rect: CGRect
    var label: String
    var body: some View {
        ZStack {
            Path { p in
                let h = rect.height
                p.move(to: CGPoint(x: 0, y: -h/2)); p.addLine(to: CGPoint(x: 0, y: h/2))
                p.move(to: CGPoint(x: -4, y: -h/2)); p.addLine(to: CGPoint(x: 4, y: -h/2))
                p.move(to: CGPoint(x: -4, y: h/2)); p.addLine(to: CGPoint(x: 4, y: h/2))
            }
            .stroke(AppColor.accent, lineWidth: 1)
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(AppColor.accent)
                .padding(.horizontal, 4)
                .background(AppColor.bg)
                .rotationEffect(.degrees(-90))
        }
        .frame(width: 16, height: rect.height)
    }
}
