//
//  AppStateViewModel.swift
//  DF852w
//

import Combine
import SwiftUI

final class AppStateViewModel: ObservableObject {
    @Published private(set) var saveData: SaveData
    private let progressService = ProgressService.shared

    init() {
        self.saveData = progressService.load()
    }

    var hasCompletedOnboarding: Bool {
        saveData.hasCompletedOnboarding
    }

    var unlockedLevelIndex: Int {
        get { saveData.unlockedLevelIndex }
        set {
            saveData.unlockedLevelIndex = newValue
            persist()
        }
    }

    var selectedDifficulty: Difficulty {
        get { saveData.selectedDifficulty }
        set {
            saveData.selectedDifficulty = newValue
            persist()
        }
    }

    var activePerkIds: [String] {
        get { saveData.activePerkIds }
        set {
            saveData.activePerkIds = Array(newValue.prefix(2))
            persist()
        }
    }

    var glyphShards: Int { saveData.glyphShards }
    var blueprintFragments: Int { saveData.blueprintFragments }
    var sectorMarks: [Int] { saveData.sectorMarks }
    var stats: Stats { saveData.stats }

    func markOnboardingComplete() {
        saveData.markOnboardingComplete()
        persist()
    }

    func unlockNextLevelIfNeeded(completedLevelIndex: Int) {
        saveData.unlockNextLevelIfNeeded(completedLevelIndex: completedLevelIndex)
        persist()
    }

    func addRewards(glyphShards: Int = 0, blueprintFragments: Int = 0, sectorMark: Int? = nil) {
        saveData.addRewards(glyphShards: glyphShards, blueprintFragments: blueprintFragments, sectorMark: sectorMark)
        persist()
    }

    func unlockPerk(id: String) {
        guard !saveData.unlockedPerkIds.contains(id),
              let perk = Perk.by(id: id),
              saveData.blueprintFragments >= perk.unlockCost else { return }
        var updated = saveData
        updated.blueprintFragments -= perk.unlockCost
        updated.unlockedPerkIds.append(id)
        saveData = updated
        persist()
    }

    func setActivePerks(_ ids: [String]) {
        saveData.activePerkIds = Array(ids.prefix(2))
        persist()
    }

    func recordMissionComplete(globalIndex: Int, glyphShards: Int, blueprintFragments: Int, sectorIndex: Int) {
        saveData.unlockNextLevelIfNeeded(completedLevelIndex: globalIndex)
        saveData.addRewards(glyphShards: glyphShards, blueprintFragments: blueprintFragments, sectorMark: sectorIndex)
        saveData.stats.missionsCompleted += 1
        saveData.stats.currentStreak += 1
        if saveData.stats.currentStreak > saveData.stats.bestStreak {
            saveData.stats.bestStreak = saveData.stats.currentStreak
        }
        persist()
    }

    func recordRunEnd(dronesDefeated: Int, glyphsCollected: Int, pairingPanelsCompleted: Int, success: Bool) {
        saveData.stats.totalRuns += 1
        saveData.stats.dronesDefeated += dronesDefeated
        saveData.stats.glyphsCollected += glyphsCollected
        saveData.stats.pairingPanelsCompleted += pairingPanelsCompleted
        if !success {
            saveData.stats.currentStreak = 0
        }
        persist()
    }

    func resetProgress() {
        saveData.reset()
        persist()
    }

    func isPerkUnlocked(id: String) -> Bool {
        saveData.isPerkUnlocked(id: id)
    }

    func isLevelUnlocked(globalIndex: Int) -> Bool {
        saveData.isLevelUnlocked(globalIndex: globalIndex)
    }

    func refresh() {
        saveData = progressService.load()
    }

    private func persist() {
        progressService.save(saveData)
    }
}
