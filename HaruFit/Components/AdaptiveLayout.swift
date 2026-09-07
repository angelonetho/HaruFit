//
//  AdaptiveLayout.swift
//  HaruFit
//
//  The app's composition is drawn at iPhone proportions. On anything wider than
//  a phone — an iPad, or a resized window on iPadOS — the content keeps those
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

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var limitHeight: Bool

    func body(content: Content) -> some View {
        content
            .frame(
                maxWidth: isPhoneWidth ? .infinity : HaruLayout.contentWidth,
                maxHeight: limitHeight ? HaruLayout.contentHeight : .infinity
            )
    }

    /// A phone in portrait — and a phone-width window on iPadOS — already has
    /// the proportions the design assumes, so the content fills it and its own
    /// 16pt gutters reach the screen edges. Capping it here would inset the
    /// layout by whatever the device is wider than the 393pt reference and
    /// clip the elements that are meant to bleed off the edge, such as the
    /// greeting pill sliding in from the left.
    private var isPhoneWidth: Bool { horizontalSizeClass == .compact }
}

extension View {

    /// Constrains the view to the iPhone-sized design box on wide windows, and
    /// lets it fill the width on a phone. The surrounding container is
    /// responsible for centering it (a `ZStack` does so by default).
    func phoneSizedContent(limitHeight: Bool = true) -> some View {
        modifier(PhoneSizedContent(limitHeight: limitHeight))
    }
}
