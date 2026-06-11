//
//  RunFencingView.swift
//  Coopplans
//
//  06 · Run & Fencing — outdoor area per bird, fence height & buried apron.
//

import SwiftUI

struct RunFencingView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showSaved = false
    private var req: CoopRequirements { store.requirements }
    private var sys: UnitSystem { store.unitSystem }
    private var norms: BirdNorms { BirdNorms.forType(req.birdType) }

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "Run & Fencing",
                          subtitle: "Outdoor space & predator-proofing",
                          systemIcon: "leaf.fill")

            VStack(alignment: .leading, spacing: 10) {
                Text("Housing").font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
                SegmentPicker(options: HousingType.allCases, selection: $store.flock.housing,
                              title: { $0.title }, icon: { $0.icon })
            }
            .blueprintCard()

            if req.housing == .coopOnly {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "house.fill").font(.system(size: 28)).foregroundColor(AppColor.primary)
                    Text("Coop-only setup").font(AppFont.heading()).foregroundColor(AppColor.textPrimary)
                    Text("You've chosen no outdoor run, so birds rely entirely on indoor space. Consider adding even a small covered run — switch Housing above to size it.")
                        .font(AppFont.body(14)).foregroundColor(AppColor.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .blueprintCard()
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    StatTile(icon: "leaf.fill", label: req.housing == .freeRange ? "Foraging area" : "Run area",
                             value: Units.area(req.housing == .freeRange ? req.foragingArea : req.runArea, system: sys),
                             caption: "\(Units.area(norms.runAreaPerBird, system: sys)) / bird")
                    StatTile(icon: "arrow.up.to.line", label: "Fence height", accent: AppColor.accent,
                             value: Units.smallLength(req.fenceHeight, system: sys, decimals: 0),
                             caption: "minimum recommended")
                    StatTile(icon: "arrow.down.to.line.compact", label: "Buried apron",
                             value: Units.smallLength(req.fenceBury, system: sys, decimals: 0),
                             caption: "against diggers")
                    StatTile(icon: "square.dashed", label: "Cover", accent: AppColor.accent,
                             value: req.birdType == .quail || req.birdType == .turkeys ? "Required" : "Advised",
                             caption: "netting / roof over run")
                }

                if req.housing == .coopAndRun {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Your run", systemIcon: "checkmark.circle.fill")
                        MeasureField(title: "Run width", metricValue: $store.layout.runWidth, kind: .length, system: sys, icon: "arrow.left.and.right")
                        MeasureField(title: "Run length", metricValue: $store.layout.runLength, kind: .length, system: sys, icon: "arrow.up.and.down")
                        MeasureField(title: "Fence height", metricValue: $store.layout.fenceHeight, kind: .smallLength, system: sys, icon: "arrow.up.to.line")
                        HStack {
                            Text("Run area: ").font(AppFont.body(14)).foregroundColor(AppColor.textSecondary)
                            + Text(Units.area(store.layout.runArea, system: sys)).font(AppFont.mono(14)).foregroundColor(AppColor.primary)
                            Spacer()
                            StatusBadge(status: runStatus, compact: true)
                        }
                    }
                    .blueprintCard()
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Predator-proofing", systemIcon: "shield.lefthalf.filled")
                tip("Bury the fence \(Units.smallLength(req.fenceBury, system: sys, decimals: 0)) or fold an outward apron to stop diggers.")
                tip("Use welded hardware cloth (not chicken wire) — raccoons tear through poultry netting.")
                tip("Cover the run against hawks and climbing predators; lock birds in the coop at dusk.")
            }
            .blueprintCard()

            ChipButton(title: "Save plan", icon: "tray.and.arrow.down.fill", kind: .primary) {
                store.saveProject(name: store.defaultProjectName()); withAnimation { showSaved = true }
            }
            .frame(maxWidth: .infinity)

            DisclaimerBanner()
        }
        .navigationTitle("Run & Fencing")
        .navigationBarTitleDisplayMode(.inline)
        .toast(isShown: $showSaved, text: "Plan saved")
    }

    private var runStatus: ComplianceStatus {
        let a = store.layout.runArea, r = req.runArea
        if r <= 0 { return .calc }
        if a >= r { return .meets }
        if a >= r * 0.8 { return .short }
        return .violation
    }

    private func tip(_ s: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill").foregroundColor(AppColor.success).font(.system(size: 13))
            Text(s).font(AppFont.body(13)).foregroundColor(AppColor.textSecondary).fixedSize(horizontal: false, vertical: true)
        }
    }
}
