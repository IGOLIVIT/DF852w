//
//  RootView.swift
//  DF852w
//

import SwiftUI

struct RootView: View {
    @StateObject private var appState = AppStateViewModel()
    @StateObject private var missionsVM = MissionsViewModel()
    @StateObject private var perksVM = PerksViewModel()
    @State private var showMissions = false
    @State private var showPerks = false
    @State private var showHowToPlay = false
    @State private var showSettings = false
    @State private var showMissionBriefFromHome = false
    @State private var missionBriefMissionFromHome: Mission?
    @State private var gameMission: Mission?
    @State private var gameDifficulty: Difficulty = .focused

    var body: some View {
        Group {
            if !appState.hasCompletedOnboarding {
                OnboardingView(onComplete: {
                    appState.markOnboardingComplete()
                })
            } else {
                NavigationView {
                    ZStack {
                        HomeView(
                            appState: appState,
                            onMissions: { showMissions = true },
                            onPerks: { showPerks = true },
                            onHowToPlay: { showHowToPlay = true },
                            onSettings: { showSettings = true },
                            onMissionBrief: { mission in
                                missionBriefMissionFromHome = mission
                                gameDifficulty = appState.selectedDifficulty
                                showMissionBriefFromHome = true
                            },
                            onPractice: {
                                let sector = Sector.all(sectorIndex: 0)
                                missionBriefMissionFromHome = sector.levels[0]
                                gameDifficulty = appState.selectedDifficulty
                                showMissionBriefFromHome = true
                            }
                        )
                        navigationLinks
                    }
                }
                .navigationViewStyle(.stack)
                .fullScreenCover(item: $gameMission) { mission in
                    GameWrapperView(
                        mission: mission,
                        difficulty: gameDifficulty,
                        appState: appState,
                        onDismiss: {
                            gameMission = nil
                        }
                    )
                }
            }
        }
        .environmentObject(appState)
    }

    @ViewBuilder
    private var navigationLinks: some View {
        Group {
            NavigationLink(
                destination: MissionsView(
                    appState: appState,
                    missionsVM: missionsVM,
                    onStartMission: { mission, difficulty in
                        gameMission = mission
                        gameDifficulty = difficulty
                        showMissions = false
                    },
                    onBack: { showMissions = false }
                ),
                isActive: $showMissions
            ) { EmptyView() }
            NavigationLink(
                destination: PerksView(appState: appState, perksVM: perksVM, onBack: { showPerks = false }),
                isActive: $showPerks
            ) { EmptyView() }
            NavigationLink(
                destination: HowToPlayView(onBack: { showHowToPlay = false }),
                isActive: $showHowToPlay
            ) { EmptyView() }
            NavigationLink(
                destination: SettingsView(appState: appState, onBack: { showSettings = false }),
                isActive: $showSettings
            ) { EmptyView() }
            if let mission = missionBriefMissionFromHome {
                NavigationLink(
                    destination: MissionBriefView(
                        mission: mission,
                        difficulty: $gameDifficulty,
                        appState: appState,
                        onStart: {
                            gameMission = mission
                            showMissionBriefFromHome = false
                            missionBriefMissionFromHome = nil
                        },
                        onBack: {
                            showMissionBriefFromHome = false
                            missionBriefMissionFromHome = nil
                        }
                    ),
                    isActive: $showMissionBriefFromHome
                ) { EmptyView() }
            }
        }
        .frame(width: 0, height: 0)
        .hidden()
    }
}
