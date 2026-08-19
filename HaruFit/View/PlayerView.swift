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
    
    let technique: BreathingTechnique

    @State private var cycles : Int

    @State private var customInhale: Double
    @State private var customHold: Double
    @State private var customExhale: Double
    @State private var customRest: Double

    var title: String { technique.title }

    init(technique: BreathingTechnique, presentPlayer: Binding<Bool>) {
        self.technique = technique
        self._presentPlayer = presentPlayer
        self._cycles = State(initialValue: technique.defaultCycles)
        self._customInhale = State(initialValue: technique.inhale)
        self._customHold = State(initialValue: technique.holdAfterInhale)
        self._customExhale = State(initialValue: technique.exhale)
        self._customRest = State(initialValue: technique.holdAfterExhale)
    }

    /// Width of the design box the player is laid out in, tracked so the
    /// breathing circle and its two buttons always fit on one row.
    @State private var containerWidth: CGFloat = HaruLayout.contentWidth

    /// 192pt at the design width, shrinking on narrower screens so the
    /// minus/plus buttons (52pt each) and their 24pt gaps still fit.
    private var maxCircleSize: CGFloat {
        max(128, min(192, containerWidth - 184))
    }
    private var minCircleSize: CGFloat { maxCircleSize / 2 }

    @State private var circleSize: CGFloat = 192
    @State private var circleOpacity: Double = 1.0
    
    private var previewSeconds: Int {
        let d = details
        let perCycle: Double = d.inhaleDuration + d.exhaleDuration + d.holdAfterInhaleDuration + d.holdAfterExhaleDuration
        return cycles * Int(perCycle)
    }
    
    @State private var showSessionEnding: Bool = false
    
    @State private var isRunning: Bool = false
    
    @State private var isPaused: Bool = false
    
    @State private var runner: SessionAudioManager?

    /// When the current session started, so the finished session can be stored
    /// with its real duration and handed to Health as a mindful session.
    @State private var sessionStart: Date?
    
    @State private var currentPhaseString: String = " "
    
    @State private var timerString: String = "00:00"
    
    @Binding var presentPlayer: Bool
    
    private var details: SessionDetails {
        if technique.isCustom {
            return SessionDetails(
                cycles: cycles,
                inhaleDuration: customInhale,
                exhaleDuration: customExhale,
                holdAfterInhaleDuration: customHold,
                holdAfterExhaleDuration: customRest
            )
        }
        return technique.details(cycles: cycles)
    }

    private var customConfigView: some View {
        VStack(spacing: 10) {
            phaseStepper(label: "Inhale", value: $customInhale, range: 1...10)
            phaseStepper(label: "Hold", value: $customHold, range: 0...10)
            phaseStepper(label: "Exhale", value: $customExhale, range: 1...10)
            phaseStepper(label: "Rest", value: $customRest, range: 0...10)
        }
        .padding(.horizontal, 24)
    }

    private func phaseStepper(label: LocalizedStringKey, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        HStack(spacing: 16) {
            Text(label)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
                .frame(width: 96, alignment: .leading)

            Spacer()

            Button(action: {
                if value.wrappedValue > range.lowerBound {
                    value.wrappedValue -= 1
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_bright_glass_double_tap")
                }
            }) {
                Image("SmallButton")
                    .frame(width: 40, height: 40)
                    .padding(.bottom, -8)
                    .overlay(
                        Image(systemName: "minus")
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundColor(value.wrappedValue <= range.lowerBound ? Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.25) : Color(red: 1, green: 0.53, blue: 0.97))
                    )
            }

            Text("\(Int(value.wrappedValue))s")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 1, green: 0.53, blue: 0.97))
                .frame(width: 34)

            Button(action: {
                if value.wrappedValue < range.upperBound {
                    value.wrappedValue += 1
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_bright_glass_double_tap")
                }
            }) {
                Image("SmallButton")
                    .frame(width: 40, height: 40)
                    .padding(.bottom, -8)
                    .overlay(
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .black, design: .rounded))
                            .foregroundColor(value.wrappedValue >= range.upperBound ? Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.25) : Color(red: 1, green: 0.53, blue: 0.97))
                    )
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(label))
        .accessibilityValue(Text("\(Int(value.wrappedValue)) seconds"))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                if value.wrappedValue < range.upperBound { value.wrappedValue += 1 }
            case .decrement:
                if value.wrappedValue > range.lowerBound { value.wrappedValue -= 1 }
            @unknown default:
                break
            }
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                StripedBackground()
                    .ignoresSafeArea()

                playerContent
                    .phoneSizedContent()

                if showSessionEnding {
                    SessionEndingView(presentPlayer: $presentPlayer)
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear { applyContainerWidth(proxy.size.width) }
            .onChange(of: proxy.size.width) { _, newValue in
                applyContainerWidth(newValue)
            }
        }
    }

    /// Keeps the circle sized to the window, but never resizes it mid-session —
    /// the diameter is being animated between phases at that point.
    private func applyContainerWidth(_ width: CGFloat) {
        containerWidth = min(width, HaruLayout.contentWidth)
        if !isRunning {
            circleSize = maxCircleSize
        }
    }

    /// Stores the finished session and mirrors it into Health.
    private func finishSession() {
        let end = Date()
        let start = sessionStart ?? end.addingTimeInterval(-Double(previewSeconds))
        sessionStart = nil

        StreakStore.shared.record(
            SessionRecord(
                date: end,
                techniqueId: technique.id,
                techniqueTitle: technique.title,
                cycles: cycles,
                duration: end.timeIntervalSince(start)
            )
        )

        let health = HealthKitManager.shared
        if health.hasBeenAsked {
            health.saveMindfulSession(start: start, end: end)
        } else {
            health.requestAuthorization { granted in
                guard granted else { return }
                health.saveMindfulSession(start: start, end: end)
            }
        }
    }

    private var playerContent: some View {
        VStack(alignment: .center ,spacing: 0) {
            
            ZStack {
                HStack() {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            presentPlayer = false
                            
                            AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_cute_fluttered_impact")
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
                    .accessibilityLabel(Text("Close session"))
                    
                    Spacer()
                }
                
                Text(title)
                    .font(
                        Font.system(size: 32, weight: .bold, design: .rounded)
                    )
                    .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
                
            }
            .padding(24)
            
            // Elastic: keeps the designed gap when there is room, collapses when
            // the window is shorter than an iPhone (iPadOS compatibility mode).
            Spacer(minLength: 8)
                .frame(maxHeight: 116)
            
            VStack(spacing: 8) {
                
                Text(currentPhaseString)
                    .font(.system(size: 24, weight: .medium, design: .rounded))
                    .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
                
                HStack(spacing: 24) {
                    Button(action: {
                        if (cycles - 1 != 0) {
                            self.cycles -= 1
                            
                            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                            AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_bright_glass_double_tap")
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
                    .accessibilityLabel(Text("Remove one cycle"))
                    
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
                                    Text("cycles")
                                        .font(Font.system(size: 18, weight: .semibold, design: .rounded))
                                }
                                .foregroundStyle(.white)
                                .transition(.opacity)
                            }
                        }
                    )
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text("Cycles"))
                    .accessibilityValue(Text("\(cycles)"))
                    
                    Button(action: {
                        self.cycles += 1
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_bright_glass_double_tap")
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
                    .accessibilityLabel(Text("Add one cycle"))
                    
                }
                
                Text(isRunning ? timerString : formatSecondsToMinutes(previewSeconds))
                    .font(.system(size: 20, weight: .medium, design: .rounded))
                    .foregroundColor(Color(red: 1, green: 0.53, blue: 0.97))
            }
            
            Spacer(minLength: 8)
                .frame(maxHeight: 47)
            
            VStack(spacing: 16) {
                
                if technique.isCustom {
                    if !isRunning {
                        customConfigView
                            .transition(.opacity)
                    }
                } else {
                    Image("InfoCardComponent")
                        .overlay(
                            HStack(alignment: .center ,spacing: 8) {
                                Image(systemName: "info.circle")
                                    .font(.system(size: 30, weight: .medium, design: .rounded))
                                    .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.25))
                                Typewriter(technique.patternText)
                                    .font(
                                        Font.system(size: 14, weight: .medium, design: .rounded)
                                    )
                                    .multilineTextAlignment(.leading)
                                    .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
                            }.padding(8)
                        )
                        .transition(.opacity)
                        .opacity(isRunning ? 0 : 1)
                }

                
                if (!isRunning) {
                    Button(action: {
                        AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_positive_item_unlocked_bright_bellish_04")
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        
                        withAnimation(.easeInOut(duration: 0.35)) {
                            isRunning = true
                        }
                        sessionStart = Date()
                        circleSize = minCircleSize
                        circleOpacity = 1.0
                        
                        timerString = "\(formatSecondsToMinutes(previewSeconds))"
                        
                        print("Start session")
                        
                        AudioManager.shared.stopBGM(duration: 0.25)
                        AudioManager.shared.prepareTick(named: "tick")
                        
                        runner = SessionAudioManager(
                            details: details,
                            onTick: { total, phase, left, cycle, totalTime in
                                
                                timerString = "\(formatSecondsToMinutes(totalTime - total))"
                            },
                            
                            onPhaseChange: { phase, cycle in
                                // Labels/animacoes por fase
                                
                                currentPhaseString = phase.displayName
                                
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
                                finishSession()
                                AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_bright_glass_double_tap")
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
                                    showSessionEnding = true
                                }
                            },
                            onPhaseCue: { phase in
                                switch phase {
                                case .inhale: AudioManager.shared.playSpecialSFX(named: "inhale", duration: details.inhaleDuration)
                                case .hold:   AudioManager.shared.playSpecialSFX(named: "pause", duration: details.holdAfterInhaleDuration)
                                case .exhale: AudioManager.shared.playSpecialSFX(named: "exhale", duration: details.exhaleDuration)
                                case .rest:   AudioManager.shared.playSpecialSFX(named: "pause", duration: details.holdAfterExhaleDuration)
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
                    .accessibilityLabel(Text("Start session"))
                } else {
                    if (isPaused) {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                isPaused.toggle()
                            }
                            
                            AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_positive_item_unlocked_bright_bellish_04")
                            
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
                        .accessibilityLabel(Text("Resume session"))
                    } else {
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                isPaused.toggle()
                            }
                            
                            AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_positive_item_unlocked_bright_bellish_04")
                            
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
                        .accessibilityLabel(Text("Pause session"))
                    }
                }
                
            }
            
            Spacer()
        }
    }
}

#Preview {
    PlayerView(technique: .relaxamento, presentPlayer: Binding.constant(true))
}

