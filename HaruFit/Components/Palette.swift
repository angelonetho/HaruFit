//
//  Palette.swift
//  HaruFit
//

import SwiftUI

extension Color {

    /// Body and heading colour.
    static let haruInk = Color(red: 0.31, green: 0.31, blue: 0.31)

    /// Brand pink, used for both fills and text.
    ///
    /// As text it measures 2.09:1 on white, and white on it measures the same,
    /// so it is below the 3:1 floor at every size in both directions. Darkening
    /// the same 304° hue to `#D500C7` reaches 4.51:1 and to `#FF33F1` reaches
    /// 3:1, but that is a deliberate pass of its own — the pink PNGs
    /// (PinkArrow, PinkEllipse, PinkButton) would have to be re-exported with
    /// it or the palette splits in two.
    static let haruAccent = Color(red: 1, green: 0.53, blue: 0.97)

    /// The pale end of the action gradient.
    static let haruAccentPale = Color(red: 1, green: 0.765, blue: 0.984)
}

extension ShapeStyle where Self == AnyShapeStyle {

    /// The pink fill for primary actions and the switch's on state.
    ///
    /// Horizontal, and reaching well past both edges so only the middle of the
    /// ramp is ever visible. Measured off the Figma render rather than taken
    /// from the angle the export reports: Figma gradients live in normalised
    /// object space, so a near-vertical axis renders almost horizontally on a
    /// wide, short shape.
    static var haruAction: AnyShapeStyle {
        AnyShapeStyle(
            LinearGradient(
                stops: [
                    Gradient.Stop(color: .haruAccent, location: 0.05),
                    Gradient.Stop(color: .haruAccentPale, location: 1),
                ],
                startPoint: UnitPoint(x: -0.553, y: 0.5),
                endPoint: UnitPoint(x: 1.553, y: 0.5)
            )
        )
    }

    /// An empty slot: the calendar's unpractised days and the switch when off.
    static var haruSlot: AnyShapeStyle {
        AnyShapeStyle(Color.haruInk.opacity(0.06))
    }
}
