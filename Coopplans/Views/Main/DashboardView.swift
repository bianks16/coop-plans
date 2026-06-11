//
//  DashboardView.swift
//  Coopplans
//
//  The planning hub. Shows the live flock summary, a requirements snapshot and
//  a grid of every tool screen.
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var store: AppStore

    private let tools = DashTool.allCases

    var body: some View {
        ScreenScaffold {
            header

            // Flock summary chip row
            FlockSummaryCard()

            // Requirements snapshot
            NavigationLink(destination: RequirementsView()) {
                RequirementsSnapshot(req: store.requirements, system: store.unitSystem)
            }
            .buttonStyle(PressableStyle())

            SectionHeader(title: "Tools", subtitle: "Plan every part of the coop", systemIcon: "square.grid.2x2.fill")

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(tools) { tool in
                    NavigationLink(destination: tool.destination) {
                        ToolCard(tool: tool)
                    }
                    .buttonStyle(PressableStyle())
                }
            }

            DisclaimerBanner()
        }
        .navigationBarHidden(true)
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Coop Plans").font(AppFont.title(26)).foregroundColor(AppColor.textPrimary)
                Text("Plan the coop, fit the flock.").font(AppFont.caption(13))
                    .foregroundColor(AppColor.textSecondary)
            }
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AppColor.primary.opacity(0.12)).frame(width: 46, height: 46)
                Image(systemName: store.flock.birdType.icon)
                    .font(.system(size: 22, weight: .semibold)).foregroundColor(AppColor.primary)
            }
        }
        .padding(.top, 6)
    }
}

// MARK: - Flock summary

struct FlockSummaryCard: View {
    @EnvironmentObject private var store: AppStore
    var body: some View {
        HStack(spacing: 10) {
            summaryChip(icon: store.flock.birdType.icon, value: store.flock.birdType.title, label: "Type")
            summaryChip(icon: "number", value: "\(store.flock.planCount)", label: "Birds")
            summaryChip(icon: store.flock.housing.icon, value: short(store.flock.housing.title), label: "Housing")
            summaryChip(icon: store.flock.climate.icon, value: store.flock.climate.title, label: "Climate")
        }
    }
    private func short(_ s: String) -> String { s.replacingOccurrences(of: "Coop + Run", with: "Coop+Run") }
    private func summaryChip(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 15, weight: .semibold)).foregroundColor(AppColor.primary)
            Text(value).font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(AppColor.textPrimary).lineLimit(1).minimumScaleFactor(0.6)
            Text(label).font(.system(size: 9, weight: .semibold, design: .rounded)).foregroundColor(AppColor.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 14).fill(AppColor.card))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColor.border, lineWidth: 1))
    }
}

// MARK: - Requirements snapshot

struct RequirementsSnapshot: View {
    var req: CoopRequirements
    var system: UnitSystem
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Requirements", systemImage: "flame.fill")
                    .font(AppFont.heading()).foregroundColor(AppColor.textPrimary)
                Spacer()
                Image(systemName: "chevron.right").foregroundColor(AppColor.textMuted).font(.system(size: 13, weight: .bold))
            }
            HStack(spacing: 10) {
                miniStat("Coop", Units.area(req.coopArea, system: system), "house.fill")
                miniStat(req.runArea > 0 ? "Run" : "Forage",
                         Units.area(req.runArea > 0 ? req.runArea : req.foragingArea, system: system),
                         "leaf.fill")
                miniStat("Vent", "\(Int(req.ventCFM)) CFM", "wind")
            }
        }
        .blueprintCard()
    }
    private func miniStat(_ label: String, _ value: String, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).font(.system(size: 13, weight: .bold)).foregroundColor(AppColor.accent)
            Text(value).font(AppFont.mono(15, weight: .bold)).foregroundColor(AppColor.textPrimary)
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(label).font(AppFont.caption(11)).foregroundColor(AppColor.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(AppColor.bg))
    }
}

