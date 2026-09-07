//
//  PrimaryButtonBackground.swift
//  HaruFit
//
//  The app's primary action button: the card surface filled with the pink
//  gradient and lit across its top half.
//

import SwiftUI

struct PrimaryButtonBackground: View {

    static let height: CGFloat = 55

    var body: some View {
        StickerSurface(
            shape: RoundedRectangle(cornerRadius: 16),
            fill: .haruAction,
            depth: .card
        )
    }
}

extension View {

    /// Lays the view out as a full-width primary button.
    func haruPrimaryButton() -> some View {
        self
            .font(.system(size: 24, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: PrimaryButtonBackground.height)
            .background(PrimaryButtonBackground())
    }
}

#Preview {
    VStack(spacing: 16) {
        Text("Conectar ao Apple Health").haruPrimaryButton()
        Image(systemName: "play.fill")
            .font(.system(size: 32, weight: .bold, design: .rounded))
            .haruPrimaryButton()
    }
    .padding(16)
}
