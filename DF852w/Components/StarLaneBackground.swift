//
//  StarLaneBackground.swift
//  DF852w
//

import SwiftUI

struct StarLaneBackground: View {
    var variant: Int = 0
    @State private var phase: CGFloat = 0

    var body: some View {
        ZStack {
            Theme.backgroundPrimary
                .ignoresSafeArea()
            Canvas { context, size in
                let gradient = Gradient(colors: [
                    Color(white: 0.05),
                    Theme.backgroundSecondary,
                    Theme.backgroundPrimary
                ])
                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .linearGradient(gradient, startPoint: .zero, endPoint: CGPoint(x: size.width, y: size.height))
                )
                for i in 0..<80 {
                    let x = CGFloat((i * 17 + Int(phase) % 100) % Int(size.width + 50)) - 25
                    let y = CGFloat((i * 23 + Int(phase * 0.7) % 100) % Int(size.height + 50)) - 25
                    let r = CGFloat((i % 3) + 1) * 0.5
                    context.fill(
                        Path(ellipseIn: CGRect(x: x, y: y, width: r * 2, height: r * 2)),
                        with: .color(.white.opacity(0.4 + Double(i % 5) * 0.1))
                    )
                }
            }
            .ignoresSafeArea()
            if variant == 1 {
                nebulaOverlay
            } else if variant == 2 {
                laneGlowOverlay
            } else if variant == 3 {
                deepSpaceOverlay
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 40).repeatForever(autoreverses: false)) {
                phase = 100
            }
        }
    }

    private var nebulaOverlay: some View {
        Canvas { context, size in
            let rect = CGRect(origin: .zero, size: size)
            context.fill(
                Path(ellipseIn: rect.insetBy(dx: -size.width * 0.3, dy: -size.height * 0.2)),
                with: .color(Theme.accentGlow.opacity(0.06))
            )
            context.fill(
                Path(ellipseIn: CGRect(x: size.width * 0.5, y: 0, width: size.width * 0.6, height: size.height * 0.5)),
                with: .color(Theme.accentPulse.opacity(0.05))
            )
        }
        .ignoresSafeArea()
    }

    private var laneGlowOverlay: some View {
        LinearGradient(
            colors: [
                Theme.accentGlow.opacity(0.08),
                .clear,
                Theme.accentPulse.opacity(0.06)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private var deepSpaceOverlay: some View {
        RadialGradient(
            colors: [
                Theme.backgroundSecondary.opacity(0.8),
                Theme.backgroundPrimary
            ],
            center: .center,
            startRadius: 0,
            endRadius: 400
        )
        .ignoresSafeArea()
    }
}
