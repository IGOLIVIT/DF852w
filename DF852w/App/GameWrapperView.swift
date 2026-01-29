//
//  GameWrapperView.swift
//  DF852w
//

import SwiftUI

struct GameWrapperView: View {
    let mission: Mission
    let difficulty: Difficulty
    @ObservedObject var appState: AppStateViewModel
    let onDismiss: () -> Void

    var body: some View {
        GameView(
            mission: mission,
            difficulty: difficulty,
            appState: appState,
            onDismiss: onDismiss
        )
    }
}
