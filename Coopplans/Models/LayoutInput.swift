//
//  LayoutInput.swift
//  Coopplans
//
//  The user's actual planned/built dimensions. Stored in metric base units.
//

import Foundation

struct LayoutInput: Codable, Equatable {
    // Coop box (metres)
    var coopWidth: Double = 2.0
    var coopLength: Double = 2.5
    var coopHeight: Double = 2.0

    // Run (metres)
    var runWidth: Double = 3.0
    var runLength: Double = 4.0

    // Fittings
    var roostLength: Double = 120     // cm of perch installed
    var nestBoxes: Int = 2
    var ventArea: Double = 0.4        // m² of vent opening
    var feeders: Int = 1
    var waterers: Int = 1

    // Fence (cm)
    var fenceHeight: Double = 150
    var fenceBury: Double = 20

    var coopArea: Double { coopWidth * coopLength }
    var runArea: Double { runWidth * runLength }
    var coopVolume: Double { coopWidth * coopLength * coopHeight }
}
