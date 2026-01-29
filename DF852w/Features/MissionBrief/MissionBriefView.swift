//
//  MissionBriefView.swift
//  DF852w
//

import SwiftUI

struct MissionBriefView: View {
    let mission: Mission
    @Binding var difficulty: Difficulty
    @ObservedObject var appState: AppStateViewModel
    let onStart: () -> Void
    let onBack: () -> Void

    var body: some View {
        ZStack {
            StarLaneBackground(variant: 3)
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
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
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                    Text(mission.title)
                        .font(.title.weight(.semibold))
                        .foregroundColor(Theme.textPrimary)
                        .padding(.horizontal, Theme.Spacing.lg)
                    Text(mission.flavorText)
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                        .padding(.horizontal, Theme.Spacing.lg)
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Objective")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(Theme.textSecondary)
                        Text(mission.objectiveDescription)
                            .font(.body)
                            .foregroundColor(Theme.textPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Theme.Spacing.lg)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
                    .padding(.horizontal, Theme.Spacing.lg)
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Difficulty")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(Theme.textSecondary)
                        HStack(spacing: Theme.Spacing.sm) {
                            ForEach(Difficulty.allCases) { d in
                                Button(action: {
                                    Haptics.light()
                                    difficulty = d
                                    appState.selectedDifficulty = d
                                }) {
                                    Text(d.displayName)
                                        .font(.caption.weight(.medium))
                                        .foregroundColor(difficulty == d ? .white : Theme.textSecondary)
                                        .padding(.horizontal, Theme.Spacing.md)
                                        .padding(.vertical, Theme.Spacing.sm)
                                        .background(difficulty == d ? Theme.accentPulse : Theme.surfaceCard2)
                                        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.sm))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Theme.Spacing.lg)
                    .background(Theme.surfaceCard)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
                    .padding(.horizontal, Theme.Spacing.lg)
                    if !appState.activePerkIds.isEmpty {
                        Text("Active perks: \(appState.activePerkIds.count)/2")
                            .font(.caption)
                            .foregroundColor(Theme.textSecondary)
                            .padding(.horizontal, Theme.Spacing.lg)
                    }
                    PrimaryButton(title: "Start Mission", action: onStart)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .padding(.top, Theme.Spacing.md)
                }
                .padding(.bottom, Theme.Spacing.xl + 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
    }
}
