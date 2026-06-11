//
//  Requirements.swift
//  Coopplans
//
//  Pure calculation engine: flock configuration -> concrete metric requirements.
//  Stateless and deterministic so every screen and the report share one source
//  of truth. All outputs are in metric base units.
//

import Foundation

/// The flock inputs that drive every calculation.
struct FlockConfig: Codable, Equatable {
    var birdType: BirdType = .chickens
    var currentCount: Int = 6
    var growthCount: Int = 0          // extra birds you plan to add later
    var housing: HousingType = .coopAndRun
    var climate: Climate = .temperate

    /// Birds you should build for (current + planned growth).
    var planCount: Int { max(1, currentCount + growthCount) }
}

/// Computed requirement set for a flock.
struct CoopRequirements: Equatable {
    var birds: Int
    var birdType: BirdType
    var housing: HousingType
    var climate: Climate

    var coopArea: Double            // m²
    var runArea: Double             // m² (0 when not applicable)
    var foragingArea: Double        // m² recommended foraging (free-range)
    var roostLength: Double         // cm total (0 = not applicable)
    var roostHeight: Double         // cm
    var nestBoxCount: Int           // 0 = ground nesting
    var nestBoxSize: (w: Double, d: Double, h: Double)
    var ventArea: Double            // m² of vent opening
    var ventCFM: Double             // airflow
    var feederCount: Int
    var feederLength: Double        // cm total linear
    var watererCount: Int
    var fenceHeight: Double         // cm
    var fenceBury: Double           // cm
    var beddingDepth: Double        // cm
    var beddingVolume: Double       // m³ (uses required coop area)

    static func == (l: CoopRequirements, r: CoopRequirements) -> Bool {
        l.birds == r.birds && l.birdType == r.birdType && l.housing == r.housing &&
        l.climate == r.climate && l.coopArea == r.coopArea && l.runArea == r.runArea
    }
}

enum CoopCalculator {

    static func compute(_ flock: FlockConfig) -> CoopRequirements {
        let n = flock.planCount
        let norms = BirdNorms.forType(flock.birdType)
        let nD = Double(n)

        let coopArea = norms.coopAreaPerBird * nD

        // Run area depends on housing strategy.
        var runArea = 0.0
        var foraging = 0.0
        switch flock.housing {
        case .coopOnly:
            runArea = 0
        case .coopAndRun:
            runArea = norms.runAreaPerBird * nD
        case .freeRange:
            runArea = 0
            // Recommend roughly 4x the run norm as free-range foraging space.
            foraging = norms.runAreaPerBird * nD * 4
        }

        // Roost
        let roostLength = norms.roostLengthPerBird * nD

        // Nest boxes
        let nestCount: Int = norms.birdsPerNestBox > 0
            ? max(1, Int(ceil(nD / Double(norms.birdsPerNestBox))))
            : 0

        // Ventilation
        let ventArea = coopArea * norms.baseVentRatio * flock.climate.ventMultiplier
        let ventCFM = nD * norms.cfmPerBird * flock.climate.cfmMultiplier

        // Feed & water
        let feederCount = max(1, Int(ceil(nD / Double(norms.birdsPerFeeder))))
        let feederLength = norms.feederLengthPerBird * nD
        let watererCount = max(1, Int(ceil(nD / Double(norms.birdsPerWaterer))))

        // Bedding
        let beddingDepthCm = norms.beddingDepth * climateBeddingFactor(flock.climate)
        let beddingVolume = coopArea * (beddingDepthCm / 100.0)

        return CoopRequirements(
            birds: n,
            birdType: flock.birdType,
            housing: flock.housing,
            climate: flock.climate,
            coopArea: coopArea,
            runArea: runArea,
            foragingArea: foraging,
            roostLength: roostLength,
            roostHeight: norms.roostHeight,
            nestBoxCount: nestCount,
            nestBoxSize: norms.nestBoxSize,
            ventArea: ventArea,
            ventCFM: ventCFM,
            feederCount: feederCount,
            feederLength: feederLength,
            watererCount: watererCount,
            fenceHeight: norms.fenceHeight,
            fenceBury: norms.fenceBury,
            beddingDepth: beddingDepthCm,
            beddingVolume: beddingVolume
        )
    }

    private static func climateBeddingFactor(_ c: Climate) -> Double {
        switch c {
        case .hot: return 0.7
        case .temperate: return 1.0
        case .cold: return 1.4   // deep litter for warmth
        }
    }
}

// MARK: - Compliance comparison

/// One requirement-vs-actual comparison row.
struct ComplianceRow: Identifiable {
    let id = UUID()
    var title: String
    var requiredText: String
    var actualText: String
    var status: ComplianceStatus
    var advice: String
}

enum ComplianceEngine {

