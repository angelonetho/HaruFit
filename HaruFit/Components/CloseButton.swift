//
//  CloseButton.swift
//  HaruFit
//
//  The app's standard dismiss control: the card surface at button size with a
//  heavy X. Always sits in the trailing corner of a screen's header.
//

import SwiftUI

struct CloseButton: View {

    var accessibilityLabel: LocalizedStringKey = "Close"
    var action: () -> Void

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_cute_fluttered_impact")
            action()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31).opacity(0.5))
                .frame(width: 52, height: 52)
                .background(CardContainer(cornerRadius: 16))
        }
        .accessibilityLabel(Text(accessibilityLabel))
    }
}

#Preview {
    CloseButton {}
        .padding(16)
}
