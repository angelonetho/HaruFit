//
//  StickerSurface.swift
//  HaruFit
//
//  The app's raised surface — hairline, inner shadow, drop shadow and a
//  highlight across the top — on any shape. The highlight is part of a
//  full-height gradient that cuts to clear rather than a rectangle laid on
//  top, so it follows the rounding instead of poking out of it.
//

import SwiftUI

struct StickerSurface<S: InsettableShape>: View {

    var shape: S
    var fill: AnyShapeStyle

    /// Where the highlight stops, as a fraction of the height. 0.49 matches
    /// the 26.9 of 55 in the design.
    var glossEnd: CGFloat = 0.49
    var lineWidth: CGFloat = 1.5

    private let line = Color(red: 0.31, green: 0.31, blue: 0.31)

    var body: some View {
        shape
            .fill(fill.shadow(.inner(color: .black.opacity(0.1), radius: 2, x: 2, y: -4)))
            .overlay(
                shape.fill(
                    LinearGradient(
                        stops: [
                            Gradient.Stop(color: .white.opacity(0.5), location: 0),
                            Gradient.Stop(color: .white.opacity(0.1), location: glossEnd),
                            Gradient.Stop(color: .clear, location: glossEnd),
                            Gradient.Stop(color: .clear, location: 1),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            )
            .overlay(shape.strokeBorder(line.opacity(0.25), lineWidth: lineWidth))
            .shadow(color: line.opacity(0.1), radius: 1.5, x: 0, y: 2)
    }
}

extension ShapeStyle where Self == AnyShapeStyle {

    /// The pink action gradient. Horizontal because Figma gradients live in
    /// normalised object space — see PrimaryButtonBackground.
    static var haruAction: AnyShapeStyle {
        AnyShapeStyle(
            LinearGradient(
                stops: [
                    Gradient.Stop(color: Color(red: 1, green: 0.533, blue: 0.969), location: 0.05),
                    Gradient.Stop(color: Color(red: 1, green: 0.765, blue: 0.984), location: 1),
                ],
                startPoint: UnitPoint(x: -0.553, y: 0.5),
                endPoint: UnitPoint(x: 1.553, y: 0.5)
            )
        )
    }

    /// The empty slot grey, shared with the history calendar's unpractised days.
    static var haruSlot: AnyShapeStyle {
        AnyShapeStyle(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.06))
    }
}
