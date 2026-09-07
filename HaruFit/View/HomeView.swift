//
//  HomeView.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 12/10/25.
//

import SwiftUI

struct HomeView: View {
    
    @State private var opacity = 0.0
    @State private var hideView = false
    @State private var circleSize: CGFloat = HomeView.revealDiameter
    @State private var showNamePrompt = false
    @State private var showHistory = false
    @State private var showSettings = false

    @ObservedObject private var profile = UserProfileStore.shared

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Wide enough to cover any window the app can be presented in, including
    /// a full-screen iPad.
    private static let revealDiameter: CGFloat = 2400

    @Binding var presentPlayer: Bool
    @Binding var selectedTechnique: BreathingTechnique

    private func openHistory() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_bright_glass_double_tap")
        showHistory = true
    }

    private func selectTechnique(_ technique: BreathingTechnique) {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()

        selectedTechnique = technique

        AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_positive_item_unlocked_bright_bellish_04")

        // The circle wipe is a full-screen motion effect; skip straight to the
        // player when the user has asked the system to reduce motion.
        guard !reduceMotion else {
            presentPlayer = true
            return
        }

        hideView = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            presentPlayer = true
        }
    }

    
    var body: some View {
        ZStack {
            StripedBackground()
                .ignoresSafeArea()
            
            ScrollView() {
                VStack(spacing: 24) {
                    // Top trailing is already the app's chrome corner — both
                    // the history and player screens close from there — so the
                    // one screen-level action Home has belongs in it too.
                    HStack(spacing: 12) {
                        WelcomeCardPillComponent(showNamePrompt: $showNamePrompt)
                            .frame(height: 48)

                        Button {
                            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                            AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_bright_glass_double_tap")
                            showSettings = true
                        } label: {
                            // SF Symbols take only size and weight from the
                            // font; `design: .rounded` would be ignored here.
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundColor(Color.haruInk.opacity(0.5))
                                .frame(width: 52, height: 52)
                                .background(StickerSurface(shape: RoundedRectangle(cornerRadius: 16), fill: AnyShapeStyle(Color.white)))
                        }
                        .accessibilityLabel(Text("Settings"))
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Your streak")
                                .font(
                                    Font.system(size: 24, weight: .semibold, design: .rounded)
                                )
                                .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31))

                            Spacer()

                            Button {
                                openHistory()
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "calendar")
                                    Text("History")
                                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                                }
                                .foregroundColor(.haruAccent)
                            }
                            .accessibilityLabel(Text("Your practice history"))
                        }
                        .padding(.horizontal, 5)

                        Button {
                            openHistory()
                        } label: {
                            StreakCardComponent()
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("Your practice history"))
                    }
                    .opacity(opacity)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Breathing techniques")
                            .font(
                                Font.system(size: 24, weight: .semibold, design: .rounded)
                            )
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31))
                            .padding(.horizontal, 5)
                        
                        LazyVStack(spacing: 16) {

                            ForEach(BreathingTechnique.presets) { technique in
                                Button() {
                                    selectTechnique(technique)
                                } label: {
                                    ContentCardComponent(
                                        imageName: technique.imageName,
                                        title: technique.title,
                                        description: technique.description
                                    )
                                }
                            }
                        }
                        .disabled(hideView)
                    }
                    .opacity(opacity)
                }
                .padding(16)
                .onAppear() {
                    
                    AmbientSoundStore.shared.startIfEnabled()

                    withAnimation(.easeInOut(duration: 0.7)) {
                        opacity = 1.0
                    }

                    // Wait for the home intro (pill slide-in + card fade-in) to
                    // settle before prompting, so the popup doesn't cut it off.
                    if !profile.hasBeenPrompted {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                            showNamePrompt = true
                        }
                    }
                }
                
            }
            .phoneSizedContent(limitHeight: false)
            
            LinearGradient(
                stops: [
                    Gradient.Stop(color: .white, location: 0.00),
                    Gradient.Stop(color: Color(red: 0.85, green: 0.85, blue: 0.85).opacity(0), location: 0.10),
                    Gradient.Stop(color: Color(red: 0.85, green: 0.85, blue: 0.85).opacity(0), location: 0.90),
                    Gradient.Stop(color: .white, location: 1.00),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
            .allowsHitTesting(false)
            .ignoresSafeArea()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .center) {
            if hideView {
                InvertedCircleView(width: $circleSize, height: $circleSize)
                    .allowsHitTesting(false)
                    .ignoresSafeArea()
            }
        }
        .overlay {
            if showNamePrompt {
                NamePromptView(store: profile, isPresented: $showNamePrompt)
                    .transition(.opacity)
            }
        }
        .fullScreenCover(isPresented: $showHistory) {
            HistoryView()
        }
        .fullScreenCover(isPresented: $showSettings) {
            SettingsView()
        }
        .animation(.easeInOut(duration: 0.3), value: showNamePrompt)
        .onChange(of: hideView) { oldValue, newValue in
            
            if newValue == true {
                
                let duration: TimeInterval = 1.0
                
                withAnimation(.easeInOut(duration: duration)) {
                    circleSize = newValue ? 0 : HomeView.revealDiameter
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                    
                    circleSize = HomeView.revealDiameter
                }
            }
            
        }
    }
}

#Preview {
    HomeView(presentPlayer: .constant(false), selectedTechnique: .constant(.equilibrio))
}
