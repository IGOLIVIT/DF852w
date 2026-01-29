//
//  Theme.swift
//  DF852w
//

import SwiftUI

enum Theme {
    static let backgroundPrimary = Color("BackgroundPrimary")
    static let backgroundSecondary = Color("BackgroundSecondary")
    static let surfaceCard = Color("SurfaceCard")
    static let surfaceCard2 = Color("SurfaceCard2")
    static let textPrimary = Color("TextPrimary")
    static let textSecondary = Color("TextSecondary")
    static let accentGlow = Color("AccentGlow")
    static let accentPulse = Color("AccentPulse")
    static let danger = Color("Danger")
    static let success = Color("Success")
    static let dividerSoft = Color("DividerSoft")

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
    }

    enum CornerRadius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
    }

    enum ButtonHeight {
        static let primary: CGFloat = 48
    }
}
