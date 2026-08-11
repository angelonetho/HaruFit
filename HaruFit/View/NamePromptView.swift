//
//  NamePromptView.swift
//  HaruFit
//
//  Asks the user for their name (first launch) or lets them edit it later.
//  Reuses the session-ending content card (stretched taller) and holds the
//  question plus a dashed fill-in-the-blank line. Return saves; tap outside skips.
//

import SwiftUI

struct NamePromptView: View {

    @ObservedObject var store: UserProfileStore
    @Binding var isPresented: Bool

    @State private var draft: String = ""
    @FocusState private var isFieldFocused: Bool

    private let inkColor = Color(red: 0.31, green: 0.31, blue: 0.31)
    private let hintColor = Color(white: 0.72)

    var body: some View {
        ZStack {
            Color.white.opacity(0.90)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: skip)

            VStack(spacing: 8) {
                card
                    // 192pt is the white card height; +8pt covers the PNG's baked
                    // bottom shadow so the visible card is a true 192pt tall.
                    .frame(width: 361, height: 200)
                    .contentShape(Rectangle())
                    .onTapGesture { isFieldFocused = true }

                Text("Tap the screen to skip…")
                    .font(Font.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(inkColor)
                    .onTapGesture(perform: skip)
            }
        }
        .onAppear {
            AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_notifications_popup_window_pitch_shift_quirky")
            draft = store.name ?? ""
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                isFieldFocused = true
            }
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 14) {
                Image(systemName: "questionmark.circle")
                    .font(.system(size: 40, weight: .regular))
                    .foregroundStyle(hintColor)

                Typewriter(String(localized: "What's your name?"))
                    .font(Font.system(size: 22, weight: .medium, design: .rounded))
                    .foregroundStyle(inkColor)
            }

            DashedNameField(
                text: $draft,
                slotCount: UserProfileStore.maxNameLength,
                inkColor: inkColor,
                dashColor: hintColor,
                isFocused: $isFieldFocused
            )
            .onSubmit(save)
        }
        // 16pt from the white card edge: the card art carries ~8pt of shadow
        // margin inside the 361pt frame, so the content padding accounts for both.
        .padding(.horizontal, 24)
        .padding(.bottom, 8) // re-center within the white card, above the shadow
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .background(
            // Same card as SessionEndingView, nine-sliced so it stretches taller
            // without warping the corners, border, or bottom shadow.
            Image("ContentCardComponent")
                .resizable(
                    capInsets: EdgeInsets(top: 22, leading: 26, bottom: 26, trailing: 26),
                    resizingMode: .stretch
                )
        )
    }

    private func save() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_positive_item_unlocked_bright_bellish_04")

        store.save(name: draft)
        dismiss()
    }

    private func skip() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_cute_fluttered_impact")

        store.skip()
        dismiss()
    }

    private func dismiss() {
        isFieldFocused = false
        isPresented = false
    }
}

/// A row of dashes that fill in with characters left-to-right as the user types.
/// A transparent text field sitting on top captures the actual keyboard input.
private struct DashedNameField: View {

    @Binding var text: String
    let slotCount: Int
    let inkColor: Color
    let dashColor: Color
    var isFocused: FocusState<Bool>.Binding

    private let slotWidth: CGFloat = 25
    private let slotSpacing: CGFloat = 11

    var body: some View {
        let characters = Array(text)

        ZStack {
            // The next dash to be filled pulses like a cursor. Driven by the
            // timeline (not repeatForever) so the glow always follows the
            // current active slot as the user types, instead of sticking to
            // whichever slot was active first.
            TimelineView(.animation) { timeline in
                let seconds = timeline.date.timeIntervalSinceReferenceDate
                let phase = (sin(seconds * .pi / 1.2) + 1) / 2 // 0...1, ~2.4s cycle
                let activeOpacity = 0.5 + 0.5 * phase

                HStack(alignment: .bottom, spacing: slotSpacing) {
                    ForEach(0..<slotCount, id: \.self) { index in
                        slot(
                            character: index < characters.count ? characters[index] : nil,
                            dashOpacity: index == characters.count ? activeOpacity : 1.0
                        )
                    }
                }
            }

            TextField("", text: $text)
                .focused(isFocused)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .foregroundStyle(.clear)
                .tint(.clear)
                .accentColor(.clear)
                .onChange(of: text) { oldValue, newValue in
                    let cleaned = String(
                        newValue.replacingOccurrences(of: "\n", with: "").prefix(slotCount)
                    )
                    if cleaned != newValue {
                        text = cleaned
                        return
                    }
                    // Feedback only on single-character edits, so pasting or
                    // opening with a prefilled name stays silent.
                    let added = newValue.count == oldValue.count + 1 && oldValue.count < slotCount
                    let removed = newValue.count == oldValue.count - 1 && oldValue.count <= slotCount
                    if added || removed {
                        AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_bright_glass_double_tap")
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                }
        }
        .frame(height: 48)
    }

    private func slot(character: Character?, dashOpacity: Double) -> some View {
        ZStack(alignment: .bottom) {
            Capsule()
                .fill(dashColor)
                .frame(height: 2)
                .opacity(dashOpacity)

            if let character {
                Text(String(character))
                    .font(Font.system(size: 22, weight: .medium, design: .rounded))
                    .foregroundStyle(inkColor)
                    .padding(.bottom, 4)
            }
        }
        .frame(width: slotWidth, height: 48, alignment: .bottom)
    }
}

#Preview {
    NamePromptView(store: UserProfileStore(), isPresented: .constant(true))
}