// MARK: - Tool card + tool registry

struct ToolCard: View {
    var tool: DashTool
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(tool.accent.opacity(0.14)).frame(width: 40, height: 40)
                    Image(systemName: tool.icon).font(.system(size: 18, weight: .semibold)).foregroundColor(tool.accent)
                }
                Spacer()
                if tool.isPriority {
                    Image(systemName: "flame.fill").font(.system(size: 12)).foregroundColor(AppColor.warn)
                }
            }
            Text(tool.title).font(AppFont.semibody(15)).foregroundColor(AppColor.textPrimary)
                .lineLimit(1).minimumScaleFactor(0.7)
            Text(tool.subtitle).font(AppFont.caption(11)).foregroundColor(AppColor.textSecondary)
                .lineLimit(2).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: Space.radius, style: .continuous).fill(AppColor.card))
        .overlay(RoundedRectangle(cornerRadius: Space.radius, style: .continuous).stroke(AppColor.border, lineWidth: 1))
        .shadow(color: AppColor.shadow, radius: 8, y: 4)
    }
}

enum DashTool: Int, CaseIterable, Identifiable {
    case requirements, layout, nestBoxes, roost, ventilation, run, feeder, bedding, materials, cost, photo, reminders
    var id: Int { rawValue }

    var title: String {
        switch self {
        case .requirements: return "Requirements"
        case .layout: return "My Layout"
        case .nestBoxes: return "Nest Boxes"
        case .roost: return "Roost Plan"
        case .ventilation: return "Ventilation"
        case .run: return "Run & Fencing"
        case .feeder: return "Feeder & Water"
        case .bedding: return "Bedding & Floor"
        case .materials: return "Materials List"
        case .cost: return "Cost Estimate"
        case .photo: return "Photo / Sketch"
        case .reminders: return "Reminders"
        }
    }
    var subtitle: String {
        switch self {
        case .requirements: return "Space, roost, nests, vent"
        case .layout: return "Your sizes vs the norm"
        case .nestBoxes: return "Count, size, placement"
        case .roost: return "Length, height, spacing"
        case .ventilation: return "Opening & airflow by climate"
        case .run: return "Outdoor area & fence"
        case .feeder: return "Feed & water points"
        case .bedding: return "Floor type & litter volume"
        case .materials: return "Build spec from your sizes"
        case .cost: return "Material cost estimate"
        case .photo: return "Site photo & plan sketch"
        case .reminders: return "Build & season reminders"
        }
    }
    var icon: String {
        switch self {
        case .requirements: return "flame.fill"
        case .layout: return "ruler.fill"
        case .nestBoxes: return "square.grid.3x1.below.line.grid.1x2"
        case .roost: return "rectangle.split.3x1.fill"
        case .ventilation: return "wind"
        case .run: return "leaf.fill"
        case .feeder: return "drop.fill"
        case .bedding: return "square.stack.3d.up.fill"
        case .materials: return "doc.plaintext.fill"
        case .cost: return "dollarsign.circle.fill"
        case .photo: return "photo.on.rectangle.angled"
        case .reminders: return "bell.fill"
        }
    }
    var accent: Color {
        switch self {
        case .requirements, .layout: return AppColor.primary
        case .cost, .materials: return AppColor.accent
        default: return AppColor.primary
        }
    }
    var isPriority: Bool { self == .requirements || self == .layout }

    @ViewBuilder var destination: some View {
        switch self {
        case .requirements: RequirementsView()
        case .layout: MyLayoutView()
        case .nestBoxes: NestBoxesView()
        case .roost: RoostPlanView()
        case .ventilation: VentilationView()
        case .run: RunFencingView()
        case .feeder: FeederWaterView()
        case .bedding: BeddingFloorView()
        case .materials: MaterialsListView()
        case .cost: CostEstimateView()
        case .photo: PhotoSketchView()
        case .reminders: RemindersView()
        }
    }
}
