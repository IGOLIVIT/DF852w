//
//  MissionsView.swift
//  DF852w
//

import SwiftUI

struct MissionsView: View {
    @ObservedObject var appState: AppStateViewModel
    @ObservedObject var missionsVM: MissionsViewModel
    let onStartMission: (Mission, Difficulty) -> Void
    let onBack: () -> Void

    @State private var selectedMissionForBrief: Mission?
    @State private var showMissionBrief = false
    @State private var briefDifficulty: Difficulty = .focused

    var body: some View {
        ZStack {
            StarLaneBackground(variant: 2)
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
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
                        Text("Sectors")
                            .font(.title2.weight(.semibold))
                            .foregroundColor(Theme.textPrimary)
                        Spacer()
                        Color.clear.frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                    sectorPicker
                    levelGrid
                }
                .padding(.bottom, Theme.Spacing.xl + 24)
            }
            if let mission = selectedMissionForBrief {
                NavigationLink(
                    destination: MissionBriefView(
                        mission: mission,
                        difficulty: $briefDifficulty,
                        appState: appState,
                        onStart: {
                            onStartMission(mission, briefDifficulty)
                            showMissionBrief = false
                            selectedMissionForBrief = nil
                        },
                        onBack: {
                            showMissionBrief = false
                            selectedMissionForBrief = nil
                        }
                    ),
                    isActive: $showMissionBrief
                ) { EmptyView() }
                .frame(width: 0, height: 0)
                .hidden()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
        .onAppear {
            briefDifficulty = appState.selectedDifficulty
        }
    }

    private var sectorPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                ForEach(missionsVM.sectors) { sector in
                    Button(action: {
                        Haptics.light()
                        missionsVM.selectedSectorIndex = sector.id
                    }) {
                        Text(sector.name)
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(missionsVM.selectedSectorIndex == sector.id ? .white : Theme.textSecondary)
                            .padding(.horizontal, Theme.Spacing.md)
                            .padding(.vertical, Theme.Spacing.sm)
                            .background(missionsVM.selectedSectorIndex == sector.id ? Theme.accentGlow : Theme.surfaceCard)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }

    private var levelGrid: some View {
        let sector = missionsVM.currentSector
        return LazyVGrid(columns: [
            GridItem(.flexible(), spacing: Theme.Spacing.md),
            GridItem(.flexible(), spacing: Theme.Spacing.md),
            GridItem(.flexible(), spacing: Theme.Spacing.md)
        ], spacing: Theme.Spacing.md) {
            ForEach(Array(sector.levels.enumerated()), id: \.element.id) { index, mission in
                levelCell(mission: mission)
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
    }

    private func levelCell(mission: Mission) -> some View {
        let unlocked = appState.isLevelUnlocked(globalIndex: mission.globalIndex)
        return Button(action: {
            Haptics.light()
            if unlocked {
                selectedMissionForBrief = mission
                showMissionBrief = true
            }
        }) {
            VStack(spacing: Theme.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(unlocked ? Theme.accentGlow.opacity(0.3) : Theme.surfaceCard2)
                        .frame(width: 44, height: 44)
                    if unlocked {
                        Text("\(mission.levelIndex + 1)")
                            .font(.headline)
                            .foregroundColor(Theme.textPrimary)
                    } else {
                        Image(systemName: "lock.fill")
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                Text(mission.title)
                    .font(.caption)
                    .foregroundColor(unlocked ? Theme.textPrimary : Theme.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(Theme.Spacing.md)
            .background(Theme.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
    }
}
