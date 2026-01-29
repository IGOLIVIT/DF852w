//
//  OnboardingView.swift
//  DF852w
//

import SwiftUI

struct OnboardingView: View {
    let onComplete: () -> Void
    @State private var page: Int = 0

    private let pages: [(title: String, body: String)] = [
        ("Dodge", "Move your craft left and right across the star-lane to avoid obstacles and stay in the flow."),
        ("Pulse", "Trigger a short Pulse to clear nearby drones and gain brief invulnerability. Use it wisely."),
        ("Signal Pairing", "Between waves, complete Signal Pairing panels—match symbol pairs to stabilize the lane and earn buffs.")
    ]

    var body: some View {
        ZStack {
            StarLaneBackground(variant: 1)
            VStack(spacing: 0) {
                Spacer()
                NyxKiteSilhouette(size: 100, glow: true)
                    .padding(.bottom, Theme.Spacing.xl)
                Text(pages[page].title)
                    .font(.title.weight(.semibold))
                    .foregroundColor(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.xl)
                Text(pages[page].body)
                    .font(.body)
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(5)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .padding(.top, Theme.Spacing.md)
                Spacer()
                pageIndicator
                    .padding(.bottom, Theme.Spacing.lg)
                HStack(spacing: Theme.Spacing.md) {
                    if page < 2 {
                        Button("Skip") {
                            Haptics.light()
                            onComplete()
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(Theme.textSecondary)
                    }
                    Spacer()
                    Button(page < 2 ? "Continue" : "Begin") {
                        Haptics.light()
                        if page < 2 {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                page += 1
                            }
                        } else {
                            onComplete()
                        }
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 140, height: Theme.ButtonHeight.primary)
                    .background(Theme.accentGlow)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
                }
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.xl + 20)
            }
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(i == page ? Theme.accentGlow : Theme.dividerSoft)
                    .frame(width: 8, height: 8)
            }
        }
    }
}
