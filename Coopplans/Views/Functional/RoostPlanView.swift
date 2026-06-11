//
//  RoostPlanView.swift
//  Coopplans
//
//  04 · Roost Plan — length, height and spacing between perches.
//

import SwiftUI

struct RoostPlanView: View {
    @EnvironmentObject private var store: AppStore
    private var req: CoopRequirements { store.requirements }
    private var sys: UnitSystem { store.unitSystem }
    private var norms: BirdNorms { BirdNorms.forType(req.birdType) }

    // Number of parallel perch bars given the coop width as usable bar length.
    private var usableBar: Double { max(0.4, store.layout.coopWidth - 0.2) } // metres
    private var barsNeeded: Int {
        guard req.roostLength > 0 else { return 0 }
        let totalM = req.roostLength / 100
        return max(1, Int(ceil(totalM / usableBar)))
    }

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "Roost Plan",
                          subtitle: "Length, height & spacing",
                          systemIcon: "rectangle.split.3x1.fill")

            if req.roostLength == 0 {
                noRoost
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    StatTile(icon: "rectangle.split.3x1.fill", label: "Total perch",
                             value: Units.smallLength(req.roostLength, system: sys, decimals: 0),
                             caption: "\(Units.smallLength(norms.roostLengthPerBird, system: sys, decimals: 0)) / bird")
                    StatTile(icon: "rectangle.grid.1x2.fill", label: "Perch bars", accent: AppColor.accent,
                             value: "\(barsNeeded)",
                             caption: "at \(Units.length(usableBar, system: sys)) each")
                    StatTile(icon: "arrow.up.and.down", label: "Height",
                             value: Units.smallLength(norms.roostHeight, system: sys, decimals: 0),
                             caption: "above the floor")
                    StatTile(icon: "arrow.left.and.right", label: "Bar spacing", accent: AppColor.accent,
                             value: Units.smallLength(norms.roostBarSpacing, system: sys, decimals: 0),
                             caption: "between parallel bars")
                }

                // Roost section diagram
                VStack(alignment: .leading, spacing: 8) {
                    Text("Side view").font(AppFont.semibody(14)).foregroundColor(AppColor.textSecondary)
                    RoostDiagram(bars: barsNeeded)
                        .frame(height: 130)
                }
                .blueprintCard()

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Your roost", systemIcon: "checkmark.circle.fill")
                    MeasureField(title: "Installed perch length", metricValue: $store.layout.roostLength,
                                 kind: .smallLength, system: sys, icon: "rectangle.split.3x1.fill")
                    let status = roostStatus
                    HStack {
                        Text(status == .meets ? "Every bird has room to perch" :
                                "Add \(Units.smallLength(max(0, req.roostLength - store.layout.roostLength), system: sys, decimals: 0)) more")
                            .font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
                        Spacer()
                        StatusBadge(status: status, compact: true)
                    }
                }
                .blueprintCard()

                tips
            }

            DisclaimerBanner()
        }
        .navigationTitle("Roost Plan")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var roostStatus: ComplianceStatus {
        let a = store.layout.roostLength, r = req.roostLength
        if a <= 0 { return .violation }
        if a >= r { return .meets }
        if a >= r * 0.8 { return .short }
        return .violation
    }

    private var noRoost: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "moon.zzz.fill").font(.system(size: 30)).foregroundColor(AppColor.accent)
            Text("No perches needed").font(AppFont.heading()).foregroundColor(AppColor.textPrimary)
            Text("\(req.birdType.title) rest on the floor rather than on raised perches. Give them a clean, dry, draft-free bedded area to settle on at night instead of roosting bars.")
                .font(AppFont.body(14)).foregroundColor(AppColor.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .blueprintCard()
    }

    private var tips: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Tips", systemIcon: "lightbulb.fill")
            tip("Use rounded 5×5 cm bars (≈2 in) so birds can grip and cover their feet in cold.")
            tip("Higher than the nest boxes — birds always seek the highest perch to sleep.")
            tip("Add a droppings board under the roost to keep bedding cleaner.")
        }
        .blueprintCard()
    }

    private func tip(_ s: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill").foregroundColor(AppColor.success).font(.system(size: 13))
            Text(s).font(AppFont.body(13)).foregroundColor(AppColor.textSecondary).fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct RoostDiagram: View {
    var bars: Int
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // floor
                Path { p in p.move(to: CGPoint(x: 10, y: h-12)); p.addLine(to: CGPoint(x: w-10, y: h-12)) }
                    .stroke(AppColor.textSecondary, lineWidth: 2)
                // perch posts + bars at stepped heights
                let n = max(1, min(bars, 4))
                ForEach(0..<n, id: \.self) { i in
                    let x = 30 + CGFloat(i) * (w - 70) / CGFloat(max(n,1))
                    let barY = h - 12 - 30 - CGFloat(i) * 18
                    Circle().fill(AppColor.primary).frame(width: 12, height: 12)
                        .position(x: x, y: barY)
                    Path { p in p.move(to: CGPoint(x: x, y: barY)); p.addLine(to: CGPoint(x: x, y: h-12)) }
                        .stroke(AppColor.primary.opacity(0.5), style: StrokeStyle(lineWidth: 2, dash: [3,3]))
                    Path { p in p.move(to: CGPoint(x: x-16, y: barY)); p.addLine(to: CGPoint(x: x+16, y: barY)) }
                        .stroke(AppColor.accent, lineWidth: 4)
                }
            }
        }
    }
}
