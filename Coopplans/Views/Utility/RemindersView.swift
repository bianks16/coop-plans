//
//  RemindersView.swift
//  Coopplans
//
//  14 · Reminders — real local notifications via UNUserNotificationCenter.
//

import SwiftUI
import UserNotifications

struct RemindersView: View {
    @EnvironmentObject private var store: AppStore
    @State private var newTitle = ""
    @State private var newNote = ""
    @State private var newDate = Date().addingTimeInterval(3600)
    @State private var authStatus: UNAuthorizationStatus = .notDetermined
    @State private var addedToast = false

    private let presets: [(String, String)] = [
        ("Buy materials", "Order lumber, hardware cloth and fasteners"),
        ("Check ventilation", "Inspect vents before the season changes"),
        ("Add fresh bedding", "Top up or replace the litter"),
        ("Predator check", "Walk the fence line and latches")
    ]

    var body: some View {
        ScreenScaffold {
            SectionHeader(title: "Reminders",
                          subtitle: "Build & seasonal tasks",
                          systemIcon: "bell.fill")

            authBanner

            // New reminder
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "New reminder", systemIcon: "plus.circle.fill")
                TextField("Title (e.g. Buy hardware cloth)", text: $newTitle)
                    .font(AppFont.body(15)).foregroundColor(AppColor.textPrimary)
                    .padding(12).background(RoundedRectangle(cornerRadius: 10).fill(AppColor.bg))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppColor.border, lineWidth: 1))
                TextField("Note (optional)", text: $newNote)
                    .font(AppFont.body(14)).foregroundColor(AppColor.textPrimary)
                    .padding(12).background(RoundedRectangle(cornerRadius: 10).fill(AppColor.bg))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppColor.border, lineWidth: 1))
                DatePicker("When", selection: $newDate, in: Date()...)
                    .font(AppFont.body(14)).accentColor(AppColor.primary)
                    .foregroundColor(AppColor.textSecondary)

                // presets
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(presets.indices, id: \.self) { i in
                            Button {
                                Haptics.selection(); newTitle = presets[i].0; newNote = presets[i].1
                            } label: {
                                Text(presets[i].0).font(AppFont.caption(12)).foregroundColor(AppColor.primary)
                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                    .background(Capsule().fill(AppColor.primary.opacity(0.10)))
                            }
                        }
                    }
                }
                PrimaryButton(title: "Add reminder", icon: "plus") { addReminder() }
            }
            .blueprintCard()

            // List
            SectionHeader(title: "Scheduled", subtitle: "\(store.reminders.count) reminders", systemIcon: "list.bullet")
            if store.reminders.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "bell.slash").font(.system(size: 26)).foregroundColor(AppColor.textMuted)
                    Text("No reminders yet").font(AppFont.semibody(14)).foregroundColor(AppColor.textPrimary)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 24).blueprintCard()
            } else {
                ForEach(store.reminders) { reminder in
                    reminderRow(reminder)
                }
            }
        }
        .navigationTitle("Reminders")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            NotificationManager.shared.authorizationStatus { authStatus = $0 }
        }
        .toast(isShown: $addedToast, text: "Reminder scheduled")
    }

    private var authBanner: some View {
        Group {
            if authStatus == .denied {
                infoBanner(icon: "exclamationmark.triangle.fill", color: AppColor.warn,
                           text: "Notifications are off. Enable them in iOS Settings to get reminders.")
            } else if authStatus == .notDetermined {
                Button {
                    NotificationManager.shared.requestAuthorization { granted in
                        authStatus = granted ? .authorized : .denied
                    }
                } label: {
                    infoBanner(icon: "bell.badge.fill", color: AppColor.primary,
                               text: "Tap to allow notifications so reminders can alert you.")
                }
            } else {
                EmptyView()
            }
        }
    }

    private func reminderRow(_ reminder: ReminderItem) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill((reminder.isOn ? AppColor.primary : AppColor.textMuted).opacity(0.14)).frame(width: 40, height: 40)
                Image(systemName: reminder.isOn ? "bell.fill" : "bell.slash.fill")
                    .foregroundColor(reminder.isOn ? AppColor.primary : AppColor.textMuted).font(.system(size: 15))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(reminder.title).font(AppFont.semibody(14)).foregroundColor(AppColor.textPrimary)
                if !reminder.note.isEmpty {
                    Text(reminder.note).font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary).lineLimit(1)
                }
                Text(dateText(reminder.date)).font(.system(size: 10, weight: .medium, design: .rounded)).foregroundColor(AppColor.textMuted)
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { reminder.isOn },
                set: { _ in store.toggleReminder(reminder) }
            )).labelsHidden().toggleStyle(SwitchToggleStyle(tint: AppColor.primary))
            Button {
                Haptics.tap(); withAnimation { store.deleteReminder(reminder) }
            } label: {
                Image(systemName: "trash").foregroundColor(AppColor.textMuted).font(.system(size: 15))
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: Space.radiusSm).fill(AppColor.card))
        .overlay(RoundedRectangle(cornerRadius: Space.radiusSm).stroke(AppColor.border, lineWidth: 1))
    }

    private func infoBanner(icon: String, color: Color, text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).foregroundColor(color)
            Text(text).font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Space.radiusSm).fill(color.opacity(0.10)))
    }

    private func addReminder() {
        let title = newTitle.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { Haptics.warning(); return }
        // Ensure authorization, then schedule.
        NotificationManager.shared.requestAuthorization { granted in
            authStatus = granted ? .authorized : .denied
            let r = ReminderItem(title: title, note: newNote, date: newDate, isOn: true)
            store.addReminder(r)
            store.addHistory(.designed, title: "Reminder set", summary: title)
            newTitle = ""; newNote = ""; newDate = Date().addingTimeInterval(3600)
            Haptics.success(); withAnimation { addedToast = true }
        }
    }

    private func dateText(_ d: Date) -> String {
        let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .short
        return f.string(from: d)
    }
}
