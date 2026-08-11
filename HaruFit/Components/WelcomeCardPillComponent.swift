import SwiftUI

struct WelcomeCardPillComponent: View {
    @ObservedObject var store: UserProfileStore = .shared
    @Binding var showNamePrompt: Bool

    @State private var isVisible = false
    @State private var glow = false
    @State private var glowCount = 0

    @State private var textSize: CGSize = .zero

    private var message: String { store.greeting }

    var body: some View {
        GeometryReader { proxy in
            Image("Pill")
                .shadow(
                    color: glow
                    ? Color(red: 1, green: 0.53, blue: 0.97).opacity(0.5)
                    : Color(red: 1, green: 0.53, blue: 0.97).opacity(0.25),
                    radius: glow ? 4 : 0.5,
                    x: 0, y: 0
                )
                .overlay(
                    HStack {
                        Spacer()
                        Text(message)
                            .font(Font.custom("Chillax Medium", size: 20))
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31))
                            .frame(alignment: .trailing)
                            .padding()
                            .background(
                                GeometryReader { g in
                                    Color.clear
                                        .onAppear { textSize = g.size }
                                        .onChange(of: g.size) { _, newSize in
                                            textSize = newSize
                                        }
                                }
                            )
                    }
                )
                .offset(x: isVisible ? -685 + textSize.width : -proxy.size.width - 673)
                .animation(.easeOut(duration: 0.6), value: isVisible)
                .contentShape(Rectangle())
                .onTapGesture {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_positive_item_unlocked_bright_bellish_04")
                    showNamePrompt = true
                }
                .onAppear {
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        withAnimation {
                            isVisible = true
                        }
                    }
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                        blinkGlow(times: 2)
                    }
                }
        }
    }
    
    private func blinkGlow(times: Int) {
        guard glowCount < times * 2 else { return }
        
        withAnimation(.easeInOut(duration: 0.7)) {
            glow.toggle()
        }
        
        glowCount += 1
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            blinkGlow(times: times)
        }
    }
}

#Preview {
    WelcomeCardPillComponent(showNamePrompt: .constant(false))
}
