//
//  AdaptiveLayout.swift
//  HaruFit
//
//  The app's composition is drawn at iPhone proportions. On anything wider or
//  taller — an iPad, or a resized window on iPadOS — the content keeps those
//  proportions and centers itself instead of stretching into empty space.
//

import SwiftUI

enum HaruLayout {
    /// Width the cards and controls were designed against (361pt card + 16pt gutters).
    static let contentWidth: CGFloat = 393
    /// Height the vertical rhythm of the player was designed against.
    static let contentHeight: CGFloat = 852
}

private struct PhoneSizedContent: ViewModifier {

    var limitHeight: Bool

    func body(content: Content) -> some View {
        content
            .frame(
                maxWidth: HaruLayout.contentWidth,
                maxHeight: limitHeight ? HaruLayout.contentHeight : .infinity
            )
    }
}

extension View {

    /// Constrains the view to the iPhone-sized design box. The surrounding
    /// container is responsible for centering it (a `ZStack` does so by default).
    func phoneSizedContent(limitHeight: Bool = true) -> some View {
        modifier(PhoneSizedContent(limitHeight: limitHeight))
    }
}
