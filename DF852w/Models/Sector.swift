//
//  Sector.swift
//  DF852w
//

import Foundation

struct Sector: Identifiable {
    let id: Int
    let name: String
    let flavorText: String
    let levels: [Mission]

    static let totalSectors = 5
    static let levelsPerSector = 6
    static let totalLevels = totalSectors * levelsPerSector

    static func all(sectorIndex: Int) -> Sector {
        let names = [
            "Void Reach",
            "Nebula Drift",
            "Signal Depths",
            "Null Frontier",
            "Star Forge"
        ]
        let flavors = [
            "Where the lane first fractures.",
            "Dense clouds hide drifting threats.",
            "Glyphs resonate in the deep.",
            "The edge of known space.",
            "Where the lane is reforged."
        ]
        let startLevel = sectorIndex * levelsPerSector
        let missions = (0..<levelsPerSector).map { levelIndex in
            Mission.template(sectorIndex: sectorIndex, levelIndex: levelIndex, globalIndex: startLevel + levelIndex)
        }
        return Sector(id: sectorIndex, name: names[sectorIndex], flavorText: flavors[sectorIndex], levels: missions)
    }

    static func allSectors() -> [Sector] {
        (0..<totalSectors).map { Sector.all(sectorIndex: $0) }
    }
}
