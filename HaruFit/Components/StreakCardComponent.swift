//
//  StreakCardComponent.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 11/10/25.
//

import SwiftUI

struct StreakCardComponent: View {
    var body: some View {
        ZStack(alignment: .center) {
            Image("StreakCardComponent")
                .frame(width: 361, height: 234)
                .offset(y: 4)
            VStack {
                HStack {
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        Text("Sequência de ")
                            .font(Font.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31))
                        Text("4")
                            .font(Font.custom("Chillax Bold", size: 24))
                            .foregroundStyle(
                                LinearGradient(
                                    stops: [
                                        Gradient.Stop(color: Color(red: 1, green: 0.53, blue: 0.97), location: 0.00),
                                        Gradient.Stop(color: Color(red: 1, green: 0.67, blue: 0.98), location: 1.00),
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        Text(" dias")
                            .font(Font.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31))
                    }
                    
                    Spacer()
                }
                
                HStack(spacing: 16) {
                    VStack(spacing: 4) {
                        Text("D")
                            .font(Font.system(size: 24, weight: .black, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.5))
                        ZStack {
                            Image("PinkEllipse")
                            
                            Image(systemName: "checkmark")
                                .foregroundStyle(.white)
                                .font(Font.system(size: 16, weight: .bold, design: .rounded))
                        }
                    }
                    VStack(spacing: 4) {
                        Text("S")
                            .font(Font.system(size: 24, weight: .black, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.5))
                        ZStack {
                            Image("PinkEllipse")
                            
                            Image(systemName: "checkmark")
                                .foregroundStyle(.white)
                                .font(Font.system(size: 16, weight: .bold, design: .rounded))
                        }
                    }
                    VStack(spacing: 4) {
                        Text("T")
                            .font(Font.system(size: 24, weight: .black, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.5))
                        ZStack {
                            Image("PinkEllipse")
                            
                            Image(systemName: "checkmark")
                                .foregroundStyle(.white)
                                .font(Font.system(size: 16, weight: .bold, design: .rounded))
                        }
                    }
                    VStack(spacing: 4) {
                        Text("Q")
                            .font(Font.system(size: 24, weight: .black, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.5))
                        ZStack {
                            Image("PinkEllipse")
                            
                            Image(systemName: "checkmark")
                                .foregroundStyle(.white)
                                .font(Font.system(size: 16, weight: .bold, design: .rounded))
                        }
                    }
                    VStack(spacing: 4) {
                        Text("Q")
                            .font(Font.system(size: 24, weight: .black, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.5))
                        Image("GreyEllipse")
                    }
                    VStack(spacing: 4) {
                        Text("S")
                            .font(Font.system(size: 24, weight: .black, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.5))
                        Image("GreyEllipse")
                    }
                    VStack(spacing: 4) {
                        Text("S")
                            .font(Font.system(size: 24, weight: .black, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.5))
                        Image("GreyEllipse")
                    }
                    
                }
                .padding(.vertical, 10)
                
            }
            .padding()
            .frame(width: 361, height: 234)
        }
    }
}

#Preview {
    StreakCardComponent()
}
