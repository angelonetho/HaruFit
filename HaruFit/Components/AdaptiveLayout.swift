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

    /// A phone — and a phone-width window on iPadOS — already has the
    /// proportions the design assumes, so the content fills it and its own
    /// 16pt gutters reach the screen edges. Capping it there would inset the
    /// layout by whatever the device is wider than the 393pt reference, which
    /// leaves the headings on the new margin and the cards on the old one.
    private var isPhoneWidth: Bool { horizontalSizeClass == .compact }
}

extension View {

    /// Lets the view fill the width on a phone, and constrains it to the
    /// iPhone-sized design box on wider windows. The surrounding container is
    /// responsible for centering it (a `ZStack` does so by default).
    func phoneSizedContent(limitHeight: Bool = true) -> some View {
        modifier(PhoneSizedContent(limitHeight: limitHeight))
    }
}
