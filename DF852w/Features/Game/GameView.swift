//
//  GameView.swift
//  DF852w
//

import SwiftUI

struct GameView: View {
    let mission: Mission
    let difficulty: Difficulty
    @ObservedObject var appState: AppStateViewModel
    let onDismiss: () -> Void

    @StateObject private var gameVM: GameViewModel

    init(mission: Mission, difficulty: Difficulty, appState: AppStateViewModel, onDismiss: @escaping () -> Void) {
        self.mission = mission
        self.difficulty = difficulty
        self.appState = appState
        self.onDismiss = onDismiss
        _gameVM = StateObject(wrappedValue: GameViewModel(mission: mission, difficulty: difficulty))
    }

    var body: some View {
        ZStack {
            StarLaneBackground(variant: 0)
            gameArea
            if gameVM.isPairingOverlayVisible {
                PairingOverlayView(
                    cards: gameVM.pairingCards,
                    timerRemaining: gameVM.pairingTimerRemaining,
                    isFlippingBack: gameVM.pairingIsFlippingBack,
                    onSelect: { gameVM.selectPairingCard($0) },
                    onFail: { gameVM.failPairing() }
                )
            }
            if gameVM.isPaused {
                PauseOverlayView(
                    onResume: { gameVM.resume() },
                    onExit: {
                        gameVM.resume()
                        recordResults()
                        onDismiss()
                    }
                )
            }
            if gameVM.isGameOver {
                ResultsView(
                    didWin: gameVM.didWin,
                    glyphShards: gameVM.didWin ? 1 + mission.globalIndex / 5 : 0,
                    blueprintFragments: gameVM.didWin ? (mission.levelIndex == 5 ? 2 : 1) : 0,
                    sectorMark: gameVM.didWin && mission.levelIndex == 5 ? mission.sectorIndex : nil,
                    onNextMission: {
                        recordResults()
                        onDismiss()
                    },
                    onRetry: {
                        recordResults()
                        gameVM.start()
                    },
                    onBackToHub: {
                        recordResults()
                        onDismiss()
                    }
                )
            }
        }
        .onAppear {
            gameVM.start()
        }
        .onDisappear {
            gameVM.stop()
        }
    }

    private var gameArea: some View {
        GeometryReader { outer in
            VStack(spacing: 0) {
                HStack {
                    HStack(spacing: Theme.Spacing.sm) {
                        ForEach(0..<gameVM.maxHealth, id: \.self) { i in
                            Image(systemName: i < gameVM.health ? "heart.fill" : "heart")
                                .foregroundColor(i < gameVM.health ? Theme.danger : Theme.textSecondary)
                                .font(.caption)
                        }
                        if gameVM.hasShield {
                            Image(systemName: "shield.fill")
                                .foregroundColor(Theme.accentGlow)
                                .font(.caption)
                        }
                    }
                    Spacer()
                    Text("\(Int(gameVM.elapsedTime))s")
                        .font(.caption.monospacedDigit())
                        .foregroundColor(Theme.textSecondary)
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Glyphs: \(gameVM.glyphsCollected)")
                            .font(.caption)
                            .foregroundColor(Theme.textSecondary)
                        Text("Drones: \(gameVM.dronesDefeated)")
                            .font(.caption)
                            .foregroundColor(Theme.textSecondary)
                    }
                    Button(action: { gameVM.pause() }) {
                        Image(systemName: "pause.circle.fill")
                            .font(.title2)
                            .foregroundColor(Theme.textPrimary)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.top, Theme.Spacing.md)
                lanesView
                    .frame(height: max(200, outer.size.height - 160))
                pulseButton
                    .padding(.vertical, Theme.Spacing.lg)
                    .padding(.bottom, Theme.Spacing.xl + 24)
            }
        }
    }

