//
//  NyxKiteSilhouette.swift
//  DF852w
//

import SwiftUI

struct NyxKiteSilhouette: View {
    var size: CGFloat = 80
    var glow: Bool = true

    var body: some View {
        ZStack {
            if glow {
                Circle()
                    .fill(Theme.accentGlow.opacity(0.3))
                    .frame(width: size * 1.4, height: size * 1.4)
                    .blur(radius: 12)
            }
            Image(systemName: "airplane")
                .font(.system(size: size * 0.5, weight: .light))
                .foregroundStyle(Theme.accentGlow)
                .rotationEffect(.degrees(-90))
            Image(systemName: "sparkles")
                .font(.system(size: size * 0.25))
                .foregroundStyle(Theme.accentPulse.opacity(0.8))
                .offset(x: size * 0.15, y: -size * 0.1)
        }
        .frame(width: size, height: size)
    }
}
