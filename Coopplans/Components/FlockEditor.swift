//
//  FlockEditor.swift
//  Coopplans
//
//  Reusable controls for editing the flock configuration. Changing anything
//  here updates the shared store, so every requirement recalculates live.
//

import SwiftUI

/// Generic segmented selector for a small CaseIterable enum.
struct SegmentPicker<T: Hashable>: View {
    var options: [T]
    @Binding var selection: T
    var title: (T) -> String
    var icon: (T) -> String

    var body: some View {
        HStack(spacing: 6) {
            ForEach(options, id: \.self) { opt in
                let isSel = opt == selection
                Button {
                    Haptics.selection()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { selection = opt }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: icon(opt)).font(.system(size: 14, weight: .semibold))
                        Text(title(opt)).font(.system(size: 11, weight: .semibold, design: .rounded))
                            .lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .foregroundColor(isSel ? AppColor.onPrimary : AppColor.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(isSel ? AppColor.primary : AppColor.bg)
                    )
                }
                .buttonStyle(PressableStyle())
            }
        }
    }
}

struct FlockEditorCard: View {
    @EnvironmentObject private var store: AppStore
    var showHousingClimate: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Flock", subtitle: "Drives every calculation", systemIcon: "bird.fill")

            Text("Bird type").font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
            SegmentPicker(options: BirdType.allCases, selection: $store.flock.birdType,
                          title: { $0.title }, icon: { $0.icon })

            CountField(title: "Current flock", value: $store.flock.currentCount, range: 1...500, icon: "number")
            CountField(title: "Planned growth", value: $store.flock.growthCount, range: 0...500, icon: "chart.line.uptrend.xyaxis")

            if showHousingClimate {
                Text("Housing").font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
                SegmentPicker(options: HousingType.allCases, selection: $store.flock.housing,
                              title: { $0.title }, icon: { $0.icon })

                Text("Climate").font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
                SegmentPicker(options: Climate.allCases, selection: $store.flock.climate,
                              title: { $0.title }, icon: { $0.icon })
            }

            HStack {
                Image(systemName: "target").foregroundColor(AppColor.accent)
                Text("Planning for \(store.flock.planCount) \(store.flock.birdType.title.lowercased())")
                    .font(AppFont.semibody(13)).foregroundColor(AppColor.textPrimary)
                Spacer()
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 10).fill(AppColor.accent.opacity(0.10)))
        }
        .blueprintCard()
    }
}
