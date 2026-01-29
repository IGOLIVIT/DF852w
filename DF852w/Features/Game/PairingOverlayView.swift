//
//  PairingOverlayView.swift
//  DF852w
//

import SwiftUI

struct PairingOverlayView: View {
    let cards: [PairingCard]
    let timerRemaining: Double
    var isFlippingBack: Bool = false
    let onSelect: (UUID) -> Void
    let onFail: () -> Void

    @State private var timeLeft: Double = 0
    @State private var timerSubscription: Timer?

    private func startTimer() {
        timeLeft = timerRemaining
        timerSubscription?.invalidate()
        var timer: Timer?
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            DispatchQueue.main.async {
                timeLeft -= 1
                if timeLeft <= 0 {
                    timer?.invalidate()
                    onFail()
                }
            }
        }
        RunLoop.main.add(timer!, forMode: .common)
        timerSubscription = timer
    }

    private let symbolNames: [String] = [
        "star.fill", "circle.fill", "square.fill", "triangle.fill",
        "diamond.fill", "hexagon.fill", "sparkles", "bolt.fill",
        "flame.fill", "drop.fill", "leaf.fill", "moon.fill"
    ]

    var body: some View {
        ZStack {
            Color.black.opacity(0.75)
                .ignoresSafeArea()
            VStack(spacing: Theme.Spacing.lg) {
                Text("Signal Pairing")
                    .font(.title2.weight(.semibold))
                    .foregroundColor(Theme.textPrimary)
                Text("Match the symbol pairs to stabilize the lane.")
                    .font(.caption)
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                if timerRemaining > 0 {
                    Text("\(Int(max(0, ceil(timeLeft))))s")
                        .font(.headline)
                        .foregroundColor(Theme.accentGlow)
                }
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: Theme.Spacing.sm),
                    GridItem(.flexible(), spacing: Theme.Spacing.sm),
                    GridItem(.flexible(), spacing: Theme.Spacing.sm),
                    GridItem(.flexible(), spacing: Theme.Spacing.sm)
                ], spacing: Theme.Spacing.sm) {
                    ForEach(cards) { card in
                        pairingCardView(card)
                    }
                }
                .padding(.horizontal)
            }
            .padding(Theme.Spacing.xl)
            .background(Theme.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.lg))
            .padding(Theme.Spacing.xl)
        }
        .onAppear {
            timeLeft = timerRemaining
            startTimer()
        }
        .onDisappear {
            timerSubscription?.invalidate()
        }
    }

    private func pairingCardView(_ card: PairingCard) -> some View {
        let symbolName = symbolNames[card.symbolId % symbolNames.count]
        return Button(action: {
            if !card.isMatched, !isFlippingBack {
                onSelect(card.id)
            }
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.CornerRadius.sm)
                    .fill(card.isMatched ? Theme.success.opacity(0.3) : Theme.surfaceCard2)
                    .frame(height: 56)
                if card.isRevealed || card.isMatched {
                    Image(systemName: symbolName)
                        .font(.title2)
                        .foregroundColor(Theme.textPrimary)
                } else {
                    Image(systemName: "questionmark")
                        .font(.title2)
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(card.isMatched || isFlippingBack)
    }
}
