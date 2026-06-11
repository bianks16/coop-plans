//
//  DataModels.swift
//  Coopplans
//
//  Persisted records: saved projects, history, reminders, and the materials /
//  cost estimation engine.
//

import Foundation

// MARK: - Saved project

struct CoopProject: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var date: Date
    var flock: FlockConfig
    var layout: LayoutInput
    var note: String = ""
}

// MARK: - History

struct HistoryEntry: Codable, Identifiable, Equatable {
    var id = UUID()
    var date: Date
    var kind: HistoryKind
    var title: String
    var summary: String
}

// MARK: - Reminders

struct ReminderItem: Codable, Identifiable, Equatable {
    var id = UUID()
    var title: String
    var note: String
    var date: Date
    var isOn: Bool

    /// Stable notification identifier.
    var notifID: String { "coopplans.reminder.\(id.uuidString)" }
}

// MARK: - Materials & cost

struct MaterialItem: Identifiable {
    let id = UUID()
    var name: String
    var quantity: Double
    var unit: String
    var unitPrice: Double          // editable price in the chosen currency
    var category: String
    var lineTotal: Double { quantity * unitPrice }
}

/// Default unit prices (currency-neutral numbers, edited in Settings/Cost screen).
struct PriceBook: Codable, Equatable {
    var sheathingPerM2: Double = 9      // wall/roof board per m²
    var framingPerM: Double = 2.5       // 2x lumber per linear metre
    var roofingPerM2: Double = 12       // roofing per m²
    var hardwareClothPerM2: Double = 6  // welded wire / hardware cloth per m²
    var nestBoxEach: Double = 14
    var roostBarPerM: Double = 3
    var fencePostEach: Double = 7
    var hingeSetEach: Double = 9
    var beddingPerM3: Double = 28
    var fastenersFlat: Double = 25      // nails/screws/misc flat

    static let `default` = PriceBook()
}

enum MaterialsEstimator {

    /// Build a materials list from the actual layout dimensions + requirements.
    static func makeList(layout: LayoutInput, req: CoopRequirements, prices: PriceBook) -> [MaterialItem] {
        var items: [MaterialItem] = []

        let w = layout.coopWidth, l = layout.coopLength, h = layout.coopHeight
        // Walls: perimeter * height
        let wallArea = 2 * (w + l) * h
        // Roof: footprint + 15% overhang/pitch
        let roofArea = w * l * 1.15
        // Floor sheathing
        let floorArea = w * l
        // Framing: studs every ~0.6 m around perimeter + plates + roof rafters
        let perimeter = 2 * (w + l)
        let studCount = max(4, Int(ceil(perimeter / 0.6)))
        let framingLen = perimeter * 3 /* top/bottom/mid plates */ + Double(studCount) * h + roofArea * 1.1

        items.append(MaterialItem(name: "Wall sheathing", quantity: round2(wallArea), unit: "m²",
                                  unitPrice: prices.sheathingPerM2, category: "Coop shell"))
        items.append(MaterialItem(name: "Floor sheathing", quantity: round2(floorArea), unit: "m²",
                                  unitPrice: prices.sheathingPerM2, category: "Coop shell"))
        items.append(MaterialItem(name: "Roofing", quantity: round2(roofArea), unit: "m²",
                                  unitPrice: prices.roofingPerM2, category: "Coop shell"))
        items.append(MaterialItem(name: "Framing lumber", quantity: round2(framingLen), unit: "m",
                                  unitPrice: prices.framingPerM, category: "Coop shell"))

        // Vent screen
        if req.ventArea > 0 {
            items.append(MaterialItem(name: "Vent screen (hardware cloth)", quantity: round2(req.ventArea),
                                      unit: "m²", unitPrice: prices.hardwareClothPerM2, category: "Coop shell"))
        }

        // Roost bars
        if req.roostLength > 0 {
            let roostM = req.roostLength / 100.0
            items.append(MaterialItem(name: "Roost bars", quantity: round2(roostM), unit: "m",
                                      unitPrice: prices.roostBarPerM, category: "Fittings"))
        }
        // Nest boxes
        if req.nestBoxCount > 0 {
            items.append(MaterialItem(name: "Nest boxes", quantity: Double(req.nestBoxCount), unit: "ea",
                                      unitPrice: prices.nestBoxEach, category: "Fittings"))
        }

        // Run fencing
        if req.housing != .coopOnly {
            let runPerimeter = req.housing == .coopAndRun
                ? 2 * (layout.runWidth + layout.runLength)
                : 2 * (sqrt(req.foragingArea) * 2) // rough free-range perimeter
            let fenceH = max(layout.fenceHeight, req.fenceHeight) / 100.0
            let fenceArea = runPerimeter * fenceH
            items.append(MaterialItem(name: "Run fencing", quantity: round2(fenceArea), unit: "m²",
                                      unitPrice: prices.hardwareClothPerM2, category: "Run"))
            let posts = max(4, Int(ceil(runPerimeter / 2.0)))
            items.append(MaterialItem(name: "Fence posts", quantity: Double(posts), unit: "ea",
                                      unitPrice: prices.fencePostEach, category: "Run"))
        }

        // Door hardware
        items.append(MaterialItem(name: "Hinge / latch set", quantity: 1, unit: "set",
                                  unitPrice: prices.hingeSetEach, category: "Hardware"))
        items.append(MaterialItem(name: "Fasteners (nails/screws)", quantity: 1, unit: "lot",
                                  unitPrice: prices.fastenersFlat, category: "Hardware"))

        // Bedding
        if req.beddingVolume > 0 {
            items.append(MaterialItem(name: "Bedding / litter", quantity: round2(req.beddingVolume),
                                      unit: "m³", unitPrice: prices.beddingPerM3, category: "Bedding"))
        }

        return items
    }

    static func total(_ items: [MaterialItem]) -> Double {
        items.reduce(0) { $0 + $1.lineTotal }
    }

    private static func round2(_ v: Double) -> Double { (v * 100).rounded() / 100 }
}
