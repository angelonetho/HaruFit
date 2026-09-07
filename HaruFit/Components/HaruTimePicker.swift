//
//  HaruTimePicker.swift
//  HaruFit
//
//  A time field in the app's own language: a capsule showing the time, with
//  the system's compact DatePicker laid invisibly over it. The popup, the
//  keyboard entry and the accessibility all stay native; only the chrome is
//  ours.
//

import SwiftUI

struct HaruTimePicker: View {

    @Binding var time: Date

    /// Set to line the capsule up with another control in the same card.
    var width: CGFloat?

    @State private var isPresented = false

    private let ink = Color(red: 0.31, green: 0.31, blue: 0.31)

    var body: some View {
        HStack {
            Text("Time")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(ink.opacity(0.7))

            Spacer()

            Button {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_bright_glass_double_tap")
                isPresented = true
            } label: {
                capsule
            }
            .accessibilityLabel(Text("Time"))
            .accessibilityValue(Text(display))
            // The compact style is an inline editable field, not a popup, and
            // its invisible segments swallow stray taps. A wheel in a popover
            // is the picker people expect from a field like this.
            .popover(isPresented: $isPresented) {
                DatePicker("", selection: $time, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(width: 260, height: 180)
                    .presentationCompactAdaptation(.popover)
            }
        }
    }

    private var display: String {
        time.formatted(date: .omitted, time: .shortened)
    }

    private var capsule: some View {
        Text(display)
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            // Quieter than full ink without dropping to the 0.5 of the close
            // glyph — this is the setting's value, not an icon.
            .foregroundColor(ink.opacity(0.7))
            .frame(width: width, height: 32)
            .padding(.horizontal, width == nil ? 18 : 0)
            .background(StickerSurface(shape: RoundedRectangle(cornerRadius: 16), fill: .haruSlot))
    }
}

#Preview {
    @Previewable @State var time = Date()

    HaruTimePicker(time: $time)
        .padding(16)
}
