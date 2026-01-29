//
//  AppRoute.swift
//  DF852w
//

import SwiftUI

enum AppRoute: Hashable {
    case home
    case missions
    case missionBrief(sectorIndex: Int, levelIndex: Int)
    case gameplay(sectorIndex: Int, levelIndex: Int)
    case perks
    case howToPlay
    case settings
}
