//
//  GameViewModel.swift
//  DF852w
//

import Combine
import SwiftUI

struct GameEntity: Identifiable {
    let id: UUID
    var lane: Int
    var progress: Double
    var isObstacle: Bool
    var isDrone: Bool
    var isGlyph: Bool
    var health: Int
}

struct PairingCard: Identifiable {
    let id: UUID
    let symbolId: Int
    var isRevealed: Bool
    var isMatched: Bool
}

struct ShotVisual: Identifiable {
    let id: UUID
    let fromLane: Int
    let toLane: Int
    var progress: Double
}

final class GameViewModel: ObservableObject {
    @Published var playerLane: Int = 2
    @Published var health: Int = 3
    @Published var maxHealth: Int = 3
    @Published var hasShield: Bool = false
    @Published var glyphsCollected: Int = 0
    @Published var dronesDefeated: Int = 0
    @Published var pairingPanelsCompleted: Int = 0
    @Published var elapsedTime: Double = 0
    @Published var isPulseReady: Bool = true
    @Published var pulseCooldownProgress: Double = 1.0
    @Published var entities: [GameEntity] = []
    @Published var isPairingOverlayVisible: Bool = false
    @Published var pairingCards: [PairingCard] = []
    @Published var pairingFirstSelection: UUID?
    @Published var pairingTimerRemaining: Double = 0
    @Published var isGameOver: Bool = false
    @Published var didWin: Bool = false
    @Published var pairingSuccess: Bool = false
    @Published var shotVisuals: [ShotVisual] = []
    @Published var isPaused: Bool = false
    @Published var pairingIsFlippingBack: Bool = false

    let mission: Mission
    let difficulty: Difficulty
    let laneCount: Int = 5
    private var gameTimer: Timer?
    private var pulseCooldownTimer: Timer?
    private var pairingCooldownTimer: Timer?
    private let levelSeed: Int
    private var spawnAccumulator: Double = 0
    private var fireAccumulator: Double = 0
    private let fireInterval: Double = 0.25
    private var nextPairingAt: Double = 12
    private let pairingInterval: Double = 18
    private var shieldEndTime: Double = 0
    private let pulseInvulnDuration: Double = 1.5
    private var spawnCount: Int = 0

    var objective: MissionObjective { mission.objective }
    var requiredSurviveSeconds: Int? {
        if case .survive(let s) = objective { return s }
        return nil
    }
    var requiredDrones: Int? {
        if case .defeatDrones(let c) = objective { return c }
        return nil
    }
    var requiredGlyphs: Int? {
        if case .collectGlyphs(let c) = objective { return c }
        return nil
    }
    var requiredPairings: Int? {
        if case .completePairings(let c) = objective { return c }
        return nil
    }

    init(mission: Mission, difficulty: Difficulty) {
        self.mission = mission
        self.difficulty = difficulty
        self.levelSeed = mission.globalIndex * 31 + mission.sectorIndex
        if mission.globalIndex == 0 {
            maxHealth = 3
            health = 3
        }
    }

    func start() {
        playerLane = laneCount / 2
        health = maxHealth
        elapsedTime = 0
        nextPairingAt = Double(difficulty.pairingTimerSeconds) + 5
        spawnAccumulator = 0.9
        fireAccumulator = 0
        isGameOver = false
        isPaused = false
        pairingIsFlippingBack = false
        didWin = false
        isPairingOverlayVisible = false
        pairingPanelsCompleted = 0
        glyphsCollected = 0
        dronesDefeated = 0
        entities = []
        shotVisuals = []
        spawnCount = 0
        isPulseReady = true
        pulseCooldownProgress = 1.0
        hasShield = false
        shieldEndTime = 0
        startGameLoop()
    }

    func moveLeft() {
        guard !isPairingOverlayVisible, !isGameOver else { return }
        playerLane = max(0, playerLane - 1)
        Haptics.light()
    }

    func moveRight() {
        guard !isPairingOverlayVisible, !isGameOver, !isPaused else { return }
        playerLane = min(laneCount - 1, playerLane + 1)
        Haptics.light()
    }

    func pause() {
        guard !isGameOver, !isPairingOverlayVisible else { return }
        isPaused = true
    }

