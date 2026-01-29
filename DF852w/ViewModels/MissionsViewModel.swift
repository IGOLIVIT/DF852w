//
//  MissionsViewModel.swift
//  DF852w
//

import Combine
import SwiftUI

final class MissionsViewModel: ObservableObject {
    @Published var selectedSectorIndex: Int = 0
    @Published var selectedMission: Mission?

    var sectors: [Sector] { Sector.allSectors() }
    var currentSector: Sector { sectors[selectedSectorIndex] }

    func mission(for sectorIndex: Int, levelIndex: Int) -> Mission? {
        guard sectorIndex >= 0, sectorIndex < Sector.totalSectors,
              levelIndex >= 0, levelIndex < Sector.levelsPerSector else { return nil }
        return sectors[sectorIndex].levels[levelIndex]
    }

    func selectMission(_ mission: Mission?) {
        selectedMission = mission
    }
}
