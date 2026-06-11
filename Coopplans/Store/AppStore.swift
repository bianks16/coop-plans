//
//  AppStore.swift
//  Coopplans
//
//  Single source of truth (MVVM model/store layer). Holds all app state and
//  persists it to UserDefaults as one Codable snapshot. Injected app-wide via
//  @EnvironmentObject.
//

import SwiftUI
import Combine

final class AppStore: ObservableObject {

    // MARK: Flow
    @Published var hasCompletedOnboarding: Bool { didSet { persist() } }

    // MARK: Flock + layout (the working plan)
    @Published var flock: FlockConfig { didSet { persist() } }
    @Published var layout: LayoutInput { didSet { persist() } }

    // MARK: Saved records
    @Published var projects: [CoopProject] { didSet { persist() } }
    @Published var history: [HistoryEntry] { didSet { persist() } }
    @Published var reminders: [ReminderItem] { didSet { persist() } }

    // MARK: Sketch / photo
    @Published var sketchStrokes: [SketchStroke] { didSet { persist() } }
    @Published var sitePhotoFilename: String? { didSet { persist() } }

    // MARK: Settings
    @Published var unitSystem: UnitSystem { didSet { persist() } }
    @Published var currency: Currency { didSet { persist() } }
    @Published var themeMode: ThemeMode { didSet { persist() } }
    @Published var prices: PriceBook { didSet { persist() } }

    // Live-derived requirement set
    var requirements: CoopRequirements { CoopCalculator.compute(flock) }

    var currencySymbol: String { currency.symbol }

    // MARK: - Init / load

    private let key = "coopplans.state.v1"
    private var loading = false

    init() {
        loading = true
        let s = AppStore.load()
        hasCompletedOnboarding = s.hasCompletedOnboarding
        flock = s.flock
        layout = s.layout
        projects = s.projects
        history = s.history
        reminders = s.reminders
        sketchStrokes = s.sketchStrokes
        sitePhotoFilename = s.sitePhotoFilename
        unitSystem = s.unitSystem
        currency = s.currency
        themeMode = s.themeMode
        prices = s.prices
        loading = false
    }

    // MARK: - Persistence

    struct PersistedState: Codable {
        var hasCompletedOnboarding = false
        var flock = FlockConfig()
        var layout = LayoutInput()
        var projects: [CoopProject] = []
        var history: [HistoryEntry] = []
        var reminders: [ReminderItem] = []
        var sketchStrokes: [SketchStroke] = []
        var sitePhotoFilename: String? = nil
        var unitSystem: UnitSystem = .metric
        var currency: Currency = .usd
        var themeMode: ThemeMode = .system
        var prices: PriceBook = .default
    }

    private func snapshot() -> PersistedState {
        PersistedState(
            hasCompletedOnboarding: hasCompletedOnboarding,
            flock: flock, layout: layout, projects: projects, history: history,
            reminders: reminders, sketchStrokes: sketchStrokes,
            sitePhotoFilename: sitePhotoFilename, unitSystem: unitSystem,
            currency: currency, themeMode: themeMode, prices: prices)
    }

    private func persist() {
        guard !loading else { return }
        if let data = try? JSONEncoder().encode(snapshot()) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    static func load() -> PersistedState {
        let key = "coopplans.state.v1"
        guard let data = UserDefaults.standard.data(forKey: key),
              let s = try? JSONDecoder().decode(PersistedState.self, from: data)
        else { return PersistedState() }
        return s
    }

    // MARK: - Actions

    func completeOnboarding() { hasCompletedOnboarding = true }

    // MARK: Backup / restore

    /// Writes a JSON backup of all data to a temp file for sharing.
    func exportBackup() -> URL? {
        guard let data = try? JSONEncoder().encode(snapshot()) else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("CoopPlans-Backup.json")
        do { try data.write(to: url, options: .atomic); return url } catch { return nil }
    }

    /// Restores all data from a previously exported backup file.
    @discardableResult
    func importBackup(_ url: URL) -> Bool {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url),
              let s = try? JSONDecoder().decode(PersistedState.self, from: data) else { return false }
        apply(s)
        return true
    }

