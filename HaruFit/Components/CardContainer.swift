//
//  CardContainer.swift
//  HaruFit
//
//  The card surface used by the history screen: a white panel with a hairline
//  border, a soft drop shadow and an inner shadow that gives it the pressed,
//  sticker-like depth the rest of the app's card art has.
//

import SwiftUI

struct CardContainer: View {

    var cornerRadius: CGFloat = 8
    var fill: Color = .white

    private let line = Color(red: 0.31, green: 0.31, blue: 0.31)

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(
                fill.shadow(
                    .inner(color: .black.opacity(0.1), radius: 2, x: 4, y: -8)
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(line.opacity(0.25), lineWidth: 2)
            )
            .shadow(color: line.opacity(0.1), radius: 1, x: 0, y: 4)
    }
}

extension View {

    /// Places the view on a card surface with the app's standard 16pt inset.
    func haruCard(padding: CGFloat = 16, cornerRadius: CGFloat = 8) -> some View {
        haruCard(
            EdgeInsets(top: padding, leading: padding, bottom: padding, trailing: padding),
            cornerRadius: cornerRadius
        )
    }

    /// Uneven insets, for content that already pads its own edges — a row list
    /// whose first row would otherwise sit 16 + its own padding from the top.
    func haruCard(_ insets: EdgeInsets, cornerRadius: CGFloat = 8) -> some View {
        self
            .padding(insets)
            .background(CardContainer(cornerRadius: cornerRadius))
    }
}

#Preview {
    VStack(spacing: 24) {
        Text("Card").haruCard()
        Text("X").frame(width: 52, height: 52).background(CardContainer(cornerRadius: 16))
    }
    .padding(16)
}
