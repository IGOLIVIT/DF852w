//
//  SaveData.swift
//  DF852w
//

import Foundation

struct SaveData: Codable {
    var hasCompletedOnboarding: Bool
    var unlockedLevelIndex: Int
    var selectedDifficulty: Difficulty
    var activePerkIds: [String]
    var unlockedPerkIds: [String]
    var glyphShards: Int
    var blueprintFragments: Int
    var sectorMarks: [Int]
    var stats: Stats

    static let `default` = SaveData(
        hasCompletedOnboarding: false,
        unlockedLevelIndex: 0,
        selectedDifficulty: .focused,
        activePerkIds: [],
        unlockedPerkIds: [],
        glyphShards: 0,
        blueprintFragments: 2,
        sectorMarks: [],
        stats: .empty
    )
}

extension SaveData {
    mutating func markOnboardingComplete() {
        hasCompletedOnboarding = true
    }

    mutating func unlockNextLevelIfNeeded(completedLevelIndex: Int) {
        if completedLevelIndex >= unlockedLevelIndex {
            unlockedLevelIndex = min(completedLevelIndex + 1, Sector.totalLevels - 1)
        }
    }

    mutating func addRewards(glyphShards: Int = 0, blueprintFragments: Int = 0, sectorMark: Int? = nil) {
        self.glyphShards += glyphShards
        self.blueprintFragments += blueprintFragments
        if let s = sectorMark, !sectorMarks.contains(s) {
            sectorMarks.append(s)
            sectorMarks.sort()
        }
    }

    mutating func reset() {
        self = .default
    }
}

extension SaveData {
    func isPerkUnlocked(id: String) -> Bool {
        unlockedPerkIds.contains(id)
    }

    func isLevelUnlocked(globalIndex: Int) -> Bool {
        globalIndex <= unlockedLevelIndex
    }
}
