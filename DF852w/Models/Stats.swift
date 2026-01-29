//
//  Stats.swift
//  DF852w
//

import Foundation

struct Stats: Codable {
    var totalRuns: Int
    var missionsCompleted: Int
    var bestStreak: Int
    var currentStreak: Int
    var dronesDefeated: Int
    var glyphsCollected: Int
    var pairingPanelsCompleted: Int

    static let empty = Stats(
        totalRuns: 0,
        missionsCompleted: 0,
        bestStreak: 0,
        currentStreak: 0,
        dronesDefeated: 0,
        glyphsCollected: 0,
        pairingPanelsCompleted: 0
    )
}
