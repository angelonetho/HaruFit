//
//  PlayerView.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 12/10/25.
//

import SwiftUI

struct PlayerView: View {
    var body: some View {
        ZStack {
            StripedBackground()
                .ignoresSafeArea()
            
            VStack(alignment: .center ,spacing: 0) {
                
                Text("Foco")
                    .font(
                        Font.system(size: 32, weight: .bold, design: .rounded)
                    )
                    .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
                    .padding(.top, 24)
                
                Spacer()
                    .frame(height: 128)
                
                
                
                
                
                VStack(spacing: 8) {
                    HStack(spacing: 24) {
                        Image("SmallButton")
                            .frame(width: 52, height: 52)
                            .padding(.bottom, -8)
                            .overlay(
                                Image(systemName: "minus")
                                    .font(.system(size: 24, weight: .black, design: .rounded))
                                    .foregroundColor(Color(red: 1, green: 0.53, blue: 0.97))
                            )
                        
                        Circle()
                            .strokeBorder(Color(red: 1, green: 0.53, blue: 0.97), lineWidth: 2)
                            .background(
                                Circle()
                                    .fill(Color(red: 1, green: 0.76, blue: 0.98))
                                
                            )
                            .frame(width: 192, height: 192)
                            .overlay(
                                VStack {
                                    Text("6")
                                        .font(Font.system(size: 40, weight: .black, design: .rounded))
                                    
                                    Text("ciclos")
                                        .font(Font.system(size: 18, weight: .semibold, design: .rounded))
                                }
                                    .foregroundStyle(.white)
                            )
                        
                        
                        Image("SmallButton")
                            .frame(width: 52, height: 52)
                            .padding(.bottom, -8)
                            .overlay(
                                Image(systemName: "plus")
                                    .font(.system(size: 24, weight: .black, design: .rounded))
                                    .foregroundColor(Color(red: 1, green: 0.53, blue: 0.97))
                            )
                        
                        
                    }
                    
                    Text("2 min")
                        .font(.system(size: 20, weight: .medium, design: .rounded))
                        .foregroundColor(Color(red: 1, green: 0.53, blue: 0.97))
                }
                
                Spacer()
                    .frame(height: 128-81)
                
                
                VStack(spacing: 16) {
                    
                    
                    Image("InfoCardComponent")
                        .overlay(
                            HStack(alignment: .center ,spacing: 8) {
                                
                                Image(systemName: "info.circle")
                                    .font(.system(size: 30, weight: .medium, design: .rounded))
                                    .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.25))
                                
                                Typewriter("Escolha quantos ciclos deseja realizar")
                                    .font(
                                        Font.system(size: 14, weight: .medium, design: .rounded)
                                    )
                                    .multilineTextAlignment(.leading)
                                    .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
                                
                                
                            }.padding(8)
                            
                            
                        )
                    
                    Image("PinkButton")
                        .frame(width: 123, height: 92)
                        .padding(.bottom, -4)
                        .padding(.top, 4)
                        .overlay(
                            Image(systemName: "play.fill")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        )
                    
                }
                
                Spacer()
            }
            
        }
    }
}

#Preview {
    PlayerView()
}
