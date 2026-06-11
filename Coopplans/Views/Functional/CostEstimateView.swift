//
//  CostEstimateView.swift
//  Coopplans
//
//  10 · Cost Estimate — material cost with editable unit prices and currency.
//

import SwiftUI

struct CostEstimateView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showSaved = false

    private var req: CoopRequirements { store.requirements }
    private var items: [MaterialItem] {
        MaterialsEstimator.makeList(layout: store.layout, req: req, prices: store.prices)
    }
    private var total: Double { MaterialsEstimator.total(items) }
    private var sym: String { store.currencySymbol }

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "Cost Estimate",
                          subtitle: "Tune prices to your area",
                          systemIcon: "dollarsign.circle.fill")

            // Grand total card
            VStack(spacing: 6) {
                Text("Estimated build cost").font(AppFont.caption(13)).foregroundColor(AppColor.textSecondary)
                Text("\(sym)\(money(total))")
                    .font(.system(size: 40, weight: .heavy, design: .rounded))
                    .foregroundColor(AppColor.primary)
                Text("\(items.count) items · \(store.currency.code)")
                    .font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
            }
            .frame(maxWidth: .infinity)
            .blueprintCard()

            // Currency
            VStack(alignment: .leading, spacing: 10) {
                Text("Currency").font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 70), spacing: 8)], spacing: 8) {
                    ForEach(Currency.allCases) { c in
                        Button {
                            Haptics.selection(); store.currency = c
                        } label: {
                            Text("\(c.symbol) \(c.code)")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(store.currency == c ? .white : AppColor.textSecondary)
                                .frame(maxWidth: .infinity).padding(.vertical, 9)
                                .background(RoundedRectangle(cornerRadius: 10).fill(store.currency == c ? AppColor.primary : AppColor.bg))
                        }
                        .buttonStyle(PressableStyle())
                    }
                }
            }
            .blueprintCard()

            // Editable prices
            VStack(alignment: .leading, spacing: 4) {
                SectionHeader(title: "Unit prices", subtitle: "per \(store.unitSystem == .metric ? "metric" : "metric base") unit", systemIcon: "tag.fill")
                priceRow("Wall / floor board", "per m²", $store.prices.sheathingPerM2)
                priceRow("Framing lumber", "per m", $store.prices.framingPerM)
                priceRow("Roofing", "per m²", $store.prices.roofingPerM2)
                priceRow("Hardware cloth", "per m²", $store.prices.hardwareClothPerM2)
                priceRow("Roost bar", "per m", $store.prices.roostBarPerM)
                priceRow("Nest box", "each", $store.prices.nestBoxEach)
                priceRow("Fence post", "each", $store.prices.fencePostEach)
                priceRow("Hinge / latch set", "set", $store.prices.hingeSetEach)
                priceRow("Bedding / litter", "per m³", $store.prices.beddingPerM3)
                priceRow("Fasteners", "lot", $store.prices.fastenersFlat)
            }
            .blueprintCard()

            HStack(spacing: 10) {
                ChipButton(title: "Reset prices", icon: "arrow.counterclockwise", kind: .ghost) {
                    Haptics.tap(); withAnimation { store.prices = .default }
                }
                ChipButton(title: "Save estimate", icon: "tray.and.arrow.down.fill", kind: .primary) {
                    store.addHistory(.designed, title: "Cost estimate",
                                     summary: "\(sym)\(money(total)) · \(items.count) items")
                    withAnimation { showSaved = true }
                }
            }
            .frame(maxWidth: .infinity)

            DisclaimerBanner()
        }
        .navigationTitle("Cost Estimate")
        .navigationBarTitleDisplayMode(.inline)
        .toast(isShown: $showSaved, text: "Estimate saved to history")
    }

    private func priceRow(_ name: String, _ unit: String, _ value: Binding<Double>) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text(name).font(AppFont.body(14)).foregroundColor(AppColor.textPrimary)
                Text(unit).font(.system(size: 10, weight: .medium, design: .rounded)).foregroundColor(AppColor.textMuted)
            }
            Spacer()
            Text(sym).font(AppFont.mono(14)).foregroundColor(AppColor.textMuted)
            CurrencyField(value: value)
        }
        .padding(.vertical, 6)
    }
    private func money(_ v: Double) -> String { v == v.rounded() ? String(format: "%.0f", v) : String(format: "%.2f", v) }
}

/// Decimal field bound to a price value.
private struct CurrencyField: View {
    @Binding var value: Double
    @State private var text: String = ""
    var body: some View {
        TextField("0", text: $text, onEditingChanged: { editing in if !editing { sync() } })
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.trailing)
            .font(AppFont.mono(15))
            .foregroundColor(AppColor.textPrimary)
            .frame(width: 70)
            .padding(.horizontal, 10).padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 8).fill(AppColor.bg))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppColor.border, lineWidth: 1))
            .onChange(of: text) { _ in
                if let v = Double(text.replacingOccurrences(of: ",", with: ".")), v >= 0 { value = v }
            }
            .onAppear { text = format(value) }
    }
    private func sync() { text = format(value) }
    private func format(_ v: Double) -> String { v == v.rounded() ? String(format: "%.0f", v) : String(format: "%.2f", v) }
}
