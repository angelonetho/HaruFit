//
//  ContentCardComponent.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 11/10/25.
//

import SwiftUI

struct ContentCardComponent: View {

    var imageName: String = "TropicalBeach"
    var title: String = String(localized: "Balance")
    var description: String = String(localized: "Relax your body and be more fully present")

    private static let thumbnailSize = CGSize(width: 123, height: 76)

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            thumbnail

            VStack(alignment: .leading) {
                Text(title)
                    .font(
                        Font.custom("Chillax Semibold", size: 16)
                    )
                    .foregroundColor(.haruInk)

                Text(description)
                    .multilineTextAlignment(.leading)
                    .font(
                        Font.system(size: 13, weight: .medium, design: .rounded)
                    )
                    .foregroundColor(.haruInk)
                    // The design sets these descriptions on two lines, and the
                    // longest of them clears the 159pt column by under 2pt. A
                    // third line would leave a single word stranded under two
                    // full ones, so hold the two and let the type give up a
                    // fraction of a point instead.
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
            }
            // Absorb the horizontal slack so the image pins left and the
            // arrow pins right; without this the whole row centers and
            // shifts as each technique's text length changes.
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack {
                Spacer()
                Image("PinkArrow")
                Spacer()
            }
        }
        .haruCard(cornerRadius: 16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(title). \(description)"))
        .accessibilityAddTraits(.isButton)
    }

    private var thumbnail: some View {
        Image(imageName)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: Self.thumbnailSize.width, height: Self.thumbnailSize.height)
            .clipped()
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .inset(by: 0.5)
                    .stroke(Color(red: 0.59, green: 0.59, blue: 0.59), lineWidth: 1)
            )
    }
}

#Preview {
    ContentCardComponent()
        .padding(16)
}
