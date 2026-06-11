//
//  FeederWaterView.swift
//  Coopplans
//
//  07 · Feeder & Water — feed and water points sized to the flock.
//

import SwiftUI

struct FeederWaterView: View {
    @EnvironmentObject private var store: AppStore
    private var req: CoopRequirements { store.requirements }
    private var sys: UnitSystem { store.unitSystem }
    private var norms: BirdNorms { BirdNorms.forType(req.birdType) }

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "Feeder & Water",
                          subtitle: "Points sized to your flock",
                          systemIcon: "fork.knife")

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                StatTile(icon: "fork.knife", label: "Feeder points",
                         value: "\(req.feederCount)",
                         caption: "1 per \(norms.birdsPerFeeder) birds")
                StatTile(icon: "drop.fill", label: "Water points", accent: AppColor.accent,
                         value: "\(req.watererCount)",
                         caption: "1 per \(norms.birdsPerWaterer) birds")
                StatTile(icon: "ruler.fill", label: "Feeder space",
                         value: Units.smallLength(req.feederLength, system: sys, decimals: 0),
                         caption: "total linear, all birds")
                StatTile(icon: "arrow.left.and.right", label: "Per bird", accent: AppColor.accent,
                         value: Units.smallLength(norms.feederLengthPerBird, system: sys, decimals: 1),
                         caption: "feeder width each")
            }

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Your setup", systemIcon: "checkmark.circle.fill")
                CountField(title: "Feeders installed", value: $store.layout.feeders, range: 0...50, icon: "fork.knife")
                badge("feeders", store.layout.feeders, req.feederCount)
                CountField(title: "Waterers installed", value: $store.layout.waterers, range: 0...50, icon: "drop.fill")
                badge("waterers", store.layout.waterers, req.watererCount)
            }
            .blueprintCard()

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Placement", systemIcon: "lightbulb.fill")
                tip("Raise feeders and drinkers to back height to cut spillage and keep feed clean.")
                tip("Split into multiple stations so dominant birds can't block access.")
                if req.birdType == .ducks {
                    tip("Ducks need water deep enough to submerge their bills — refresh it often.")
                } else {
                    tip("Keep water out of the coop where possible to reduce damp and ammonia.")
                }
            }
            .blueprintCard()

            DisclaimerBanner()
        }
        .navigationTitle("Feeder & Water")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func badge(_ unit: String, _ actual: Int, _ required: Int) -> some View {
        let status: ComplianceStatus = actual <= 0 ? .violation : (actual >= required ? .meets : (Double(actual) >= Double(required)*0.8 ? .short : .violation))
        return HStack {
            Text(actual >= required ? "Enough \(unit) for the flock" : "Add \(required - actual) more \(unit)")
                .font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
            Spacer()
            StatusBadge(status: status, compact: true)
        }
    }

    private func tip(_ s: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill").foregroundColor(AppColor.success).font(.system(size: 13))
            Text(s).font(AppFont.body(13)).foregroundColor(AppColor.textSecondary).fixedSize(horizontal: false, vertical: true)
        }
    }
}
