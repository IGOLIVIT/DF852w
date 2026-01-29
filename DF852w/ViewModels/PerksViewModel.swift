//
//  PerksViewModel.swift
//  DF852w
//

import Combine
import SwiftUI

final class PerksViewModel: ObservableObject {
    @Published var activePerkIds: [String] = []

    var allPerks: [Perk] { Perk.all }
    var maxActivePerks: Int { 2 }

    func bind(appState: AppStateViewModel) {
        activePerkIds = appState.activePerkIds
    }

    func isUnlocked(perkId: String, appState: AppStateViewModel) -> Bool {
        appState.isPerkUnlocked(id: perkId)
    }

    func canUnlock(perkId: String, appState: AppStateViewModel) -> Bool {
        guard let perk = Perk.by(id: perkId) else { return false }
        return !appState.isPerkUnlocked(id: perkId) && appState.blueprintFragments >= perk.unlockCost
    }

    func toggleActive(perkId: String, appState: AppStateViewModel) {
        guard appState.isPerkUnlocked(id: perkId) else { return }
        var next = activePerkIds
        if next.contains(perkId) {
            next.removeAll { $0 == perkId }
        } else if next.count < maxActivePerks {
            next.append(perkId)
        } else {
            next.removeFirst()
            next.append(perkId)
        }
        activePerkIds = next
        appState.setActivePerks(next)
    }

    func unlock(perkId: String, appState: AppStateViewModel) {
        appState.unlockPerk(id: perkId)
        if activePerkIds.count < maxActivePerks {
            activePerkIds.append(perkId)
            appState.setActivePerks(activePerkIds)
        }
    }
}
