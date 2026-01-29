//
//  SettingsView.swift
//  DF852w
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var appState: AppStateViewModel
    let onBack: () -> Void
    @State private var showResetConfirmation = false

    var body: some View {
        ZStack {
            StarLaneBackground(variant: 3)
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
                        Text("Settings")
                            .font(.title2.weight(.semibold))
                            .foregroundColor(Theme.textPrimary)
                        Spacer()
                        Color.clear.frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                    statisticsSection
                    resetSection
                }
                .padding(.bottom, Theme.Spacing.xl + 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
        .confirmationDialog("Reset Progress", isPresented: $showResetConfirmation) {
            Button("Reset", role: .destructive) {
                appState.resetProgress()
                showResetConfirmation = false
                onBack()
            }
            Button("Cancel", role: .cancel) {
                showResetConfirmation = false
            }
        } message: {
            Text("This will clear all progress, perks, and statistics. This cannot be undone.")
        }
    }

    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Statistics")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
                .padding(.horizontal, Theme.Spacing.lg)
            VStack(spacing: 0) {
                statRow("Total runs", value: "\(appState.stats.totalRuns)")
                Divider().background(Theme.dividerSoft).padding(.horizontal, Theme.Spacing.lg)
                statRow("Missions completed", value: "\(appState.stats.missionsCompleted)")
                Divider().background(Theme.dividerSoft).padding(.horizontal, Theme.Spacing.lg)
                statRow("Best streak", value: "\(appState.stats.bestStreak)")
                Divider().background(Theme.dividerSoft).padding(.horizontal, Theme.Spacing.lg)
                statRow("Drones defeated", value: "\(appState.stats.dronesDefeated)")
                Divider().background(Theme.dividerSoft).padding(.horizontal, Theme.Spacing.lg)
                statRow("Glyphs collected", value: "\(appState.stats.glyphsCollected)")
                Divider().background(Theme.dividerSoft).padding(.horizontal, Theme.Spacing.lg)
                statRow("Pairing panels completed", value: "\(appState.stats.pairingPanelsCompleted)")
            }
            .padding(Theme.Spacing.lg)
            .background(Theme.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }

    private func statRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundColor(Theme.textPrimary)
        }
        .padding(.vertical, Theme.Spacing.sm)
    }

    private var resetSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Progress")
                .font(.headline)
                .foregroundColor(Theme.textPrimary)
                .padding(.horizontal, Theme.Spacing.lg)
            PrimaryButton(title: "Reset Progress", action: {
                showResetConfirmation = true
            }, style: .danger)
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }
}
