//
//  HomeView.swift
//  DF852w
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var appState: AppStateViewModel
    let onMissions: () -> Void
    let onPerks: () -> Void
    let onHowToPlay: () -> Void
    let onSettings: () -> Void
    let onMissionBrief: (Mission) -> Void
    let onPractice: () -> Void

    private var currentSector: Sector {
        let index = min(appState.unlockedLevelIndex / Sector.levelsPerSector, Sector.totalSectors - 1)
        return Sector.all(sectorIndex: index)
    }

    private var nextMission: Mission? {
        let idx = appState.unlockedLevelIndex
        guard idx < Sector.totalLevels else { return nil }
        let sectorIndex = idx / Sector.levelsPerSector
        let levelIndex = idx % Sector.levelsPerSector
        return Sector.all(sectorIndex: sectorIndex).levels[levelIndex]
    }

    var body: some View {
        ZStack {
            StarLaneBackground(variant: 0)
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    Spacer().frame(height: Theme.Spacing.lg)
                    NyxKiteSilhouette(size: 72, glow: true)
                    Text("Mission Hub")
                        .font(.title2.weight(.semibold))
                        .foregroundColor(Theme.textPrimary)
                    Text(currentSector.name)
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                    if let next = nextMission {
                        missionCard(next, isNext: true) {
                            onMissionBrief(next)
                        }
                    }
                    PrimaryButton(title: "Practice Run", action: onPractice)
                        .padding(.horizontal, Theme.Spacing.xl)
                    progressSummary
                    buttonGrid
                }
                .padding(.bottom, Theme.Spacing.xl + 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
    }

    private var progressSummary: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Progress")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Theme.textSecondary)
            HStack(spacing: Theme.Spacing.lg) {
                labelValue("Missions", "\(appState.stats.missionsCompleted)/\(Sector.totalLevels)")
                labelValue("Glyph Shards", "\(appState.glyphShards)")
                labelValue("Blueprints", "\(appState.blueprintFragments)")
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
        }
        .padding(.horizontal, Theme.Spacing.xl)
    }

    private func labelValue(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundColor(Theme.textSecondary)
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundColor(Theme.textPrimary)
        }
    }

    private func missionCard(_ mission: Mission, isNext: Bool, action: @escaping () -> Void) -> some View {
        Button(action: {
            Haptics.light()
            action()
        }) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(isNext ? "Next Mission" : "Mission")
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                    Text(mission.title)
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                    Text(mission.objectiveDescription)
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(Theme.accentGlow)
            }
            .padding(Theme.Spacing.lg)
            .background(Theme.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Theme.Spacing.xl)
    }

    private var buttonGrid: some View {
        VStack(spacing: Theme.Spacing.md) {
            PrimaryButton(title: "Missions", action: onMissions)
            PrimaryButton(title: "Perks", action: onPerks)
                .padding(.horizontal, 0)
            PrimaryButton(title: "How to Play", action: onHowToPlay)
                .padding(.horizontal, 0)
            PrimaryButton(title: "Settings", action: onSettings, style: .secondary)
                .padding(.horizontal, 0)
        }
        .padding(.horizontal, Theme.Spacing.xl)
    }
}
