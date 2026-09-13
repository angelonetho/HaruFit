//
//  StickerSurface.swift
//  HaruFit
//
//  The app's raised surface — hairline, inner shadow, drop shadow and an
//  optional highlight across the top — on any shape.
//

import SwiftUI

struct StickerSurface<S: InsettableShape>: View {

    /// How deep the surface sits. The values are scaled to the object: a
    /// hairline and shadow sized for a 55pt card read as grime on a 32pt
    /// switch.
    enum Depth {
        case card
        case control

        var hairline: CGFloat { self == .card ? 2 : 1.5 }
        var innerOffset: CGSize { self == .card ? CGSize(width: 4, height: -8) : CGSize(width: 2, height: -4) }
        var dropRadius: CGFloat { self == .card ? 1 : 1.5 }
        var dropOffset: CGFloat { self == .card ? 4 : 2 }

        /// The card-sized highlight stops short of the edges, as drawn; at
        /// control size that sliver would be thinner than a pixel.
        var glossInset: CGFloat { self == .card ? 5.5 : 0 }
    }

    var shape: S
    var fill: AnyShapeStyle
    var depth: Depth = .control
    var isGlossy: Bool = true

    /// Where the highlight fades out, as a fraction of the height. Matches the
    /// 26.9 of 55 in the design.
    private let glossEnd: CGFloat = 0.49

    var body: some View {
        shape
            .fill(
                fill.shadow(
                    .inner(
                        color: .black.opacity(0.1),
                        radius: 2,
                        x: depth.innerOffset.width,
                        y: depth.innerOffset.height
                    )
                )
            )
            .overlay(gloss)
            .overlay(shape.strokeBorder(Color.haruInk.opacity(0.25), lineWidth: depth.hairline))
            .shadow(color: .haruInk.opacity(0.1), radius: depth.dropRadius, x: 0, y: depth.dropOffset)
    }

    /// Part of a full-height gradient that cuts to clear rather than a
    /// rectangle laid on top, so it follows the rounding instead of poking out
    /// of it.
    @ViewBuilder
    private var gloss: some View {
        if isGlossy {
            shape
                .fill(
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
                .padding(.horizontal, depth.glossInset)
        }
    }
}