    /// Compares the user's layout against the computed requirement.
    static func evaluate(req: CoopRequirements, layout: LayoutInput, system: UnitSystem) -> [ComplianceRow] {
        var rows: [ComplianceRow] = []

        // Coop floor area
        let coopActual = layout.coopArea
        rows.append(areaRow(
            title: "Coop floor area",
            required: req.coopArea, actual: coopActual, system: system,
            shortAdvice: "Enlarge the coop footprint or reduce the flock.",
            okAdvice: "Indoor space meets the per-bird norm."))

        // Run area (only when relevant)
        if req.housing == .coopAndRun {
            rows.append(areaRow(
                title: "Run area",
                required: req.runArea, actual: layout.runArea, system: system,
                shortAdvice: "Extend the run fence line — birds need outdoor room to avoid pecking.",
                okAdvice: "Run gives each bird enough outdoor space."))
        }

        // Roost length
        if req.roostLength > 0 {
            rows.append(lengthRow(
                title: "Roost length",
                requiredCm: req.roostLength, actualCm: layout.roostLength, system: system,
                shortAdvice: "Add another perch bar so every bird can roost at night.",
                okAdvice: "Every bird has room on the perch."))
        }

        // Nest boxes
        if req.nestBoxCount > 0 {
            rows.append(countRow(
                title: "Nest boxes",
                required: req.nestBoxCount, actual: layout.nestBoxes, unit: "boxes",
                shortAdvice: "Add nest boxes — too few causes egg-laying competition.",
                okAdvice: "Enough nest boxes for the flock."))
        }

        // Ventilation
        rows.append(areaRow(
            title: "Ventilation opening",
            required: req.ventArea, actual: layout.ventArea, system: system,
            shortAdvice: "Add vents high on the walls/gables to clear moisture and ammonia.",
            okAdvice: "Vent opening matches the climate requirement."))

        // Feeders
        rows.append(countRow(
            title: "Feeder stations",
            required: req.feederCount, actual: layout.feeders, unit: "feeders",
            shortAdvice: "Add a feeder so birds aren't crowded out at meals.",
            okAdvice: "Enough feeding points for the flock."))

        // Waterers
        rows.append(countRow(
            title: "Waterer stations",
            required: req.watererCount, actual: layout.waterers, unit: "waterers",
            shortAdvice: "Add a waterer — fresh water must always be reachable.",
            okAdvice: "Enough watering points for the flock."))

        // Fence height (run / free-range)
        if req.housing != .coopOnly {
            rows.append(minRow(
                title: "Fence height",
                requiredCm: req.fenceHeight, actualCm: layout.fenceHeight, system: system,
                shortAdvice: "Raise the fence to keep birds in and predators out.",
                okAdvice: "Fence height is at or above the recommended minimum."))
        }

        return rows
    }

    static func overall(_ rows: [ComplianceRow]) -> ComplianceStatus {
        if rows.contains(where: { $0.status == .violation }) { return .violation }
        if rows.contains(where: { $0.status == .short }) { return .short }
        if rows.isEmpty { return .calc }
        return .meets
    }

    // MARK: helpers

    private static func ratioStatus(_ actual: Double, _ required: Double) -> ComplianceStatus {
        guard required > 0 else { return .calc }
        if actual <= 0 { return .violation }
        let r = actual / required
        if r >= 0.999 { return .meets }
        if r >= 0.8 { return .short }
        return .violation
    }

    private static func areaRow(title: String, required: Double, actual: Double,
                                system: UnitSystem, shortAdvice: String, okAdvice: String) -> ComplianceRow {
        let status = ratioStatus(actual, required)
        return ComplianceRow(
            title: title,
            requiredText: Units.area(required, system: system),
            actualText: actual > 0 ? Units.area(actual, system: system) : "not set",
            status: status,
            advice: status == .meets ? okAdvice : shortAdvice)
    }

    private static func lengthRow(title: String, requiredCm: Double, actualCm: Double,
                                  system: UnitSystem, shortAdvice: String, okAdvice: String) -> ComplianceRow {
        let status = ratioStatus(actualCm, requiredCm)
        return ComplianceRow(
            title: title,
            requiredText: Units.smallLength(requiredCm, system: system, decimals: 0),
            actualText: actualCm > 0 ? Units.smallLength(actualCm, system: system, decimals: 0) : "not set",
            status: status,
            advice: status == .meets ? okAdvice : shortAdvice)
    }

    private static func minRow(title: String, requiredCm: Double, actualCm: Double,
                               system: UnitSystem, shortAdvice: String, okAdvice: String) -> ComplianceRow {
        let status = ratioStatus(actualCm, requiredCm)
        return ComplianceRow(
            title: title,
            requiredText: "≥ " + Units.smallLength(requiredCm, system: system, decimals: 0),
            actualText: actualCm > 0 ? Units.smallLength(actualCm, system: system, decimals: 0) : "not set",
            status: status,
            advice: status == .meets ? okAdvice : shortAdvice)
    }

    private static func countRow(title: String, required: Int, actual: Int, unit: String,
                                 shortAdvice: String, okAdvice: String) -> ComplianceRow {
        let status: ComplianceStatus
        if actual <= 0 { status = .violation }
        else if actual >= required { status = .meets }
        else if Double(actual) >= Double(required) * 0.8 { status = .short }
        else { status = .violation }
        return ComplianceRow(
            title: title,
            requiredText: "\(required) \(unit)",
            actualText: actual > 0 ? "\(actual) \(unit)" : "not set",
            status: status,
            advice: status == .meets ? okAdvice : shortAdvice)
    }
}
