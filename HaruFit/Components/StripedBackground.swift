//
//  StripedBackground.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 11/10/25.
//


import SwiftUI

struct StripedBackground: View {
    var spacing: CGFloat = 6
    var lineColor: Color = Color(red: 0.98, green: 0.98, blue: 0.98)
    var background: Color = .white
    
    @Environment(\.displayScale) private var displayScale
    
    var body: some View {
        ZStack {
            background
            Canvas {
                context,
                size in
                let lineWidth = 9 / displayScale
                
                for y in stride(from: 0.0, through: size.height, by: spacing) {
                    var path = Path()
                    path.move(to: .init(x: 0, y: y))
                    path.addLine(to: .init(x: size.width, y: y))
                    context
                        .stroke(
                            path,
                            with: .color(lineColor),
                            lineWidth: lineWidth
                        )
                }
            }
        }
    }
}
