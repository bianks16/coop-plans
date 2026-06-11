//
//  SettingsView.swift
//  Coopplans
//
//  15 · Settings — every control is fully wired and persists. Theme changes
//  apply to the whole app immediately.
//

import SwiftUI
import UniformTypeIdentifiers
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var shareItem: ShareItem?
    @State private var showImporter = false
    @State private var showResetAlert = false
    @State private var toast = false
    @State private var toastText = ""
    @State private var notifStatus: UNAuthorizationStatus = .notDetermined

    var body: some View {
        ScreenScaffold {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Settings").font(AppFont.title(26)).foregroundColor(AppColor.textPrimary)
                    Text("Preferences & data").font(AppFont.caption(13)).foregroundColor(AppColor.textSecondary)
                }
                Spacer()
                Image(systemName: "gearshape.fill").font(.system(size: 22)).foregroundColor(AppColor.primary)
            }
            .padding(.top, 6)

            // Appearance
            card("Appearance", "paintbrush.fill") {
                Text("Theme").font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
                SegmentPicker(options: ThemeMode.allCases, selection: $store.themeMode,
                              title: { $0.title }, icon: { $0.icon })
                Text("Switches the whole app between light, dark and the system setting.")
                    .font(AppFont.caption(11)).foregroundColor(AppColor.textMuted)
            }

            // Units & currency
            card("Units & currency", "ruler.fill") {
                Text("Measurement units").font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
                SegmentPicker(options: UnitSystem.allCases, selection: $store.unitSystem,
                              title: { $0.shortTitle }, icon: { $0 == .metric ? "ruler" : "ruler.fill" })
                Text("Currency").font(AppFont.caption(12)).foregroundColor(AppColor.textMuted).padding(.top, 4)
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

            // Plan defaults
            card("Plan defaults", "bird.fill") {
                Text("Bird type").font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
                SegmentPicker(options: BirdType.allCases, selection: $store.flock.birdType,
                              title: { $0.title }, icon: { $0.icon })
                Text("Climate").font(AppFont.caption(12)).foregroundColor(AppColor.textMuted).padding(.top, 4)
                SegmentPicker(options: Climate.allCases, selection: $store.flock.climate,
                              title: { $0.title }, icon: { $0.icon })
            }

            // Notifications
            card("Notifications", "bell.fill") {
                HStack {
                    Text(notifStatusText).font(AppFont.body(14)).foregroundColor(AppColor.textSecondary)
                    Spacer()
                    if notifStatus != .authorized {
                        Button("Enable") {
                            NotificationManager.shared.requestAuthorization { granted in
                                notifStatus = granted ? .authorized : .denied
                                toastText = granted ? "Notifications enabled" : "Enable in iOS Settings"
                                Haptics.tap(); withAnimation { toast = true }
                            }
                        }
                        .font(AppFont.semibody(14)).foregroundColor(AppColor.primary)
                    } else {
                        Image(systemName: "checkmark.seal.fill").foregroundColor(AppColor.success)
                    }
                }
            }

            // Data
            card("Backup & export", "externaldrive.fill") {
                settingsButton("Export backup (.json)", "square.and.arrow.up") {
                    if let url = store.exportBackup() { shareItem = ShareItem(url: url) }
                }
                Divider().background(AppColor.border)
                settingsButton("Restore from backup", "square.and.arrow.down") {
                    showImporter = true
                }
                Divider().background(AppColor.border)
                settingsButton("Export PDF report", "doc.text") {
                    exportPDF()
                }
            }

            // Onboarding & reset
            card("App", "wrench.adjustable.fill") {
                settingsButton("Replay onboarding", "arrow.counterclockwise.circle") {
                    Haptics.tap(); store.replayOnboarding()
                }
                Divider().background(AppColor.border)
                Button {
                    Haptics.warning(); showResetAlert = true
                } label: {
                    HStack {
                        Image(systemName: "trash.fill").foregroundColor(AppColor.danger)
                        Text("Reset all data").font(AppFont.body(15)).foregroundColor(AppColor.danger)
                        Spacer()
                    }
                    .padding(.vertical, 6)
                }
            }

            // About
            VStack(alignment: .leading, spacing: 8) {
                SectionHeader(title: "About", systemIcon: "info.circle.fill")
                InfoRow(label: "App", value: "Coop Plans")
                InfoRow(label: "Version", value: appVersion)
                Text("All norms are approximate backyard guidelines and may differ from local regulations. Verify with your local authority before building. All data stays on this device.")
                    .font(AppFont.caption(11)).foregroundColor(AppColor.textMuted)
                    .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
            }
            .blueprintCard()
        }
        .navigationBarHidden(true)
        .onAppear { NotificationManager.shared.authorizationStatus { notifStatus = $0 } }
        .sheet(item: $shareItem) { item in ShareSheet(items: [item.url]) }
        .sheet(isPresented: $showImporter) {
            DocumentPicker { url in
                if store.importBackup(url) {
                    toastText = "Backup restored"; Haptics.success()
                } else {
                    toastText = "Couldn't read that file"; Haptics.warning()
                }
                withAnimation { toast = true }
            }
        }
        .alert(isPresented: $showResetAlert) {
            Alert(title: Text("Reset all data?"),
                  message: Text("This deletes saved plans, history, reminders and settings on this device."),
                  primaryButton: .destructive(Text("Reset")) {
                      store.resetAll(); NotificationManager.shared.cancelAll()
                      toastText = "All data reset"; Haptics.success(); withAnimation { toast = true }
                  },
                  secondaryButton: .cancel())
        }
        .toast(isShown: $toast, text: toastText)
    }

    private var notifStatusText: String {
        switch notifStatus {
        case .authorized, .provisional, .ephemeral: return "Notifications are on"
        case .denied: return "Notifications are off"
        default: return "Notifications not set up"
        }
    }

    private var appVersion: String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        return v
    }

    private func card<Content: View>(_ title: String, _ icon: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: title, systemIcon: icon)
            content()
        }
        .blueprintCard()
    }

    private func settingsButton(_ title: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap(); action()
        } label: {
            HStack {
                Image(systemName: icon).foregroundColor(AppColor.primary).frame(width: 22)
                Text(title).font(AppFont.body(15)).foregroundColor(AppColor.textPrimary)
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .bold)).foregroundColor(AppColor.textMuted)
            }
            .padding(.vertical, 6)
        }
    }

    private func exportPDF() {
        let req = store.requirements
        let rows = ComplianceEngine.evaluate(req: req, layout: store.layout, system: store.unitSystem)
        let materials = MaterialsEstimator.makeList(layout: store.layout, req: req, prices: store.prices)
        let data = ReportData(title: store.defaultProjectName(), flock: store.flock, requirements: req,
                              layout: store.layout, compliance: rows, overall: ComplianceEngine.overall(rows),
                              materials: materials, materialsTotal: MaterialsEstimator.total(materials),
                              currencySymbol: store.currencySymbol, unitSystem: store.unitSystem)
        if let url = PDFExporter.makePDF(data) { shareItem = ShareItem(url: url) }
    }
}

// MARK: - Document picker for restoring a backup

struct DocumentPicker: UIViewControllerRepresentable {
    var onPick: (URL) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let types: [UTType] = [.json, .data]
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types)
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: (URL) -> Void
        init(onPick: @escaping (URL) -> Void) { self.onPick = onPick }
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            if let url = urls.first { onPick(url) }
        }
    }
}