    private var lanesView: some View {
        GeometryReader { geo in
            let laneWidth = geo.size.width / CGFloat(gameVM.laneCount)
            ZStack(alignment: .top) {
                ForEach(0..<gameVM.laneCount, id: \.self) { lane in
                    Rectangle()
                        .fill(Theme.dividerSoft.opacity(0.5))
                        .frame(width: 1)
                        .offset(x: laneWidth * CGFloat(lane) + laneWidth / 2 - 0.5)
                }
                ForEach(gameVM.entities) { entity in
                    entityView(entity: entity, laneWidth: laneWidth, height: geo.size.height)
                }
                ForEach(gameVM.shotVisuals) { shot in
                    shotView(shot: shot, laneWidth: laneWidth, height: geo.size.height)
                }
                playerView(laneWidth: laneWidth, height: geo.size.height)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onEnded { value in
                        if abs(value.translation.width) < 20 {
                            let rawLane = Int(value.startLocation.x / laneWidth)
                            let lane = min(gameVM.laneCount - 1, max(0, rawLane))
                            if lane < gameVM.playerLane {
                                gameVM.moveLeft()
                            } else if lane > gameVM.playerLane {
                                gameVM.moveRight()
                            }
                        } else {
                            if value.translation.width < -30 {
                                gameVM.moveLeft()
                            } else if value.translation.width > 30 {
                                gameVM.moveRight()
                            }
                        }
                    }
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, Theme.Spacing.lg)
    }

    private func entityView(entity: GameEntity, laneWidth: CGFloat, height: CGFloat) -> some View {
        let x = laneWidth * CGFloat(entity.lane) + laneWidth / 2
        let y = height * CGFloat(entity.progress)
        let icon: String
        let color: Color
        if entity.isObstacle {
            icon = "cube.fill"
            color = Theme.textSecondary
        } else if entity.isDrone {
            icon = "antenna.radiowaves.left.and.right"
            color = Theme.danger
        } else {
            icon = "sparkle"
            color = Theme.accentGlow
        }
        return Image(systemName: icon)
            .font(.system(size: 24))
            .foregroundColor(color)
            .position(x: x, y: y)
    }

    private func shotView(shot: ShotVisual, laneWidth: CGFloat, height: CGFloat) -> some View {
        let playerY = height - 32
        let fromX = laneWidth * CGFloat(shot.fromLane) + laneWidth / 2
        let toX = laneWidth * CGFloat(shot.toLane) + laneWidth / 2
        func position(for p: CGFloat) -> CGPoint {
            let x = fromX + (toX - fromX) * p
            let y = playerY * (1 - p)
            return CGPoint(x: x, y: y)
        }
        return ZStack {
            ForEach([0.2, 0.4, 0.6], id: \.self) { offset in
                let p = CGFloat(shot.progress) - offset
                if p > 0 {
                    Circle()
                        .fill(Theme.accentGlow.opacity(0.3 - Double(offset) * 0.08))
                        .frame(width: 18, height: 18)
                        .position(position(for: p))
                }
            }
            Circle()
                .fill(Theme.accentGlow)
                .frame(width: 22, height: 22)
                .overlay(Circle().stroke(Theme.textPrimary, lineWidth: 2))
                .position(position(for: CGFloat(shot.progress)))
        }
    }

    private func playerView(laneWidth: CGFloat, height: CGFloat) -> some View {
        let x = laneWidth * CGFloat(gameVM.playerLane) + laneWidth / 2
        let y = height - 32
        return NyxKiteSilhouette(size: 44, glow: false)
            .position(x: x, y: y)
    }

    private var pulseButton: some View {
        ZStack {
            Circle()
                .stroke(Theme.dividerSoft, lineWidth: 4)
                .frame(width: 72, height: 72)
            Circle()
                .trim(from: 0, to: gameVM.pulseCooldownProgress)
                .stroke(Theme.accentPulse, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .frame(width: 72, height: 72)
                .rotationEffect(.degrees(-90))
            Text("Pulse")
                .font(.caption.weight(.semibold))
                .foregroundColor(gameVM.isPulseReady ? Theme.textPrimary : Theme.textSecondary)
        }
        .contentShape(Circle())
        .frame(width: 88, height: 88)
        .onTapGesture {
            guard gameVM.isPulseReady else { return }
            Haptics.medium()
            gameVM.triggerPulse()
        }
    }

    private func recordResults() {
        appState.recordRunEnd(
            dronesDefeated: gameVM.dronesDefeated,
            glyphsCollected: gameVM.glyphsCollected,
            pairingPanelsCompleted: gameVM.pairingPanelsCompleted,
            success: gameVM.didWin
        )
        if gameVM.didWin {
            appState.recordMissionComplete(
                globalIndex: mission.globalIndex,
                glyphShards: 1 + mission.globalIndex / 5,
                blueprintFragments: mission.levelIndex == 5 ? 2 : 1,
                sectorIndex: mission.sectorIndex
            )
        }
    }
}
