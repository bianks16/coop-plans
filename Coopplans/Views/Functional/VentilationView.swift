//
//  VentilationView.swift
//  Coopplans
//
//  05 · Ventilation — opening area & airflow tuned to climate, intake/exhaust,
//  no drafts.
//

import SwiftUI

struct VentilationView: View {
    @EnvironmentObject private var store: AppStore
    private var req: CoopRequirements { store.requirements }
    private var sys: UnitSystem { store.unitSystem }

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "Ventilation",
                          subtitle: "Air without a draft",
                          systemIcon: "wind")

            VStack(alignment: .leading, spacing: 10) {
                Text("Climate").font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
                SegmentPicker(options: Climate.allCases, selection: $store.flock.climate,
                              title: { $0.title }, icon: { $0.icon })
                Text(req.climate.blurb).font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .blueprintCard()

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                StatTile(icon: "square.grid.3x3.fill", label: "Vent opening",
                         value: Units.area(req.ventArea, system: sys),
                         caption: "total open area")
                StatTile(icon: "wind", label: "Airflow", accent: AppColor.accent,
                         value: "\(Int(req.ventCFM)) CFM",
                         caption: "continuous")
                StatTile(icon: "arrow.down.to.line", label: "Intake (low)",
                         value: Units.area(req.ventArea * 0.45, system: sys),
                         caption: "cool air in, near floor")
                StatTile(icon: "arrow.up.to.line", label: "Exhaust (high)", accent: AppColor.accent,
                         value: Units.area(req.ventArea * 0.55, system: sys),
                         caption: "warm/moist air out, at ridge")
            }

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Your vents", systemIcon: "checkmark.circle.fill")
                MeasureField(title: "Installed vent opening", metricValue: $store.layout.ventArea,
                             kind: .area, system: sys, icon: "square.grid.3x3.fill")
                let status = ventStatus
                HStack {
                    Text(status == .meets ? "Ventilation meets the climate norm" :
                            "Add \(Units.area(max(0, req.ventArea - store.layout.ventArea), system: sys)) of opening")
                        .font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
                    Spacer()
                    StatusBadge(status: status, compact: true)
                }
            }
            .blueprintCard()

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Insulation & drafts", systemIcon: "thermometer.medium")
                Text(req.climate.insulationNote)
                    .font(AppFont.body(13)).foregroundColor(AppColor.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Divider().background(AppColor.border)
                tip("Place vents high and on opposite walls so air crosses above the birds, not on them.")
                tip("Cover every opening with predator-proof hardware cloth, not chicken wire.")
                tip("Keep at least one vent open year-round — moisture causes more harm than cold.")
            }
            .blueprintCard()

            DisclaimerBanner()
        }
        .navigationTitle("Ventilation")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var ventStatus: ComplianceStatus {
        let a = store.layout.ventArea, r = req.ventArea
        if a <= 0 { return .violation }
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
