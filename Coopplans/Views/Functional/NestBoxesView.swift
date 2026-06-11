//
//  NestBoxesView.swift
//  Coopplans
//
//  03 · Nest Boxes — count (1 per N), size and placement.
//

import SwiftUI

struct NestBoxesView: View {
    @EnvironmentObject private var store: AppStore
    private var req: CoopRequirements { store.requirements }
    private var sys: UnitSystem { store.unitSystem }
    private var norms: BirdNorms { BirdNorms.forType(req.birdType) }

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "Nest Boxes",
                          subtitle: "Count, size & placement",
                          systemIcon: "square.grid.3x1.below.line.grid.1x2")

            if req.nestBoxCount == 0 {
                groundNesting
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        StatTile(icon: "square.grid.3x1.below.line.grid.1x2", label: "Boxes needed",
                                 value: "\(req.nestBoxCount)",
                                 caption: "1 per \(norms.birdsPerNestBox) birds")
                        StatTile(icon: "cube.fill", label: "Box size", accent: AppColor.accent,
                                 value: boxSizeText, caption: "W × D × H")
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Your boxes", systemIcon: "checkmark.circle.fill")
                    CountField(title: "Nest boxes installed", value: $store.layout.nestBoxes, range: 0...100,
                               icon: "square.grid.3x1.below.line.grid.1x2")
                    compareBadge(actual: store.layout.nestBoxes, required: req.nestBoxCount)
                }
                .blueprintCard()

                tips
            }

            DisclaimerBanner()
        }
        .navigationTitle("Nest Boxes")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var boxSizeText: String {
        let s = norms.nestBoxSize
        return "\(Units.smallLength(s.w, system: sys, decimals: 0).replacingOccurrences(of: " cm", with: "").replacingOccurrences(of: " in", with: ""))×\(Int(Units.cmToDisplay(s.d, sys)))×\(Int(Units.cmToDisplay(s.h, sys))) \(Units.smallUnit(sys))"
    }

    private var groundNesting: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "leaf.fill").font(.system(size: 30)).foregroundColor(AppColor.accent)
            Text("Ground nesters").font(AppFont.heading()).foregroundColor(AppColor.textPrimary)
            Text("\(req.birdType.title) don't use raised nest boxes. Provide a quiet, dim corner with deep, dry bedding where they can lay on the ground. Keep it away from the feeder and drinker.")
                .font(AppFont.body(14)).foregroundColor(AppColor.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .blueprintCard()
    }

    private var tips: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Placement", systemIcon: "lightbulb.fill")
            tip("Mount boxes lower than the roosts so birds don't sleep (and poop) in them.")
            tip("Keep boxes shaded and private — a low front lip keeps eggs and bedding in.")
            tip("Line each box with soft bedding and collect eggs daily to discourage brooding.")
        }
        .blueprintCard()
    }

    private func tip(_ s: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill").foregroundColor(AppColor.success).font(.system(size: 13))
            Text(s).font(AppFont.body(13)).foregroundColor(AppColor.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func compareBadge(actual: Int, required: Int) -> some View {
        let status: ComplianceStatus = actual <= 0 ? .violation : (actual >= required ? .meets : (Double(actual) >= Double(required)*0.8 ? .short : .violation))
        return HStack {
            Text(actual >= required ? "You have enough boxes" : "Add \(required - actual) more box(es)")
                .font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
            Spacer()
            StatusBadge(status: status, compact: true)
        }
    }
}