    private func apply(_ s: PersistedState) {
        loading = true
        hasCompletedOnboarding = s.hasCompletedOnboarding
        flock = s.flock; layout = s.layout; projects = s.projects; history = s.history
        reminders = s.reminders; sketchStrokes = s.sketchStrokes
        sitePhotoFilename = s.sitePhotoFilename; unitSystem = s.unitSystem
        currency = s.currency; themeMode = s.themeMode; prices = s.prices
        loading = false
        persist()
    }

    /// Wipe everything back to first-run defaults.
    func resetAll() {
        apply(PersistedState())
    }

    /// Reset onboarding (used from Settings).
    func replayOnboarding() { hasCompletedOnboarding = false }

    func addHistory(_ kind: HistoryKind, title: String, summary: String) {
        let entry = HistoryEntry(date: Date(), kind: kind, title: title, summary: summary)
        history.insert(entry, at: 0)
        if history.count > 100 { history.removeLast(history.count - 100) }
    }

    func deleteHistory(_ entry: HistoryEntry) {
        history.removeAll { $0.id == entry.id }
    }

    func clearHistory() { history.removeAll() }

    /// Save the current working plan as a named project + log history.
    @discardableResult
    func saveProject(name: String, note: String = "") -> CoopProject {
        let p = CoopProject(name: name.isEmpty ? defaultProjectName() : name,
                            date: Date(), flock: flock, layout: layout, note: note)
        projects.insert(p, at: 0)
        let req = requirements
        addHistory(.designed, title: p.name,
                   summary: "\(flock.planCount) \(flock.birdType.title.lowercased()) · coop \(Units.area(req.coopArea, system: unitSystem))")
        return p
    }

    func deleteProject(_ project: CoopProject) {
        projects.removeAll { $0.id == project.id }
    }

    func loadProject(_ project: CoopProject) {
        flock = project.flock
        layout = project.layout
    }

    func defaultProjectName() -> String {
        "\(flock.birdType.title) coop · \(flock.planCount) birds"
    }

    // MARK: Reminders

    func addReminder(_ r: ReminderItem) {
        reminders.insert(r, at: 0)
        if r.isOn { NotificationManager.shared.schedule(r) }
    }

    func updateReminder(_ r: ReminderItem) {
        guard let idx = reminders.firstIndex(where: { $0.id == r.id }) else { return }
        reminders[idx] = r
        NotificationManager.shared.cancel(r)
        if r.isOn { NotificationManager.shared.schedule(r) }
    }

    func deleteReminder(_ r: ReminderItem) {
        NotificationManager.shared.cancel(r)
        reminders.removeAll { $0.id == r.id }
    }

    func toggleReminder(_ r: ReminderItem) {
        guard let idx = reminders.firstIndex(where: { $0.id == r.id }) else { return }
        reminders[idx].isOn.toggle()
        let updated = reminders[idx]
        NotificationManager.shared.cancel(updated)
        if updated.isOn { NotificationManager.shared.schedule(updated) }
    }
}

// MARK: - Resilient decoding (forward-compatible backups / partial state)

extension AppStore.PersistedState {
    enum CodingKeys: String, CodingKey {
        case hasCompletedOnboarding, flock, layout, projects, history, reminders
        case sketchStrokes, sitePhotoFilename, unitSystem, currency, themeMode, prices
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init()
        if let v = try? c.decode(Bool.self, forKey: .hasCompletedOnboarding) { hasCompletedOnboarding = v }
        if let v = try? c.decode(FlockConfig.self, forKey: .flock) { flock = v }
        if let v = try? c.decode(LayoutInput.self, forKey: .layout) { layout = v }
        if let v = try? c.decode([CoopProject].self, forKey: .projects) { projects = v }
        if let v = try? c.decode([HistoryEntry].self, forKey: .history) { history = v }
        if let v = try? c.decode([ReminderItem].self, forKey: .reminders) { reminders = v }
        if let v = try? c.decode([SketchStroke].self, forKey: .sketchStrokes) { sketchStrokes = v }
        if let v = try? c.decode(String?.self, forKey: .sitePhotoFilename) { sitePhotoFilename = v }
        if let v = try? c.decode(UnitSystem.self, forKey: .unitSystem) { unitSystem = v }
        if let v = try? c.decode(Currency.self, forKey: .currency) { currency = v }
        if let v = try? c.decode(ThemeMode.self, forKey: .themeMode) { themeMode = v }
        if let v = try? c.decode(PriceBook.self, forKey: .prices) { prices = v }
    }
}
