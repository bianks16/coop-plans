//
//  HistoryView.swift
//  Coopplans
//
//  13 · History — saved projects (load/delete) and the calculated / designed /
//  built activity log.
//

import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: AppStore
    @State private var loadedToast = false

    var body: some View {
        ScreenScaffold {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("History").font(AppFont.title(26)).foregroundColor(AppColor.textPrimary)
                    Text("Saved plans & activity").font(AppFont.caption(13)).foregroundColor(AppColor.textSecondary)
                }
                Spacer()
                Image(systemName: "clock.fill").font(.system(size: 22)).foregroundColor(AppColor.primary)
            }
            .padding(.top, 6)

            // Saved projects
            SectionHeader(title: "Saved plans", subtitle: "\(store.projects.count) saved", systemIcon: "tray.full.fill")
            if store.projects.isEmpty {
                emptyCard("No saved plans yet", "Save a plan from Requirements or My Layout to see it here.")
            } else {
                ForEach(store.projects) { project in
                    projectCard(project)
                }
            }

            // Activity log
            HStack {
                SectionHeader(title: "Activity", subtitle: "\(store.history.count) events", systemIcon: "list.bullet.rectangle")
                Spacer()
                if !store.history.isEmpty {
                    Button {
                        Haptics.tap(); withAnimation { store.clearHistory() }
                    } label: {
                        Text("Clear").font(AppFont.caption(13)).foregroundColor(AppColor.danger)
                    }
                }
            }
            if store.history.isEmpty {
                emptyCard("No activity yet", "Your calculations and saves will be logged here.")
            } else {
                ForEach(store.history) { entry in
                    activityRow(entry)
                }
            }
        }
        .navigationBarHidden(true)
        .toast(isShown: $loadedToast, text: "Plan loaded")
    }

    private func projectCard(_ project: CoopProject) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: project.flock.birdType.icon).foregroundColor(AppColor.primary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(project.name).font(AppFont.semibody(15)).foregroundColor(AppColor.textPrimary).lineLimit(1)
                    Text(dateText(project.date)).font(AppFont.caption(11)).foregroundColor(AppColor.textMuted)
                }
                Spacer()
            }
            HStack(spacing: 8) {
                tag("\(project.flock.planCount) birds")
                tag(project.flock.housing.title)
                tag(project.flock.climate.title)
            }
            HStack(spacing: 10) {
                ChipButton(title: "Load", icon: "arrow.down.circle.fill", kind: .primary) {
                    store.loadProject(project); Haptics.success(); withAnimation { loadedToast = true }
                }
                ChipButton(title: "Delete", icon: "trash", kind: .ghost) {
                    withAnimation { store.deleteProject(project) }
                }
            }
        }
        .blueprintCard()
    }

    private func activityRow(_ entry: HistoryEntry) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(AppColor.primary.opacity(0.12)).frame(width: 38, height: 38)
                Image(systemName: entry.kind.icon).foregroundColor(AppColor.primary).font(.system(size: 15, weight: .semibold))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.title).font(AppFont.semibody(14)).foregroundColor(AppColor.textPrimary)
                Text(entry.summary).font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary).lineLimit(2)
                Text("\(entry.kind.title) · \(dateText(entry.date))").font(.system(size: 10, weight: .medium, design: .rounded)).foregroundColor(AppColor.textMuted)
            }
            Spacer()
            Button {
                Haptics.tap(); withAnimation { store.deleteHistory(entry) }
            } label: {
                Image(systemName: "xmark.circle.fill").foregroundColor(AppColor.textMuted).font(.system(size: 18))
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: Space.radiusSm).fill(AppColor.card))
        .overlay(RoundedRectangle(cornerRadius: Space.radiusSm).stroke(AppColor.border, lineWidth: 1))
    }

    private func tag(_ s: String) -> some View {
        Text(s).font(.system(size: 10, weight: .semibold, design: .rounded))
            .foregroundColor(AppColor.textSecondary)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(Capsule().fill(AppColor.bg))
    }

    private func emptyCard(_ title: String, _ subtitle: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "tray").font(.system(size: 28)).foregroundColor(AppColor.textMuted)
            Text(title).font(AppFont.semibody(15)).foregroundColor(AppColor.textPrimary)
            Text(subtitle).font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 28)
        .blueprintCard()
    }

    private func dateText(_ d: Date) -> String {
        let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .short
        return f.string(from: d)
    }
}
