//
//  Difficulty.swift
//  DF852w
//

import Foundation

enum Difficulty: String, Codable, CaseIterable, Identifiable {
    case calm
    case focused
    case intense

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .calm: return "Calm"
        case .focused: return "Focused"
        case .intense: return "Intense"
        }
    }

    var runnerSpeedMultiplier: Double {
        switch self {
        case .calm: return 0.7
        case .focused: return 1.0
        case .intense: return 1.35
        }
    }

    var droneDensityMultiplier: Double {
        switch self {
        case .calm: return 0.6
        case .focused: return 1.0
        case .intense: return 1.4
        }
    }

    var pairingTimerSeconds: Int {
        switch self {
        case .calm: return 12
        case .focused: return 8
        case .intense: return 5
        }
    }

    var pulseCooldownSeconds: Double {
        switch self {
        case .calm: return 6.0
        case .focused: return 8.0
        case .intense: return 10.0
        }
    }
}
