//
//  PDFExporter.swift
//  Coopplans
//
//  Renders a multi-section coop plan report to a PDF file using
//  UIGraphicsPDFRenderer (no third-party dependencies).
//

import UIKit

struct ReportData {
    var title: String
    var flock: FlockConfig
    var requirements: CoopRequirements
    var layout: LayoutInput
    var compliance: [ComplianceRow]
    var overall: ComplianceStatus
    var materials: [MaterialItem]
    var materialsTotal: Double
    var currencySymbol: String
    var unitSystem: UnitSystem
}

enum PDFExporter {

    static func makePDF(_ data: ReportData) -> URL? {
        let pageW: CGFloat = 612, pageH: CGFloat = 792   // US Letter
        let margin: CGFloat = 40
        let contentW = pageW - margin * 2
        let bounds = CGRect(x: 0, y: 0, width: pageW, height: pageH)
        let renderer = UIGraphicsPDFRenderer(bounds: bounds)

        let blue = UIColor(red: 0.145, green: 0.388, blue: 0.922, alpha: 1)
        let navy = UIColor(red: 0.078, green: 0.192, blue: 0.36, alpha: 1)
        let grey = UIColor(red: 0.25, green: 0.35, blue: 0.51, alpha: 1)

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("CoopPlan-\(Int(Date().timeIntervalSince1970)).pdf")

        do {
            try renderer.writePDF(to: url) { ctx in
                var y: CGFloat = margin
                ctx.beginPage()

                func newPageIfNeeded(_ needed: CGFloat) {
                    if y + needed > pageH - margin {
                        ctx.beginPage()
                        y = margin
                    }
                }

                func draw(_ text: String, font: UIFont, color: UIColor, indent: CGFloat = 0) {
                    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
                    let rect = CGRect(x: margin + indent, y: y, width: contentW - indent, height: 1000)
                    let bounding = (text as NSString).boundingRect(
                        with: CGSize(width: contentW - indent, height: .greatestFiniteMagnitude),
                        options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: attrs, context: nil)
                    newPageIfNeeded(bounding.height + 4)
                    (text as NSString).draw(in: CGRect(x: margin + indent, y: y, width: contentW - indent, height: bounding.height + 4), withAttributes: attrs)
                    y += bounding.height + 6
                    _ = rect
                }

                func sectionHeader(_ title: String) {
                    newPageIfNeeded(40)
                    y += 8
                    let attrs: [NSAttributedString.Key: Any] = [
                        .font: UIFont.systemFont(ofSize: 15, weight: .bold), .foregroundColor: UIColor.white]
                    let r = CGRect(x: margin, y: y, width: contentW, height: 24)
                    blue.setFill()
                    UIBezierPath(roundedRect: r, cornerRadius: 6).fill()
                    (title as NSString).draw(in: CGRect(x: margin + 10, y: y + 4, width: contentW - 20, height: 18), withAttributes: attrs)
                    y += 32
                }

                func row(_ label: String, _ value: String) {
                    let lf = UIFont.systemFont(ofSize: 11, weight: .regular)
                    let vf = UIFont.systemFont(ofSize: 11, weight: .semibold)
                    newPageIfNeeded(18)
                    (label as NSString).draw(at: CGPoint(x: margin, y: y), withAttributes: [.font: lf, .foregroundColor: grey])
                    let vAttrs: [NSAttributedString.Key: Any] = [.font: vf, .foregroundColor: navy]
                    let vSize = (value as NSString).size(withAttributes: vAttrs)
                    (value as NSString).draw(at: CGPoint(x: pageW - margin - vSize.width, y: y), withAttributes: vAttrs)
                    y += 18
                }

                // Header
                draw("Coop Plans", font: .systemFont(ofSize: 24, weight: .heavy), color: blue)
                draw(data.title, font: .systemFont(ofSize: 13, weight: .semibold), color: navy)
                let df = DateFormatter(); df.dateStyle = .medium; df.timeStyle = .short
                draw("Generated \(df.string(from: Date()))  ·  Approximate guidelines only.", font: .systemFont(ofSize: 9, weight: .regular), color: grey)

                let sys = data.unitSystem
                let req = data.requirements

                // Flock
                sectionHeader("Flock")
                row("Bird type", data.flock.birdType.title)
                row("Flock size (plan for)", "\(req.birds) birds")
                row("Housing", data.flock.housing.title)
                row("Climate", data.flock.climate.title)

                // Requirements
                sectionHeader("Requirements")
                row("Coop floor area", Units.area(req.coopArea, system: sys))
                if req.runArea > 0 { row("Run area", Units.area(req.runArea, system: sys)) }
                if req.foragingArea > 0 { row("Recommended foraging", Units.area(req.foragingArea, system: sys)) }
                if req.roostLength > 0 { row("Roost length", Units.smallLength(req.roostLength, system: sys, decimals: 0)) }
                if req.nestBoxCount > 0 { row("Nest boxes", "\(req.nestBoxCount)") }
                row("Ventilation opening", Units.area(req.ventArea, system: sys))
                row("Airflow", "\(Int(req.ventCFM)) CFM")
                row("Feeders / Waterers", "\(req.feederCount) / \(req.watererCount)")
                if req.housing != .coopOnly { row("Fence height", "≥ " + Units.smallLength(req.fenceHeight, system: sys, decimals: 0)) }
                row("Bedding volume", Units.volume(req.beddingVolume, system: sys))

                // Compliance
                sectionHeader("Your layout vs norm — \(data.overall.label)")
                for c in data.compliance {
                    row("\(statusMark(c.status)) \(c.title)", "need \(c.requiredText) · have \(c.actualText)")
                }

                // Materials
                sectionHeader("Materials")
                for m in data.materials {
                    row(m.name, "\(trimmed(m.quantity)) \(m.unit)  ·  \(data.currencySymbol)\(trimmed(m.lineTotal))")
                }
                y += 4
                row("TOTAL ESTIMATE", "\(data.currencySymbol)\(trimmed(data.materialsTotal))")

                draw("\nNorms are approximate backyard guidelines and may differ from local regulations. Verify with your local authority before building.",
                     font: .systemFont(ofSize: 8, weight: .regular), color: grey)
            }
            return url
        } catch {
            return nil
        }
    }

    private static func statusMark(_ s: ComplianceStatus) -> String {
        switch s {
        case .meets: return "[OK]"
        case .calc: return "[--]"
        case .short: return "[!]"
        case .violation: return "[X]"
        }
    }

    private static func trimmed(_ v: Double) -> String {
        if v == v.rounded() { return String(format: "%.0f", v) }
        return String(format: "%.2f", v)
    }
}
