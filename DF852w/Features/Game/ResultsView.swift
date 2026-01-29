//
//  ResultsView.swift
//  DF852w
//

import SwiftUI

struct ResultsView: View {
    let didWin: Bool
    let glyphShards: Int
    let blueprintFragments: Int
    let sectorMark: Int?
    let onNextMission: () -> Void
    let onRetry: () -> Void
    let onBackToHub: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.85)
                .ignoresSafeArea()
            VStack(spacing: Theme.Spacing.xl) {
                Text(didWin ? "Mission Complete" : "Mission Failed")
                    .font(.title.weight(.semibold))
                    .foregroundColor(didWin ? Theme.success : Theme.danger)
                if didWin {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        if glyphShards > 0 {
                            rewardRow("Glyph Shards", value: glyphShards)
                        }
                        if blueprintFragments > 0 {
                            rewardRow("Blueprint Fragments", value: blueprintFragments)
                        }
                        if sectorMark != nil {
                            HStack {
                                Text("Sector Mark")
                                    .foregroundColor(Theme.textSecondary)
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Theme.accentGlow)
                            }
                        }
                    }
                    .padding(Theme.Spacing.lg)
                    .frame(maxWidth: .infinity)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
                }
                VStack(spacing: Theme.Spacing.md) {
                    if didWin {
                        PrimaryButton(title: "Next Mission", action: onNextMission)
                    }
                    PrimaryButton(title: didWin ? "Retry" : "Retry", action: onRetry, style: didWin ? .secondary : .accent)
                    PrimaryButton(title: "Back to Hub", action: onBackToHub, style: .secondary)
                }
            }
            .padding(Theme.Spacing.xl)
        }
    }

    private func rewardRow(_ label: String, value: Int) -> some View {
        HStack {
            Text(label)
                .foregroundColor(Theme.textSecondary)
            Spacer()
            Text("+\(value)")
                .foregroundColor(Theme.accentGlow)
        }
    }
}
