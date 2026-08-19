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
    
    var body: some View {
        ZStack {
            Image("ContentCardComponent")
            
            HStack(alignment: .top, spacing: 16) {
                Rectangle()
                    .foregroundColor(.clear)
                    .frame(width: 123, height: 76)
                    .background(
                        Image(imageName)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 123, height: 76)
                            .clipped()
                    )
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .inset(by: 0.5)
                            .stroke(Color(red: 0.59, green: 0.59, blue: 0.59), lineWidth: 1)
                    )
                
                VStack (alignment: .leading) {
                    Text(title)
                        .font(
                            Font.custom("Chillax Semibold", size: 16)
                        )
                        .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31))
                    
                    Text(description)
                        .multilineTextAlignment(.leading)
                        .font(
                            Font.system(size: 13, weight: .medium, design: .rounded)
                        )
                        .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31))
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
                
            }.padding()
            
        }
        .frame(width: 361, height: 108)
        .offset(y: 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(title). \(description)"))
        .accessibilityAddTraits(.isButton)
        
    }
}

#Preview {
    ContentCardComponent()
}
