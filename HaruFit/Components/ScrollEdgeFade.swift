//
//  ScrollEdgeFade.swift
//  HaruFit
//
//  The white wash at the top and bottom of a scrolling screen, so content
//  dissolves into the edges instead of being cut off by them.
//

import SwiftUI

struct ScrollEdgeFade: View {

    var body: some View {
        LinearGradient(
            stops: [
                Gradient.Stop(color: .white, location: 0),
                Gradient.Stop(color: .white.opacity(0), location: 0.10),
                Gradient.Stop(color: .white.opacity(0), location: 0.90),
                Gradient.Stop(color: .white, location: 1),
            ],
            startPoint: UnitPoint(x: 0.5, y: 0),
            endPoint: UnitPoint(x: 0.5, y: 1)
        )
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}
