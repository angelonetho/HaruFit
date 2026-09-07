//
//  HaruToggleStyle.swift
//  HaruFit
//
//  The app's own switch, built from the shared sticker surface. Written as a
//  ToggleStyle rather than a bespoke control so it keeps the system's switch
//  semantics — VoiceOver still announces it as a switch and the standard
//  toggle gesture still works.
//

import SwiftUI

struct HaruToggleStyle: ToggleStyle {

    /// The track holds two knob widths, the proportion that reads as a switch
    /// on iOS. The knob is a rounded rect rather than a circle so it has room
    /// for something inside it later.
    var trackWidth: CGFloat = 68

    private let trackHeight: CGFloat = 32

    /// 2pt of track showing all the way round, the same margin the system
    /// switch leaves (27 in 31). At 26 the knob left a 3pt gap and read as
    /// floating inside the track rather than filling it.
    private let knobHeight: CGFloat = 28
    private let knobInset: CGFloat = 2

    /// Derived rather than fixed, so widening the track keeps the two-knob
    /// proportion instead of stretching the trail and turning it into a slider.
    private var knobWidth: CGFloat { trackWidth / 2 }

    /// One radius for every interactive surface in the app. SwiftUI clamps it
    /// to half the shortest side, so at these heights it resolves to a pill on
    /// its own — the same shape a Capsule would give, without a second rule.
    private let radius: CGFloat = 16

    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label

            Spacer()

            ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                // Pink rather than the system's green: a second hue would
                // double the palette, and green-for-on is the signature of the
                // very control this replaces.
                StickerSurface(shape: RoundedRectangle(cornerRadius: radius), fill: configuration.isOn ? .haruAction : .haruSlot)
                    .frame(width: trackWidth, height: trackHeight)

                StickerSurface(shape: RoundedRectangle(cornerRadius: radius), fill: AnyShapeStyle(Color.white))
                    .frame(width: knobWidth, height: knobHeight)
                    .padding(.horizontal, knobInset)
            }
            .frame(width: trackWidth, height: trackHeight)
            .contentShape(Rectangle())
            .onTapGesture {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_bright_glass_double_tap")
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    configuration.isOn.toggle()
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var on = true
    @Previewable @State var off = false

    VStack(spacing: 24) {
        Toggle("Ligado", isOn: $on)
        Toggle("Desligado", isOn: $off)
    }
    .font(.system(size: 16, weight: .medium, design: .rounded))
    .toggleStyle(HaruToggleStyle())
    .padding(16)
}
