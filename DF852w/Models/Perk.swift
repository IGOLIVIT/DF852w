//
//  Perk.swift
//  DF852w
//

import Foundation

struct Perk: Identifiable {
    let id: String
    let name: String
    let description: String
    let unlockCost: Int
    let iconName: String

    static let all: [Perk] = [
        Perk(
            id: "wider_shield",
            name: "Wider Shield",
            description: "Pulse ability covers a wider area.",
            unlockCost: 3,
            iconName: "shield.lefthalf.filled"
        ),
        Perk(
            id: "shorter_cooldown",
            name: "Shorter Pulse Cooldown",
            description: "Pulse recharges faster.",
            unlockCost: 5,
            iconName: "bolt.fill"
        ),
        Perk(
            id: "magnet_drift",
            name: "Magnet Drift",
            description: "Glyphs are pulled slightly toward your craft.",
            unlockCost: 4,
            iconName: "magnet.fill"
        ),
        Perk(
            id: "extra_health",
            name: "Reinforced Hull",
            description: "Start with one additional hit point.",
            unlockCost: 6,
            iconName: "heart.fill"
        ),
        Perk(
            id: "glyph_boost",
            name: "Signal Amplifier",
            description: "Pairing success grants longer shield buff.",
            unlockCost: 4,
            iconName: "waveform.path.ecg"
        )
    ]

    static func by(id: String) -> Perk? {
        Perk.all.first { $0.id == id }
    }
}
