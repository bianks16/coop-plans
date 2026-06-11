//
//  Units.swift
//  Coopplans
//
//  All model values are stored in metric base units (metres, square metres,
//  centimetres, cubic metres). This helper converts/formats them for display
//  and provides Binding factories for text fields that edit metric values in
//  the user's chosen unit system.
//

import SwiftUI

enum Units {
    // Conversion constants
    static let ftPerM = 3.280839895
    static let ft2PerM2 = 10.76391042
    static let ft3PerM3 = 35.31466672
    static let inPerCm = 0.3937007874

    // MARK: Formatting

    static func length(_ metres: Double, system: UnitSystem, decimals: Int = 2) -> String {
        switch system {
        case .metric:   return number(metres, decimals) + " m"
        case .imperial: return number(metres * ftPerM, decimals) + " ft"
        }
    }

    static func smallLength(_ cm: Double, system: UnitSystem, decimals: Int = 1) -> String {
        switch system {
        case .metric:   return number(cm, decimals) + " cm"
        case .imperial: return number(cm * inPerCm, decimals) + " in"
        }
    }

    static func area(_ m2: Double, system: UnitSystem, decimals: Int = 2) -> String {
        switch system {
        case .metric:   return number(m2, decimals) + " m²"
        case .imperial: return number(m2 * ft2PerM2, decimals) + " ft²"
        }
    }

    static func volume(_ m3: Double, system: UnitSystem, decimals: Int = 2) -> String {
        switch system {
        case .metric:   return number(m3, decimals) + " m³"
        case .imperial: return number(m3 * ft3PerM3, decimals) + " ft³"
        }
    }

    static func lengthUnit(_ system: UnitSystem) -> String { system == .metric ? "m" : "ft" }
    static func smallUnit(_ system: UnitSystem) -> String { system == .metric ? "cm" : "in" }
    static func areaUnit(_ system: UnitSystem) -> String { system == .metric ? "m²" : "ft²" }
    static func volumeUnit(_ system: UnitSystem) -> String { system == .metric ? "m³" : "ft³" }

    static func number(_ value: Double, _ decimals: Int) -> String {
        if value.isNaN || value.isInfinite { return "—" }
        return String(format: "%.\(decimals)f", value)
    }

    // MARK: Display <-> metric conversions

    static func metresToDisplay(_ metres: Double, _ system: UnitSystem) -> Double {
        system == .metric ? metres : metres * ftPerM
    }
    static func displayToMetres(_ value: Double, _ system: UnitSystem) -> Double {
        system == .metric ? value : value / ftPerM
    }
    static func cmToDisplay(_ cm: Double, _ system: UnitSystem) -> Double {
        system == .metric ? cm : cm * inPerCm
    }
    static func displayToCm(_ value: Double, _ system: UnitSystem) -> Double {
        system == .metric ? value : value / inPerCm
    }
    static func m2ToDisplay(_ m2: Double, _ system: UnitSystem) -> Double {
        system == .metric ? m2 : m2 * ft2PerM2
    }
}
