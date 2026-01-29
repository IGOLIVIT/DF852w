//
//  PauseOverlayView.swift
//  DF852w
//

import SwiftUI

struct PauseOverlayView: View {
    let onResume: () -> Void
    let onExit: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            VStack(spacing: Theme.Spacing.xl) {
                Text("Paused")
                    .font(.title.weight(.semibold))
                    .foregroundColor(Theme.textPrimary)
                VStack(spacing: Theme.Spacing.md) {
                    Button(action: {
                        Haptics.light()
                        onResume()
                    }) {
                        Text("Resume")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.ButtonHeight.primary)
                            .background(Theme.accentGlow)
                            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
                    }
                    .buttonStyle(.plain)
                    Button(action: {
                        Haptics.light()
                        onExit()
                    }) {
                        Text("Exit to Hub")
                            .font(.headline)
                            .foregroundColor(Theme.textPrimary)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.ButtonHeight.primary)
                            .background(Theme.surfaceCard2)
                            .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, Theme.Spacing.xl)
            }
        }
    }
}
