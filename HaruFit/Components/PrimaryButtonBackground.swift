//
//  PrimaryButtonBackground.swift
//  HaruFit
//
//  The app's primary action button: the card surface filled with the pink
//  gradient and lit by a highlight across its top half.
//

import SwiftUI

struct PrimaryButtonBackground: View {

    static let height: CGFloat = 55

    private let cornerRadius: CGFloat = 16
    private let line = Color(red: 0.31, green: 0.31, blue: 0.31)

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(
                LinearGradient(
                    stops: [
                        Gradient.Stop(color: Color(red: 1, green: 0.533, blue: 0.969), location: 0.05),
                        Gradient.Stop(color: Color(red: 1, green: 0.765, blue: 0.984), location: 1),
                    ],
                    // Measured off the Figma render, not off the CSS angle the
                    // MCP reports: Figma gradients live in normalised object
                    // space, so the near-vertical 169.6° axis renders almost
                    // horizontally on a 6:1 button. The axis runs 2.1x the
                    // button's width so only the middle ~50% of the ramp shows
                    // — the ends never clamp. Purely horizontal, so this holds
                    // at any width.
                    startPoint: UnitPoint(x: -0.553, y: 0.5),
                    endPoint: UnitPoint(x: 1.553, y: 0.5)
                )
                .shadow(.inner(color: .black.opacity(0.1), radius: 2, x: 4, y: -8))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(line.opacity(0.25), lineWidth: 2)
            )
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.5), .white.opacity(0.1)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: 27)
                    .padding(.horizontal, 5.5)
                    .padding(.top, 0.5)
            }
            .shadow(color: line.opacity(0.1), radius: 1, x: 0, y: 4)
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
