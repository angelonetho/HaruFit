//
//  CardContainer.swift
//  HaruFit
//
//  The card the screens lay their content on: the app's surface at card
//  depth, without the highlight the buttons carry.
//

import SwiftUI

struct CardContainer: View {

    var cornerRadius: CGFloat = 8

    var body: some View {
        StickerSurface(
            shape: RoundedRectangle(cornerRadius: cornerRadius),
            fill: AnyShapeStyle(Color.white),
            depth: .card,
            isGlossy: false
        )
    }
}

extension View {

    /// Places the view on a card with the app's standard 16pt inset.
    func haruCard(padding: CGFloat = 16, cornerRadius: CGFloat = 8) -> some View {
        haruCard(
            EdgeInsets(top: padding, leading: padding, bottom: padding, trailing: padding),
            cornerRadius: cornerRadius
        )
    }

    /// Uneven insets, for content that already pads its own edges — a row list
    /// whose first row would otherwise sit 16 plus its own padding from the top.
    func haruCard(_ insets: EdgeInsets, cornerRadius: CGFloat = 8) -> some View {
        self
            .padding(insets)
            .background(CardContainer(cornerRadius: cornerRadius))
    }
}

#Preview {
    Text("Card")
        .haruCard()
        .padding(16)
}
