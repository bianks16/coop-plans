//
//  MyLayoutView.swift
//  Coopplans
//
//  02 · My Layout (🔥) — enter your actual coop sizes and check them against
//  the norm. Live red/amber/green compliance.
//

import SwiftUI

struct MyLayoutView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showSaved = false

    private var req: CoopRequirements { store.requirements }
    private var sys: UnitSystem { store.unitSystem }
    private var rows: [ComplianceRow] {
        ComplianceEngine.evaluate(req: req, layout: store.layout, system: sys)
    }
    private var overall: ComplianceStatus { ComplianceEngine.overall(rows) }

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "My Layout",
                          subtitle: "Your sizes vs the norm",
                          systemIcon: "ruler.fill")

            // Live schematic of the actual layout
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Your plan").font(AppFont.semibody(14)).foregroundColor(AppColor.textSecondary)
                    Spacer()
                    StatusBadge(status: overall)
                }
                CoopSchematicView(layout: store.layout, requirements: req, system: sys)
                    .frame(height: 240)
            }
            .blueprintCard()

            // Dimension inputs
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Coop box", systemIcon: "cube.fill")
                MeasureField(title: "Width", metricValue: $store.layout.coopWidth, kind: .length, system: sys, icon: "arrow.left.and.right")
                MeasureField(title: "Length", metricValue: $store.layout.coopLength, kind: .length, system: sys, icon: "arrow.up.and.down")
                MeasureField(title: "Height", metricValue: $store.layout.coopHeight, kind: .length, system: sys, icon: "arrow.up.to.line")
                HStack {
                    Text("Floor area").font(AppFont.body(14)).foregroundColor(AppColor.textSecondary)
                    Spacer()
                    Text(Units.area(store.layout.coopArea, system: sys))
                        .font(AppFont.mono(15)).foregroundColor(AppColor.primary)
                }
                .padding(.top, 2)
            }
            .blueprintCard()

            if req.housing == .coopAndRun {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Run", systemIcon: "leaf.fill")
                    MeasureField(title: "Run width", metricValue: $store.layout.runWidth, kind: .length, system: sys, icon: "arrow.left.and.right")
                    MeasureField(title: "Run length", metricValue: $store.layout.runLength, kind: .length, system: sys, icon: "arrow.up.and.down")
                }
                .blueprintCard()
            }

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Fittings", systemIcon: "wrench.and.screwdriver.fill")
                if req.roostLength > 0 {
                    MeasureField(title: "Roost length", metricValue: $store.layout.roostLength, kind: .smallLength, system: sys, icon: "rectangle.split.3x1.fill")
                }
                if req.nestBoxCount > 0 {
                    CountField(title: "Nest boxes", value: $store.layout.nestBoxes, range: 0...100, icon: "square.grid.3x1.below.line.grid.1x2")
                }
                MeasureField(title: "Vent opening", metricValue: $store.layout.ventArea, kind: .area, system: sys, icon: "square.grid.3x3.fill")
                CountField(title: "Feeders", value: $store.layout.feeders, range: 0...50, icon: "fork.knife")
                CountField(title: "Waterers", value: $store.layout.waterers, range: 0...50, icon: "drop.fill")
                if req.housing != .coopOnly {
                    MeasureField(title: "Fence height", metricValue: $store.layout.fenceHeight, kind: .smallLength, system: sys, icon: "arrow.up.to.line")
                }
            }
            .blueprintCard()

            // Compliance results
            SectionHeader(title: "Check vs norm",
                          subtitle: overall.label,
                          systemIcon: overall.icon)
            ForEach(rows) { row in
                ComplianceRowView(row: row)
            }

            HStack(spacing: 10) {
                ChipButton(title: "Reset to norm", icon: "wand.and.stars", kind: .ghost) { resetToNorm() }
                ChipButton(title: "Save plan", icon: "tray.and.arrow.down.fill", kind: .primary) { save() }
            }
            .frame(maxWidth: .infinity)

            DisclaimerBanner()
        }
        .navigationTitle("My Layout")
        .navigationBarTitleDisplayMode(.inline)
        .toast(isShown: $showSaved, text: "Layout saved")
    }

    /// Snap the layout up to exactly meet the computed requirements.
    private func resetToNorm() {
        Haptics.success()
        var l = store.layout
        // Make coop a sensible rectangle matching required area (keep aspect ~0.8).
        let area = req.coopArea
        let w = (area / 1.25).squareRoot()
        l.coopWidth = max(0.5, (w * 100).rounded() / 100)
        l.coopLength = max(0.5, (area / l.coopWidth * 100).rounded() / 100)
        if req.runArea > 0 {
            let rw = (req.runArea / 1.3).squareRoot()
            l.runWidth = (rw * 100).rounded() / 100
            l.runLength = (req.runArea / max(rw, 0.1) * 100).rounded() / 100
        }
        l.roostLength = req.roostLength
        l.nestBoxes = req.nestBoxCount
        l.ventArea = (req.ventArea * 100).rounded() / 100
        l.feeders = req.feederCount
        l.waterers = req.watererCount
        l.fenceHeight = req.fenceHeight
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { store.layout = l }
    }

    private func save() {
        store.saveProject(name: store.defaultProjectName())
        store.addHistory(.built, title: "Layout checked", summary: overall.label)
        withAnimation { showSaved = true }
    }
}
