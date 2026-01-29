//
//  PerksView.swift
//  DF852w
//

import SwiftUI

struct PerksView: View {
    @ObservedObject var appState: AppStateViewModel
    @ObservedObject var perksVM: PerksViewModel
    let onBack: () -> Void

    var body: some View {
        ZStack {
            StarLaneBackground(variant: 1)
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
                        Text("Perks")
                            .font(.title2.weight(.semibold))
                            .foregroundColor(Theme.textPrimary)
                        Spacer()
                        Color.clear.frame(width: 44, height: 44)
                    }
                    .padding(.horizontal, Theme.Spacing.lg)
                    Text("Blueprint Fragments: \(appState.blueprintFragments)")
                        .font(.subheadline)
                        .foregroundColor(Theme.textSecondary)
                        .padding(.horizontal, Theme.Spacing.lg)
                    Text("Active perks: \(perksVM.activePerkIds.count)/\(perksVM.maxActivePerks)")
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                    ForEach(perksVM.allPerks) { perk in
                        perkCard(perk)
                    }
                }
                .padding(.bottom, Theme.Spacing.xl + 24)
            }
        }
        .onAppear {
            perksVM.bind(appState: appState)
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarHidden(true)
    }

    private func perkCard(_ perk: Perk) -> some View {
        let unlocked = appState.isPerkUnlocked(id: perk.id)
        let active = perksVM.activePerkIds.contains(perk.id)
        let canUnlock = perksVM.canUnlock(perkId: perk.id, appState: appState)
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Image(systemName: perk.iconName)
                    .font(.title2)
                    .foregroundColor(unlocked ? Theme.accentGlow : Theme.textSecondary)
                Text(perk.name)
                    .font(.headline)
                    .foregroundColor(Theme.textPrimary)
                Spacer()
                if unlocked {
                    Button(action: {
                        Haptics.light()
                        perksVM.toggleActive(perkId: perk.id, appState: appState)
                    }) {
                        Text(active ? "Active" : "Equip")
                            .font(.caption.weight(.medium))
                            .foregroundColor(active ? .white : Theme.textPrimary)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xs)
                            .background(active ? Theme.accentGlow : Theme.surfaceCard2)
                            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.sm))
                    }
                    .buttonStyle(.plain)
                    .disabled(perksVM.activePerkIds.count >= perksVM.maxActivePerks && !active)
                } else if canUnlock {
                    Button(action: {
                        Haptics.light()
                        perksVM.unlock(perkId: perk.id, appState: appState)
                    }) {
                        Text("Unlock (\(perk.unlockCost))")
                            .font(.caption.weight(.medium))
                            .foregroundColor(.white)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xs)
                            .background(Theme.accentPulse)
                            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.sm))
                    }
                    .buttonStyle(.plain)
                } else {
                    Text("\(perk.unlockCost) Blueprints")
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                }
            }
            Text(perk.description)
                .font(.subheadline)
                .foregroundColor(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
        .padding(.horizontal, Theme.Spacing.lg)
    }
}
