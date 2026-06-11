//
//  LaunchView.swift
//  Coopplans
//
//  Thematic splash: blueprint lines draw a coop floor plan while a drafting
//  scan line sweeps across the grid, then the logo + title spring in. Staged
//  over ~2.6s with a designed scale-up exit. All looping animation is stopped
//  on disappear.
//

import SwiftUI

/// The coop plan that gets "drawn" by the trim animation.
private struct CoopBlueprintShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        // Coop box (top 55%)
        let coop = CGRect(x: w*0.18, y: h*0.10, width: w*0.64, height: h*0.42)
        p.addRect(coop)
        // Roof ridge (diagonal cross inside coop) — schematic gable
        p.move(to: CGPoint(x: coop.minX, y: coop.minY))
        p.addLine(to: CGPoint(x: coop.midX, y: coop.minY - h*0.05))
        p.addLine(to: CGPoint(x: coop.maxX, y: coop.minY))
        // Nest boxes (right wall, 3 squares)
        for i in 0..<3 {
            let by = coop.minY + 8 + CGFloat(i) * (coop.height - 16) / 3
            p.addRect(CGRect(x: coop.maxX - 14, y: by, width: 12, height: (coop.height - 16)/3 - 4))
        }
        // Roost bar
        p.move(to: CGPoint(x: coop.minX + 10, y: coop.maxY - 12))
        p.addLine(to: CGPoint(x: coop.maxX - 22, y: coop.maxY - 12))
        // Run box (bottom, dashed look but same path)
        let run = CGRect(x: w*0.10, y: coop.maxY + h*0.06, width: w*0.80, height: h*0.30)
        p.addRect(run)
        return p
    }
}

struct LaunchView: View {
    var onFinished: () -> Void

    // Animation state flags
    @State private var isVisible = true
    @State private var gridReveal: CGFloat = 0
    @State private var drawProgress: CGFloat = 0
    @State private var animateScan = false
    @State private var logoShown = false
    @State private var exitScale: CGFloat = 1
    @State private var exitOpacity: Double = 1
    @State private var pulse = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Layer 1 — background gradient + grid reveal
                AppGradient.blueprint.ignoresSafeArea()
                GridShape(spacing: 26)
                    .stroke(AppColor.gridLine, lineWidth: 0.6)
                    .opacity(Double(gridReveal))
                    .ignoresSafeArea()
                MajorGridShape(spacing: 104)
                    .stroke(AppColor.blueprintLine.opacity(0.10), lineWidth: 1)
                    .opacity(Double(gridReveal))
                    .ignoresSafeArea()

                // Layer 2 — coop plan being drawn + drafting scan line
                ZStack {
                    CoopBlueprintShape()
                        .trim(from: 0, to: drawProgress)
                        .stroke(AppColor.blueprintLine,
                                style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                        .shadow(color: AppColor.glow, radius: pulse ? 14 : 6)
                    // scan line
                    Rectangle()
                        .fill(LinearGradient(colors: [AppColor.accent.opacity(0), AppColor.accent, AppColor.accent.opacity(0)],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(height: 2)
                        .frame(width: geo.size.width * 0.5)
                        .opacity(drawProgress > 0.2 ? 0.9 : 0)
                        .offset(y: animateScan ? geo.size.height * 0.18 : -geo.size.height * 0.18)
                }
                .frame(width: min(geo.size.width * 0.7, 300), height: min(geo.size.width * 0.7, 300))
                .position(x: geo.size.width/2, y: geo.size.height * 0.40)

                // Layer 3 — logo + title
                VStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(AppColor.primary, lineWidth: 2)
                            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(AppColor.card))
                            .frame(width: 84, height: 84)
                            .shadow(color: AppColor.glow, radius: 16)
                        Image(systemName: "house.fill")
                            .font(.system(size: 38, weight: .semibold))
                            .foregroundColor(AppColor.primary)
                    }
                    .scaleEffect(logoShown ? 1 : 0.5)
                    .opacity(logoShown ? 1 : 0)

                    VStack(spacing: 6) {
                        Text("Coop Plans")
                            .font(.system(size: 30, weight: .heavy, design: .rounded))
                            .foregroundColor(AppColor.textPrimary)
                        Text("Plan the coop, fit the flock.")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(AppColor.textSecondary)
                    }
                    .opacity(logoShown ? 1 : 0)
                    .offset(y: logoShown ? 0 : 14)
                }
                .position(x: geo.size.width/2, y: geo.size.height * 0.78)
            }
            .scaleEffect(exitScale)
            .opacity(exitOpacity)
        }
        .onAppear(perform: startSequence)
        .onDisappear(perform: stopAnimations)
    }

    private func startSequence() {
        isVisible = true
        // Phase 1: grid builds in (0–0.6s)
        withAnimation(.easeOut(duration: 0.6)) { gridReveal = 1 }
        // Phase 2: plan draws itself (0.4–1.5s)
        withAnimation(.easeInOut(duration: 1.1).delay(0.4)) { drawProgress = 1 }
        // Infinite scan + glow pulse
        withAnimation(.linear(duration: 1.6).repeatForever(autoreverses: true)) { animateScan = true }
        withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) { pulse = true }
        // Phase 3: logo + title spring in (1.4s)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(1.4)) { logoShown = true }

        // Phase 4: designed exit at 2.55s, then hand off (single coordinator, ≤2 levels)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.55) {
            guard isVisible else { return }
            withAnimation(.easeIn(duration: 0.42)) {
                exitScale = 1.35
                exitOpacity = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                onFinished()
            }
        }
    }

    private func stopAnimations() {
        // Stop infinite loops cleanly to prevent background animation leaks.
        isVisible = false
        animateScan = false
        pulse = false
    }
}