    func resume() {
        isPaused = false
    }

    func triggerPulse() {
        guard isPulseReady, !isPairingOverlayVisible, !isGameOver, !isPaused else { return }
        objectWillChange.send()
        isPulseReady = false
        pulseCooldownProgress = 0
        hasShield = true
        shieldEndTime = elapsedTime + pulseInvulnDuration
        let toRemove = entities.filter { $0.isDrone && abs($0.lane - playerLane) <= 2 }
        for e in toRemove {
            entities.removeAll { $0.id == e.id }
            dronesDefeated += 1
        }
        startPulseCooldown()
    }

    func selectPairingCard(_ id: UUID) {
        guard isPairingOverlayVisible, !pairingIsFlippingBack else { return }
        guard let index = pairingCards.firstIndex(where: { $0.id == id }),
              !pairingCards[index].isRevealed,
              !pairingCards[index].isMatched else { return }
        pairingCards[index].isRevealed = true
        if let first = pairingFirstSelection {
            let firstIndex = pairingCards.firstIndex(where: { $0.id == first })!
            if pairingCards[firstIndex].symbolId == pairingCards[index].symbolId {
                pairingCards[firstIndex].isMatched = true
                pairingCards[index].isMatched = true
                pairingSuccess = true
                pairingPanelsCompleted += 1
                hasShield = true
                shieldEndTime = elapsedTime + 3
                pairingFirstSelection = nil
                if pairingCards.allSatisfy({ $0.isMatched }) {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                        self?.closePairingOverlay()
                    }
                }
            } else {
                pairingFirstSelection = nil
                pairingIsFlippingBack = true
                let id1 = pairingCards[firstIndex].id
                let id2 = pairingCards[index].id
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
                    guard let self = self else { return }
                    pairingCards = pairingCards.map { card in
                        var c = card
                        if c.id == id1 || c.id == id2 {
                            c.isRevealed = false
                        }
                        return c
                    }
                    pairingIsFlippingBack = false
                    objectWillChange.send()
                }
            }
        } else {
            pairingFirstSelection = id
        }
    }

    func closePairingOverlay() {
        isPairingOverlayVisible = false
        pairingCards = []
        pairingFirstSelection = nil
        pairingIsFlippingBack = false
        nextPairingAt = elapsedTime + pairingInterval * difficulty.runnerSpeedMultiplier
    }

    func failPairing() {
        pairingSuccess = false
        closePairingOverlay()
    }

    private func startGameLoop() {
        gameTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in
            guard Thread.isMainThread else {
                DispatchQueue.main.async { self?.tick() }
                return
            }
            self?.tick()
        }
        gameTimer?.tolerance = 0.01
        RunLoop.main.add(gameTimer!, forMode: .common)
    }

    private func tick() {
        guard !isGameOver else { return }
        if isPaused || isPairingOverlayVisible { return }
        let dt = 1.0 / 60.0
        elapsedTime += dt
        if elapsedTime >= shieldEndTime {
            hasShield = false
        }
        spawnAccumulator += dt * difficulty.runnerSpeedMultiplier * (1.0 + Double(mission.globalIndex) * 0.02)
        if spawnAccumulator > 0.8 {
            spawnAccumulator = 0
            spawnEntity()
        }
        fireAccumulator += dt
        if fireAccumulator >= fireInterval {
            fireAccumulator = 0
            autoFire()
        }
        var toRemove: [UUID] = []
        let speed = dt * 0.35 * difficulty.runnerSpeedMultiplier
        for i in entities.indices {
            entities[i].progress += speed
            if entities[i].progress >= 1.0 {
                toRemove.append(entities[i].id)
                if entities[i].lane == playerLane && !hasShield {
                    if entities[i].isDrone || entities[i].isObstacle {
                        health -= 1
                        if health <= 0 {
                            endGame(won: false)
                            return
                        }
                    }
                }
            } else if entities[i].isGlyph && entities[i].lane == playerLane && entities[i].progress > 0.7 {
                glyphsCollected += 1
                toRemove.append(entities[i].id)
            }
        }
        entities.removeAll { toRemove.contains($0.id) }
        var newShots: [ShotVisual] = []
        for s in shotVisuals {
            var next = s
            next.progress += 0.008
            if next.progress < 1.0 {
                newShots.append(next)
            }
        }
        shotVisuals = newShots
        checkPairingTrigger()
        checkObjectiveComplete()
        objectWillChange.send()
    }

    private func spawnEntity() {
        spawnCount += 1
        let r = (levelSeed + Int(elapsedTime * 10) + spawnCount) % 100
        let lane = (levelSeed + Int(elapsedTime * 7) + r + spawnCount) % laneCount
        if r < 45 {
            entities.append(GameEntity(
                id: UUID(),
                lane: lane,
                progress: 0,
                isObstacle: true,
                isDrone: false,
                isGlyph: false,
                health: 1
            ))
        } else if r < 85 {
            entities.append(GameEntity(
                id: UUID(),
                lane: lane,
                progress: 0,
                isObstacle: false,
                isDrone: true,
                isGlyph: false,
                health: 1
            ))
        } else {
            entities.append(GameEntity(
                id: UUID(),
                lane: lane,
                progress: 0,
                isObstacle: false,
                isDrone: false,
                isGlyph: true,
                health: 1
            ))
        }
    }

    private func autoFire() {
        let nearest = entities
            .filter { $0.isDrone && $0.progress > 0.1 && $0.progress < 0.98 }
            .min(by: { abs($0.lane - playerLane) < abs($1.lane - playerLane) })
        if let target = nearest, abs(target.lane - playerLane) <= 2 {
            shotVisuals.append(ShotVisual(
                id: UUID(),
                fromLane: playerLane,
                toLane: target.lane,
                progress: 0
            ))
            entities.removeAll { $0.id == target.id }
            dronesDefeated += 1
        }
    }

    private func checkPairingTrigger() {
        guard !isPairingOverlayVisible, elapsedTime >= nextPairingAt else { return }
        showPairingOverlay()
    }

    private func showPairingOverlay() {
        isPairingOverlayVisible = true
        pairingTimerRemaining = Double(difficulty.pairingTimerSeconds)
        let pairCount = min(4, 2 + mission.globalIndex / 8)
        var symbols: [Int] = []
        for _ in 0..<pairCount {
            let s = (levelSeed + Int(elapsedTime) + symbols.count) % 12
            symbols.append(s)
            symbols.append(s)
        }
        symbols.shuffle()
        pairingCards = symbols.enumerated().map { i, s in
            PairingCard(id: UUID(), symbolId: s, isRevealed: false, isMatched: false)
        }
        pairingFirstSelection = nil
    }

    private func checkObjectiveComplete() {
        if let req = requiredSurviveSeconds, elapsedTime >= Double(req) {
            endGame(won: true)
            return
        }
        if let req = requiredDrones, dronesDefeated >= req, elapsedTime >= 10 {
            endGame(won: true)
            return
        }
        if let req = requiredGlyphs, glyphsCollected >= req, elapsedTime >= 8 {
            endGame(won: true)
            return
        }
        if let req = requiredPairings, pairingPanelsCompleted >= req, elapsedTime >= 15 {
            endGame(won: true)
            return
        }
    }

    private func endGame(won: Bool) {
        isGameOver = true
        didWin = won
        gameTimer?.invalidate()
        gameTimer = nil
        pulseCooldownTimer?.invalidate()
        pulseCooldownTimer = nil
    }

    private func startPulseCooldown() {
        let total = difficulty.pulseCooldownSeconds
        var elapsed: Double = 0
        pulseCooldownTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] t in
            guard let self = self else { t.invalidate(); return }
            elapsed += 0.05
            self.pulseCooldownProgress = min(1.0, elapsed / total)
            if elapsed >= total {
                t.invalidate()
                self.pulseCooldownTimer = nil
                self.isPulseReady = true
                self.objectWillChange.send()
            }
        }
        RunLoop.main.add(pulseCooldownTimer!, forMode: .common)
    }

    func stop() {
        gameTimer?.invalidate()
        pulseCooldownTimer?.invalidate()
        pairingCooldownTimer?.invalidate()
    }
}
