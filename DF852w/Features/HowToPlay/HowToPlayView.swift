//
//  HowToPlayView.swift
//  DF852w
//

import SwiftUI

struct HowToPlayView: View {
    let onBack: () -> Void

    var body: some View {
        ZStack {
            StarLaneBackground(variant: 2)
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    HStack {
                        Button(action: {
                            Haptics.light()
                            onBack()
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.headline)
                                .foregroundColor(Theme.textPrimary)
                        }
                        Spacer()
                        Text("How to Play")
                            .font(.title2.weight(.semibold))
                            .foregroundColor(Theme.textPrimary)
                        Spacer()
                        Color.clear.frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                    section(
                        title: "Your Craft",
                        content: "You pilot a small sentient craft through a fractured star-lane. Repair the lane by collecting Signal Glyphs and deflecting Null Drones.",
                        icon: "airplane"
                    )
                    section(
                        title: "Dodge",
                        content: "Swipe or tap left and right to move across lanes. Avoid obstacles and stay in the flow. The star-lane has multiple lanes—choose the clear path.",
                        icon: "arrow.left.arrow.right"
                    )
                    section(
                        title: "Pulse",
                        content: "Tap the Pulse button to clear nearby drones and gain brief invulnerability. Pulse has a cooldown—use it when drones cluster around you.",
                        icon: "bolt.fill"
                    )
                    section(
                        title: "Signal Pairing",
                        content: "Between waves, a Signal Pairing panel appears. Match pairs of symbols to stabilize the lane. Success grants a temporary shield or slows drones; failure spawns an extra obstacle wave.",
                        icon: "square.grid.2x2.fill"
                    )
                    section(
                        title: "Missions",
                        content: "Each mission has a clear objective: survive a duration, defeat drones, collect glyphs, or complete pairing panels. Complete missions to unlock the next and earn Glyph Shards, Blueprint Fragments, and Sector Marks.",
                        icon: "star.fill"
                    )
                }
                .padding(.bottom, Theme.Spacing.xl + 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
    }

    private func section(title: String, content: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(Theme.accentGlow)
                    .frame(width: 36, height: 36)
                Text(title)
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
            }
            Text(content)
                .font(.subheadline)
                .foregroundColor(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
        .padding(.horizontal, Theme.Spacing.lg)
    }
}
