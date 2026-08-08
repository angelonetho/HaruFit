//
//  PlayerView.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 12/10/25.
//

import SwiftUI

func formatSecondsToMinutes(_ seconds: Int) -> String {
    let minutes = seconds / 60
    let remainingSeconds = seconds % 60
    return String(format: "%d:%02d", minutes, remainingSeconds)
}

struct PlayerView: View {
    
    @State private var cycles : Int = 6
    @State private var minutes : Int = 2
    
    var title: String = "Sessão"
    
    private let maxCircleSize: CGFloat = 192
    private let minCircleSize: CGFloat = 96
    @State private var circleSize: CGFloat = 192
    @State private var circleOpacity: Double = 1.0
    
    private var previewSeconds: Int {
        cycles * Int((details.inhaleDuration + details.exhaleDuration + details.pauseDuration * 2))
    }
    
    @State private var showSessionEnding: Bool = false
    
    @State private var isRunning: Bool = false
    
    @State private var isPaused: Bool = false
    
    @State private var runner: SessionAudioManager?
    
    @State private var currentPhaseString: String = " "
    
    @State private var timerString: String = "00:00"
    
    @Binding var presentPlayer: Bool
    
    private var details: SessionDetails { SessionDetails(cycles: cycles, inhaleDuration: 4, exhaleDuration: 6, pauseDuration: 2) }
    
