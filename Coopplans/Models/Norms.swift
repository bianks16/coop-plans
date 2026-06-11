//
//  Norms.swift
//  Coopplans
//
//  The heart of the app: per-bird normative data. All values are stored in
//  metric base units. These are approximate, widely-used backyard guidelines —
//  see the in-app disclaimer.
//

import Foundation

struct BirdNorms {
    var coopAreaPerBird: Double      // m² of indoor floor per bird
    var runAreaPerBird: Double       // m² of fenced run per bird
    var roostLengthPerBird: Double   // cm of perch per bird (0 = species does not roost on bars)
    var birdsPerNestBox: Int         // 1 nest box per N birds (0 = ground nesting, no boxes)
    var feederLengthPerBird: Double  // cm of linear feeder space per bird
    var birdsPerFeeder: Int          // birds served by one feeder station
    var birdsPerWaterer: Int         // birds served by one waterer station
    var baseVentRatio: Double        // vent opening area as fraction of floor area (temperate)
    var cfmPerBird: Double           // baseline continuous airflow per bird (temperate)
    var nestBoxSize: (w: Double, d: Double, h: Double)  // cm
    var roostHeight: Double          // cm — recommended perch height off the floor
    var roostBarSpacing: Double      // cm — clear gap between parallel perches
    var fenceHeight: Double          // cm — recommended run fence height
    var fenceBury: Double            // cm — recommended buried/apron depth against diggers
    var beddingDepth: Double         // cm — recommended litter depth (temperate)

    static func forType(_ type: BirdType) -> BirdNorms {
        switch type {
        case .chickens:
            return BirdNorms(
                coopAreaPerBird: 0.37, runAreaPerBird: 0.93,
                roostLengthPerBird: 20, birdsPerNestBox: 4,
                feederLengthPerBird: 10, birdsPerFeeder: 10, birdsPerWaterer: 6,
                baseVentRatio: 0.10, cfmPerBird: 3,
                nestBoxSize: (30, 30, 30), roostHeight: 60, roostBarSpacing: 35,
                fenceHeight: 180, fenceBury: 30, beddingDepth: 10)
        case .ducks:
            return BirdNorms(
                coopAreaPerBird: 0.40, runAreaPerBird: 1.40,
                roostLengthPerBird: 0, birdsPerNestBox: 3,
                feederLengthPerBird: 12, birdsPerFeeder: 8, birdsPerWaterer: 4,
                baseVentRatio: 0.12, cfmPerBird: 4,
                nestBoxSize: (35, 35, 30), roostHeight: 0, roostBarSpacing: 0,
                fenceHeight: 90, fenceBury: 30, beddingDepth: 12)
        case .quail:
            return BirdNorms(
                coopAreaPerBird: 0.093, runAreaPerBird: 0.093,
                roostLengthPerBird: 0, birdsPerNestBox: 0,
                feederLengthPerBird: 2.5, birdsPerFeeder: 20, birdsPerWaterer: 10,
                baseVentRatio: 0.10, cfmPerBird: 0.6,
                nestBoxSize: (0, 0, 0), roostHeight: 0, roostBarSpacing: 0,
                fenceHeight: 60, fenceBury: 15, beddingDepth: 5)
        case .turkeys:
            return BirdNorms(
                coopAreaPerBird: 0.93, runAreaPerBird: 2.30,
                roostLengthPerBird: 38, birdsPerNestBox: 5,
                feederLengthPerBird: 15, birdsPerFeeder: 6, birdsPerWaterer: 5,
                baseVentRatio: 0.12, cfmPerBird: 6,
                nestBoxSize: (60, 60, 60), roostHeight: 45, roostBarSpacing: 60,
                fenceHeight: 180, fenceBury: 30, beddingDepth: 12)
        }
    }
}
