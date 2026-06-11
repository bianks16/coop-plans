//
//  ReportsView.swift
//  Coopplans
//
//  12 · Reports — requirements vs project, materials, cost. Export to PDF.
//

import SwiftUI

struct ReportsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var shareURL: ShareItem?
    @State private var building = false

    private var req: CoopRequirements { store.requirements }
    private var sys: UnitSystem { store.unitSystem }
    private var rows: [ComplianceRow] { ComplianceEngine.evaluate(req: req, layout: store.layout, system: sys) }
    private var overall: ComplianceStatus { ComplianceEngine.overall(rows) }
    private var materials: [MaterialItem] { MaterialsEstimator.makeList(layout: store.layout, req: req, prices: store.prices) }

    var body: some View {
        ScreenScaffold {
            header

            // Overview
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Compliance", systemImage: overall.icon).font(AppFont.heading()).foregroundColor(AppColor.textPrimary)
                    Spacer(); StatusBadge(status: overall)
                }
                ForEach(rows.prefix(4)) { r in
                    InfoRow(label: r.title, value: "\(r.actualText) / \(r.requiredText)",
                            valueColor: AppColor.status(r.status))
                }
                if rows.count > 4 {
                    Text("+ \(rows.count - 4) more checks in the PDF")
                        .font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
                }
            }
            .blueprintCard()

            // Requirements summary
            VStack(alignment: .leading, spacing: 10) {
                Label("Requirements", systemImage: "flame.fill").font(AppFont.heading()).foregroundColor(AppColor.textPrimary)
                InfoRow(label: "Coop floor", value: Units.area(req.coopArea, system: sys), icon: "house.fill")
                if req.runArea > 0 { InfoRow(label: "Run", value: Units.area(req.runArea, system: sys), icon: "leaf.fill") }
                InfoRow(label: "Ventilation", value: "\(Int(req.ventCFM)) CFM", icon: "wind")
                InfoRow(label: "Feeders / Waterers", value: "\(req.feederCount) / \(req.watererCount)", icon: "fork.knife")
            }
            .blueprintCard()

            // Cost summary
            VStack(alignment: .leading, spacing: 10) {
                Label("Materials & cost", systemImage: "doc.plaintext.fill").font(AppFont.heading()).foregroundColor(AppColor.textPrimary)
                InfoRow(label: "Line items", value: "\(materials.count)", icon: "number")
                InfoRow(label: "Estimated total",
                        value: "\(store.currencySymbol)\(money(MaterialsEstimator.total(materials)))",
                        valueColor: AppColor.primary, icon: "dollarsign.circle.fill")
            }
            .blueprintCard()

            PrimaryButton(title: building ? "Building PDF…" : "Export PDF report", icon: "square.and.arrow.up") {
                exportPDF()
            }

            DisclaimerBanner()
        }
        .navigationBarHidden(true)
        .sheet(item: $shareURL) { item in ShareSheet(items: [item.url]) }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Reports").font(AppFont.title(26)).foregroundColor(AppColor.textPrimary)
                Text(store.defaultProjectName()).font(AppFont.caption(13)).foregroundColor(AppColor.textSecondary)
            }
            Spacer()
            Image(systemName: "doc.text.fill").font(.system(size: 24)).foregroundColor(AppColor.primary)
        }
        .padding(.top, 6)
    }

    private func exportPDF() {
        building = true
        let data = ReportData(
            title: store.defaultProjectName(), flock: store.flock, requirements: req,
            layout: store.layout, compliance: rows, overall: overall,
            materials: materials, materialsTotal: MaterialsEstimator.total(materials),
            currencySymbol: store.currencySymbol, unitSystem: sys)
        DispatchQueue.global(qos: .userInitiated).async {
            let url = PDFExporter.makePDF(data)
            DispatchQueue.main.async {
                building = false
                if let url = url {
                    store.addHistory(.designed, title: "PDF report exported", summary: overall.label)
                    shareURL = ShareItem(url: url)
                    Haptics.success()
                } else { Haptics.warning() }
            }
        }
    }

    private func money(_ v: Double) -> String { v == v.rounded() ? String(format: "%.0f", v) : String(format: "%.2f", v) }
}

struct ShareItem: Identifiable {
    let id = UUID()
    let url: URL
}
