//
//  BeddingFloorView.swift
//  Coopplans
//
//  08 · Bedding & Floor — floor type, litter depth, area & volume.
//

import SwiftUI

struct BeddingFloorView: View {
    @EnvironmentObject private var store: AppStore
    // Floor type persists independently in UserDefaults.
    @AppStorage("coop.floorType") private var floorTypeRaw: String = FloorType.deepLitter.rawValue

    private var req: CoopRequirements { store.requirements }
    private var sys: UnitSystem { store.unitSystem }
    private var floorType: FloorType {
        get { FloorType(rawValue: floorTypeRaw) ?? .deepLitter }
    }

    private var floorArea: Double { store.layout.coopArea }
    private var beddingDepthCm: Double { max(req.beddingDepth, floorType.minDepthCm) }
    private var beddingVolume: Double { floorArea * beddingDepthCm / 100 }
    private var bags: Int { max(1, Int(ceil(beddingVolume / 0.1))) } // ~0.1 m³ expanded per bag

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "Bedding & Floor",
                          subtitle: "Litter type, depth & volume",
                          systemIcon: "square.stack.3d.up.fill")

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Floor type", systemIcon: "square.grid.2x2.fill")
                ForEach(FloorType.allCases) { type in
                    OptionCard(title: type.title, subtitle: type.blurb, icon: type.icon,
                               selected: floorType == type) {
                        floorTypeRaw = type.rawValue
                    }
                }
            }
            .blueprintCard()

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                StatTile(icon: "square.dashed", label: "Floor area",
                         value: Units.area(floorArea, system: sys),
                         caption: "from your coop box")
                StatTile(icon: "arrow.up.and.down", label: "Litter depth", accent: AppColor.accent,
                         value: Units.smallLength(beddingDepthCm, system: sys, decimals: 0),
                         caption: "\(req.climate.title) climate")
                StatTile(icon: "cube.box.fill", label: "Litter volume",
                         value: Units.volume(beddingVolume, system: sys),
                         caption: "to fill the floor")
                StatTile(icon: "shippingbox.fill", label: "Bags (≈)", accent: AppColor.accent,
                         value: "\(bags)",
                         caption: "≈ 0.1 m³ each")
            }

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Litter care", systemIcon: "lightbulb.fill")
                Text(floorType.care).font(AppFont.body(13)).foregroundColor(AppColor.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Divider().background(AppColor.border)
                tip("Keep litter dry — damp bedding drives ammonia and respiratory problems.")
                tip("Stir or top up weekly; full clean-out depends on flock size and method.")
            }
            .blueprintCard()

            DisclaimerBanner()
        }
        .navigationTitle("Bedding & Floor")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func tip(_ s: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill").foregroundColor(AppColor.success).font(.system(size: 13))
            Text(s).font(AppFont.body(13)).foregroundColor(AppColor.textSecondary).fixedSize(horizontal: false, vertical: true)
        }
    }
}

enum FloorType: String, CaseIterable, Identifiable {
    case deepLitter, shavings, sand, droppingsBoard
    var id: String { rawValue }
    var title: String {
        switch self {
        case .deepLitter: return "Deep litter"
        case .shavings: return "Pine shavings"
        case .sand: return "Sand"
        case .droppingsBoard: return "Slatted / droppings board"
        }
    }
    var icon: String {
        switch self {
        case .deepLitter: return "square.stack.3d.up.fill"
        case .shavings: return "leaf.fill"
        case .sand: return "circle.grid.3x3.fill"
        case .droppingsBoard: return "rectangle.split.3x1.fill"
        }
    }
    var blurb: String {
        switch self {
        case .deepLitter: return "Built-up composting layer — warm, low-effort in winter."
        case .shavings: return "Absorbent and cheap — refresh regularly."
        case .sand: return "Drains and scoops like litter — great in hot, dry climates."
        case .droppingsBoard: return "Wire/slat floor with a tray — minimal bedding."
        }
    }
    var minDepthCm: Double {
        switch self {
        case .deepLitter: return 15
        case .shavings: return 8
        case .sand: return 5
        case .droppingsBoard: return 2
        }
    }
    var care: String {
        switch self {
        case .deepLitter: return "Add fresh shavings over droppings and let it compost. Turn it regularly; do a full strip once or twice a year."
        case .shavings: return "Spot-clean daily and replace when damp or soiled. Cheap and very absorbent."
        case .sand: return "Sift droppings out daily like a litter box. Use coarse construction sand, never fine play sand."
        case .droppingsBoard: return "Scrape the board/tray daily — almost no bedding needed, keeps the coop very dry."
        }
    }
}
