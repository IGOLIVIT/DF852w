//
//  PrimaryButton.swift
//  DF852w
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var style: Style = .accent

    enum Style {
        case accent
        case secondary
        case danger
    }

    var body: some View {
        Button(action: {
            Haptics.light()
            action()
        }) {
            Text(title)
                .font(.headline)
                .foregroundColor(style == .secondary ? Theme.textPrimary : .white)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.ButtonHeight.primary)
                .background(backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: Theme.CornerRadius.md))
        }
        .buttonStyle(.plain)
    }

    private var backgroundColor: Color {
        switch style {
        case .accent: return Theme.accentGlow
        case .secondary: return Theme.surfaceCard2
        case .danger: return Theme.danger
        }
    }
}
