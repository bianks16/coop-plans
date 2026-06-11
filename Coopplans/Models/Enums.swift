//
//  Enums.swift
//  Coopplans
//
//  Core domain enumerations for the normative coop-planning engine.
//

import SwiftUI

// MARK: - Bird type

enum BirdType: String, CaseIterable, Codable, Identifiable {
    case chickens
    case ducks
    case quail
    case turkeys

    var id: String { rawValue }

    var title: String {
        switch self {
        case .chickens: return "Chickens"
        case .ducks:    return "Ducks"
        case .quail:    return "Quail"
        case .turkeys:  return "Turkeys"
        }
    }

    var icon: String {
        switch self {
        case .chickens: return "bird.fill"
        case .ducks:    return "bird"
        case .quail:    return "leaf.fill"
        case .turkeys:  return "tortoise.fill"
        }
    }

    var blurb: String {
        switch self {
        case .chickens: return "Standard laying hens — most common backyard flock."
        case .ducks:    return "Need extra floor space, more water, and no high roosts."
        case .quail:    return "Tiny footprint, ground nesters, kept in covered pens."
        case .turkeys:  return "Large birds — lots of space, sturdy low roosts."
        }
    }
}

// MARK: - Housing strategy

enum HousingType: String, CaseIterable, Codable, Identifiable {
    case coopOnly
    case coopAndRun
    case freeRange

    var id: String { rawValue }

    var title: String {
        switch self {
        case .coopOnly:   return "Coop only"
        case .coopAndRun: return "Coop + Run"
        case .freeRange:  return "Free-range"
        }
    }

    var icon: String {
        switch self {
        case .coopOnly:   return "house.fill"
        case .coopAndRun: return "square.split.2x1.fill"
        case .freeRange:  return "leaf.arrow.triangle.circlepath"
        }
    }

    var blurb: String {
        switch self {
        case .coopOnly:   return "Enclosed coop only. Birds stay inside — needs the most indoor area."
        case .coopAndRun: return "Coop with an attached fenced run for daytime outdoor space."
        case .freeRange:  return "Secure night coop plus open foraging during the day."
        }
    }

    /// Whether a fenced run area is part of the requirement.
    var includesRun: Bool { self == .coopAndRun }
    var includesForaging: Bool { self == .freeRange }
}

// MARK: - Climate

enum Climate: String, CaseIterable, Codable, Identifiable {
    case hot
    case temperate
    case cold

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hot:       return "Hot"
        case .temperate: return "Temperate"
        case .cold:      return "Cold"
        }
    }

    var icon: String {
        switch self {
        case .hot:       return "sun.max.fill"
        case .temperate: return "cloud.sun.fill"
        case .cold:      return "snowflake"
        }
    }

    var blurb: String {
        switch self {
        case .hot:       return "Maximise airflow and shade. Larger vent openings."
        case .temperate: return "Balanced ventilation and light insulation."
        case .cold:      return "Insulate, keep dry, reduce drafts but still vent moisture."
        }
    }

    /// Multiplier applied to baseline ventilation opening area.
    var ventMultiplier: Double {
        switch self {
        case .hot:       return 1.5
        case .temperate: return 1.0
        case .cold:      return 0.7
        }
    }

    /// Multiplier applied to baseline airflow (CFM) sizing.
    var cfmMultiplier: Double {
        switch self {
        case .hot:       return 1.7
        case .temperate: return 1.0
        case .cold:      return 0.6
        }
    }

    var insulationNote: String {
        switch self {
        case .hot:       return "No insulation needed. Add a shaded, well-vented roof and consider a south-side overhang."
        case .temperate: return "Light insulation is optional. Keep adjustable vents for summer and winter."
        case .cold:      return "Insulate walls and roof. Block low drafts at roost height while keeping high vents open for moisture."
        }
    }
}

// MARK: - Units & currency

enum UnitSystem: String, CaseIterable, Codable, Identifiable {
    case metric
    case imperial

    var id: String { rawValue }
    var title: String { self == .metric ? "Metric (m, m²)" : "Imperial (ft, ft²)" }
    var shortTitle: String { self == .metric ? "Metric" : "Imperial" }
}

enum Currency: String, CaseIterable, Codable, Identifiable {
    case usd, eur, gbp, rub, cad, aud

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .usd, .cad, .aud: return "$"
        case .eur: return "€"
        case .gbp: return "£"
        case .rub: return "₽"
        }
    }
    var code: String { rawValue.uppercased() }
}

// MARK: - Theme

enum ThemeMode: String, CaseIterable, Codable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }
    var title: String {
        switch self {
        case .system: return "System"
        case .light:  return "Light"
        case .dark:   return "Dark"
        }
    }
    var icon: String {
        switch self {
        case .system: return "circle.lefthalf.fill"
        case .light:  return "sun.max.fill"
        case .dark:   return "moon.fill"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light:  return .light
        case .dark:   return .dark
        }
    }
}

// MARK: - Compliance status

enum ComplianceStatus: String, Codable {
    case meets      // соответствует
    case calc       // расчёт / informational
    case short      // маловато
    case violation  // нарушение нормы

    var label: String {
        switch self {
        case .meets:     return "Meets norm"
        case .calc:      return "Calculated"
        case .short:     return "A bit short"
        case .violation: return "Below norm"
        }
    }

    var icon: String {
        switch self {
        case .meets:     return "checkmark.seal.fill"
        case .calc:      return "ruler.fill"
        case .short:     return "exclamationmark.triangle.fill"
        case .violation: return "xmark.octagon.fill"
        }
    }
}

// MARK: - History entry kind

enum HistoryKind: String, Codable, CaseIterable, Identifiable {
    case calculated
    case designed
    case built

    var id: String { rawValue }
    var title: String {
        switch self {
        case .calculated: return "Calculated"
        case .designed:   return "Designed"
        case .built:      return "Built"
        }
    }
    var icon: String {
        switch self {
        case .calculated: return "function"
        case .designed:   return "ruler.fill"
        case .built:      return "hammer.fill"
        }
    }
}