    var body: some View {
        ZStack {
            StripedBackground()
                .ignoresSafeArea()
            
            VStack(alignment: .center ,spacing: 0) {
                
                ZStack {
                    HStack() {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.4)) {
                                presentPlayer = false
                                
                                AudioManager.shared.playSFX(named: "Return")
                                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                                
                                runner?.stop()
                            }
                        }) {
                            Image("SmallButton")
                                .resizable()
                                .frame(width: 48, height: 48)
                                .padding(.bottom, -8)
                                .overlay(
                                    Image(systemName: "xmark")
                                        .font(.system(size: 16, weight: .medium, design: .rounded))
                                        .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.50))
                                    
                                )
                        }
                        
                        Spacer()
                    }
                    
                    Text(title)
                        .font(
                            Font.system(size: 32, weight: .bold, design: .rounded)
                        )
                        .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
                    
                }
                .padding(24)
                
                Spacer()
                    .frame(height: 116)
                
                VStack(spacing: 8) {
                    
                    Text(currentPhaseString)
                        .font(.system(size: 24, weight: .medium, design: .rounded))
                        .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
                    
                    HStack(spacing: 24) {
                        Button(action: {
                            if (cycles - 1 != 0) {
                                self.cycles -= 1
                                
                                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                                AudioManager.shared.playSFX(named: "SmallButtonFX")
                            }
                        }) {
                            Image("SmallButton")
                                .frame(width: 52, height: 52)
                                .padding(.bottom, -8)
                                .overlay(
                                    Image(systemName: "minus")
                                        .font(.system(size: 24, weight: .black, design: .rounded))
                                        .foregroundColor(cycles == 1 ? Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.25) : Color(red: 1, green: 0.53, blue: 0.97))
                                    
                                )
                        }
                        .opacity(isRunning ? 0 : 1)
                        
                        ZStack {
                            Circle()
                                .fill(Color(red: 1, green: 0.76, blue: 0.98))
                                .frame(width: circleSize, height: circleSize)
                                .opacity(circleOpacity)
                            
                            Circle()
                                .strokeBorder(Color(red: 1, green: 0.53, blue: 0.97, opacity: 0.5), lineWidth: 2)
                                .frame(width: maxCircleSize, height: maxCircleSize)
                        }
                        .frame(width: maxCircleSize, height: maxCircleSize)
                        .overlay(
                            Group {
                                if !isRunning {
                                    VStack {
                                        Text("\(cycles)")
                                            .font(Font.system(size: 40, weight: .black, design: .rounded))
                                        Text("ciclos")
                                            .font(Font.system(size: 18, weight: .semibold, design: .rounded))
                                    }
                                    .foregroundStyle(.white)
                                    .transition(.opacity)
                                }
                            }
                        )
                        
                        Button(action: {
                            self.cycles += 1
                            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                            AudioManager.shared.playSFX(named: "SmallButtonFX")
                        }) {
                            Image("SmallButton")
                                .frame(width: 52, height: 52)
                                .padding(.bottom, -8)
                                .overlay(
                                    Image(systemName: "plus")
                                        .font(.system(size: 24, weight: .black, design: .rounded))
                                        .foregroundColor(Color(red: 1, green: 0.53, blue: 0.97))
                                )
                        }
                        .opacity(isRunning ? 0 : 1)
                        
                    }
                    
                    Text(isRunning ? timerString : formatSecondsToMinutes(previewSeconds))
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
                        .transition(.opacity)
                        .opacity(isRunning ? 0 : 1)
                    
                    
                    if (!isRunning) {
                        Button(action: {
                            AudioManager.shared.playSFX(named: "MenuButtonSound")
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            
                            withAnimation(.easeInOut(duration: 0.35)) {
                                isRunning = true
                            }
                            circleSize = minCircleSize
                            circleOpacity = 1.0
                            
                            timerString = "\(formatSecondsToMinutes(previewSeconds))"
                            
                            print("Start session")
                            
                            AudioManager.shared.stopBGM(duration: 0.25)
                            AudioManager.shared.prepareTick(named: "tick")
                            
                            runner = SessionAudioManager(
                                details: SessionDetails(cycles: self.cycles, inhaleDuration: 4, exhaleDuration: 6, pauseDuration: 2),
                                onTick: { total, phase, left, cycle, totalTime in
                                    
                                    timerString = "\(formatSecondsToMinutes(totalTime - total))"
                                },
                                
                                onPhaseChange: { phase, cycle in
                                    // Labels/animacoes por fase
                                    
                                    currentPhaseString = phase.rawValue
                                    
                                    let duration: Double
                                    switch phase {
                                    case .inhale:
                                        duration = Double(details.inhaleDuration)
                                        withAnimation(.easeInOut(duration: duration)) {
                                            circleSize = maxCircleSize
                                            circleOpacity = 1.0
                                        }
                                    case .exhale:
                                        duration = Double(details.exhaleDuration)
                                        withAnimation(.easeInOut(duration: duration)) {
                                            circleSize = minCircleSize
                                            circleOpacity = 0.35
                                        }
                                    case .hold, .rest:
                                        // Mantém tamanho e opacidade atuais durante a pausa
                                        break
                                    }
                                },
                                onComplete: {
                                    StreakStore.shared.recordCompletion()
                                    AudioManager.shared.playSFX(named: "SmallButtonFX")
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
                                        showSessionEnding = true
                                    }
                                },
                                onPhaseCue: { phase in
                                    switch phase {
                                    case .inhale: AudioManager.shared.playSpecialSFX(named: "inhale", duration: 4)
                                    case .hold: AudioManager.shared.playSpecialSFX(named: "pause", duration: 2)
                                    case .exhale: AudioManager.shared.playSpecialSFX(named: "exhale", duration: 6)
                                    case .rest:   AudioManager.shared.playSpecialSFX(named: "pause", duration: 2)
                                    }
                                },
                                onTickPulse: {
                                    AudioManager.shared.playTickPulse()
                                }
                            )
                            
                            runner?.start()
                        }) {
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
                    } else {
                        if (isPaused) {
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    isPaused.toggle()
                                }
                                
                                AudioManager.shared.playSFX(named: "MenuButtonSound")
                                
                                runner?.resumeSession()
                            }) {
                                Image("PinkButton")
                                    .frame(width: 123, height: 92)
                                    .padding(.bottom, -4)
                                    .padding(.top, 4)
                                    .overlay(
                                        Image(systemName: "play.fill")
                                            .font(.system(size: 32, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                    )
                                    .transition(.opacity)
                            }
                        } else {
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    isPaused.toggle()
                                }
                                
                                AudioManager.shared.playSFX(named: "MenuButtonSound")
                                
                                runner?.pauseSession()
                            }) {
                                Image("PinkButton")
                                    .frame(width: 123, height: 92)
                                    .padding(.bottom, -4)
                                    .padding(.top, 4)
                                    .overlay(
                                        Image(systemName: "pause.fill")
                                            .font(.system(size: 32, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                    )
                                    .transition(.opacity)
                            }
                        }
                    }
                    
                }
                
                Spacer()
            }
            
            if (showSessionEnding) {
                SessionEndingView(presentPlayer: $presentPlayer)
                    .transition(.opacity)
            }
            
        }
    }
}

#Preview {
    PlayerView(presentPlayer: Binding.constant(true))
}

