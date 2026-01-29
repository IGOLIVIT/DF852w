//
//  Mission.swift
//  DF852w
//

import Foundation

struct Mission: Identifiable {
    let id: String
    let sectorIndex: Int
    let levelIndex: Int
    let globalIndex: Int
    let title: String
    let objective: MissionObjective
    let flavorText: String

    static func template(sectorIndex: Int, levelIndex: Int, globalIndex: Int) -> Mission {
        let titles = [
            "First Light", "Lane Stabilizer", "Glyph Run", "Drone Sweep", "Pairing Test", "Sector Seal"
        ]
        let objectives: [MissionObjective] = [
            .survive(seconds: 25),
            .defeatDrones(count: 5),
            .collectGlyphs(count: 4),
            .completePairings(count: 1),
            .survive(seconds: 35),
            .defeatDrones(count: 8),
            .collectGlyphs(count: 6),
            .completePairings(count: 2),
            .survive(seconds: 45),
            .defeatDrones(count: 12),
            .collectGlyphs(count: 8),
            .completePairings(count: 2),
            .survive(seconds: 50),
            .defeatDrones(count: 15),
            .collectGlyphs(count: 10),
            .completePairings(count: 3),
            .survive(seconds: 60),
            .defeatDrones(count: 18),
            .collectGlyphs(count: 12),
            .completePairings(count: 3),
            .survive(seconds: 70),
            .defeatDrones(count: 22),
            .collectGlyphs(count: 14),
            .completePairings(count: 4),
            .survive(seconds: 80),
            .defeatDrones(count: 26),
            .collectGlyphs(count: 16),
            .completePairings(count: 4),
            .survive(seconds: 90),
            .defeatDrones(count: 30)
        ]
        let flavors = [
            "Stabilize the first segment.",
            "Clear the lane of interference.",
            "Gather signal fragments.",
            "Remove hostile echoes.",
            "Align the glyph pairs.",
            "Seal the sector gate."
        ]
        let obj = objectives[globalIndex % objectives.count]
        return Mission(
            id: "s\(sectorIndex)_l\(levelIndex)",
            sectorIndex: sectorIndex,
            levelIndex: levelIndex,
            globalIndex: globalIndex,
            title: titles[levelIndex],
            objective: obj,
            flavorText: flavors[levelIndex]
        )
    }

    var objectiveDescription: String {
        objective.displayDescription
    }
}

enum MissionObjective: Codable, Equatable {
    case survive(seconds: Int)
    case defeatDrones(count: Int)
    case collectGlyphs(count: Int)
    case completePairings(count: Int)

    var displayDescription: String {
        switch self {
        case .survive(let seconds): return "Survive \(seconds) seconds"
        case .defeatDrones(let count): return "Defeat \(count) drones"
        case .collectGlyphs(let count): return "Collect \(count) glyphs"
        case .completePairings(let count): return "Complete \(count) Signal Pairing panel(s)"
        }
    }
}
