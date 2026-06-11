//
//  RequirementsView.swift
//  Coopplans
//
//  01 · Requirements (🔥) — turns the flock into concrete metric requirements.
//

import SwiftUI

struct RequirementsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showSaved = false
    @State private var recalcPulse = false

    private var req: CoopRequirements { store.requirements }
    private var sys: UnitSystem { store.unitSystem }

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "Requirements",
                          subtitle: "What your flock needs",
                          systemIcon: "flame.fill")

            FlockEditorCard()

            // Schematic preview
            VStack(alignment: .leading, spacing: 10) {
                Text("Suggested plan").font(AppFont.semibody(14)).foregroundColor(AppColor.textSecondary)
                CoopSchematicView(layout: store.layout, requirements: req, system: sys)
                    .frame(height: 230)
                    .scaleEffect(recalcPulse ? 1.02 : 1)
            }
            .blueprintCard()

            // Requirement tiles
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                StatTile(icon: "house.fill", label: "Coop floor area",
                         value: Units.area(req.coopArea, system: sys),
                         caption: "\(Units.area(BirdNorms.forType(req.birdType).coopAreaPerBird, system: sys)) / bird")

                if req.runArea > 0 {
                    StatTile(icon: "leaf.fill", label: "Run area", accent: AppColor.accent,
                             value: Units.area(req.runArea, system: sys),
                             caption: "fenced outdoor space")
                } else if req.foragingArea > 0 {
                    StatTile(icon: "leaf.arrow.triangle.circlepath", label: "Foraging area", accent: AppColor.accent,
                             value: Units.area(req.foragingArea, system: sys),
                             caption: "free-range recommendation")
                } else {
                    StatTile(icon: "leaf.fill", label: "Run area", accent: AppColor.accent,
                             value: "—", caption: "coop-only setup")
                }

                if req.roostLength > 0 {
                    StatTile(icon: "rectangle.split.3x1.fill", label: "Roost length",
                             value: Units.smallLength(req.roostLength, system: sys, decimals: 0),
                             caption: "perch for all birds")
                } else {
                    StatTile(icon: "rectangle.split.3x1.fill", label: "Roost",
                             value: "n/a", caption: "this species doesn't roost")
                }

                if req.nestBoxCount > 0 {
                    StatTile(icon: "square.grid.3x1.below.line.grid.1x2", label: "Nest boxes",
                             value: "\(req.nestBoxCount)",
                             caption: "1 per \(BirdNorms.forType(req.birdType).birdsPerNestBox) birds")
                } else {
                    StatTile(icon: "square.grid.3x1.below.line.grid.1x2", label: "Nesting",
                             value: "ground", caption: "no boxes required")
                }

                StatTile(icon: "square.grid.3x3.fill", label: "Vent opening", accent: AppColor.accent,
                         value: Units.area(req.ventArea, system: sys),
                         caption: "\(req.climate.title) climate")
                StatTile(icon: "wind", label: "Airflow", accent: AppColor.accent,
                         value: "\(Int(req.ventCFM)) CFM",
                         caption: "continuous ventilation")
                StatTile(icon: "fork.knife", label: "Feeders",
                         value: "\(req.feederCount)",
                         caption: Units.smallLength(req.feederLength, system: sys, decimals: 0) + " total")
                StatTile(icon: "drop.fill", label: "Waterers", accent: AppColor.accent,
                         value: "\(req.watererCount)",
                         caption: "drinking stations")
            }

            // Action buttons
            HStack(spacing: 10) {
                ChipButton(title: "Recalc", icon: "arrow.clockwise", kind: .ghost) { recalc() }
                NavigationLink(destination: MyLayoutView()) {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.left.arrow.right").font(.system(size: 12, weight: .bold))
                        Text("Compare").font(AppFont.caption(13))
                    }
                    .padding(.horizontal, 13).padding(.vertical, 9)
                    .foregroundColor(.white)
                    .background(Capsule().fill(AppColor.accent))
                }
                .buttonStyle(PressableStyle())
                ChipButton(title: "Save", icon: "tray.and.arrow.down.fill", kind: .primary) { save() }
            }
            .frame(maxWidth: .infinity)

            DisclaimerBanner()
        }
        .navigationTitle("Requirements")
        .navigationBarTitleDisplayMode(.inline)
        .toast(isShown: $showSaved, text: "Plan saved")
    }

    private func recalc() {
        Haptics.success()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) { recalcPulse = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { recalcPulse = false }
        }
        store.addHistory(.calculated, title: "Recalculated requirements",
                         summary: "\(req.birds) \(req.birdType.title.lowercased()) · coop \(Units.area(req.coopArea, system: sys))")
    }

    private func save() {
        store.saveProject(name: store.defaultProjectName())
        withAnimation { showSaved = true }
    }
}
