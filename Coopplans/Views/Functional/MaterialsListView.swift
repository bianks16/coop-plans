//
//  MaterialsListView.swift
//  Coopplans
//
//  09 · Materials List — build spec generated from your layout dimensions.
//

import SwiftUI

struct MaterialsListView: View {
    @EnvironmentObject private var store: AppStore
    private var req: CoopRequirements { store.requirements }
    private var sys: UnitSystem { store.unitSystem }
    private var items: [MaterialItem] {
        MaterialsEstimator.makeList(layout: store.layout, req: req, prices: store.prices)
    }
    private var categories: [String] {
        var seen: [String] = []
        for i in items where !seen.contains(i.category) { seen.append(i.category) }
        return seen
    }

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "Materials List",
                          subtitle: "Spec from your sizes",
                          systemIcon: "doc.plaintext.fill")

            HStack(spacing: 10) {
                StatTile(icon: "cube.fill", label: "Coop footprint",
                         value: Units.area(store.layout.coopArea, system: sys),
                         caption: "\(Units.length(store.layout.coopWidth, system: sys)) × \(Units.length(store.layout.coopLength, system: sys))")
                StatTile(icon: "number", label: "Line items", accent: AppColor.accent,
                         value: "\(items.count)", caption: "in your build spec")
            }

            ForEach(categories, id: \.self) { cat in
                VStack(alignment: .leading, spacing: 10) {
                    Text(cat.uppercased())
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundColor(AppColor.accent)
                    ForEach(items.filter { $0.category == cat }) { item in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.name).font(AppFont.semibody(14)).foregroundColor(AppColor.textPrimary)
                                Text(qtyText(item)).font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
                            }
                            Spacer()
                            Text("\(store.currencySymbol)\(money(item.lineTotal))")
                                .font(AppFont.mono(14)).foregroundColor(AppColor.primary)
                        }
                        .padding(.vertical, 6)
                        if item.id != items.filter({ $0.category == cat }).last?.id {
                            Divider().background(AppColor.border)
                        }
                    }
                }
                .blueprintCard()
            }

            HStack {
                Text("Estimated total").font(AppFont.heading()).foregroundColor(AppColor.textPrimary)
                Spacer()
                Text("\(store.currencySymbol)\(money(MaterialsEstimator.total(items)))")
                    .font(AppFont.mono(20, weight: .bold)).foregroundColor(AppColor.primary)
            }
            .padding(.vertical, 4)

            NavigationLink(destination: CostEstimateView()) {
                HStack {
                    Image(systemName: "dollarsign.circle.fill")
                    Text("Adjust prices in Cost Estimate").font(AppFont.semibody(14))
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold))
                }
                .foregroundColor(AppColor.onSecondary)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: Space.radiusSm).fill(AppColor.secondaryFill))
            }
            .buttonStyle(PressableStyle())

            DisclaimerBanner()
        }
        .navigationTitle("Materials")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func qtyText(_ item: MaterialItem) -> String {
        // Convert metric quantities to display units where the unit is m/m².
        switch item.unit {
        case "m":  return "\(Units.number(Units.metresToDisplay(item.quantity, sys), 1)) \(Units.lengthUnit(sys)) × \(store.currencySymbol)\(money(item.unitPrice))"
        case "m²": return "\(Units.number(Units.m2ToDisplay(item.quantity, sys), 1)) \(Units.areaUnit(sys)) × \(store.currencySymbol)\(money(item.unitPrice))"
        case "m³": return "\(Units.number(item.quantity, 2)) \(Units.volumeUnit(sys)) × \(store.currencySymbol)\(money(item.unitPrice))"
        default:   return "\(Units.number(item.quantity, 0)) \(item.unit) × \(store.currencySymbol)\(money(item.unitPrice))"
        }
    }
    private func money(_ v: Double) -> String {
        v == v.rounded() ? String(format: "%.0f", v) : String(format: "%.2f", v)
    }
}
