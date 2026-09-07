//
//  Palette.swift
//  HaruFit
//

import SwiftUI

extension Color {

    /// Body and heading colour.
    static let haruInk = Color(red: 0.31, green: 0.31, blue: 0.31)

    /// Brand pink, used for both fills and text.
    ///
    /// As text it measures 2.09:1 on white, and white on it measures the same,
    /// so it is below the 3:1 floor at every size in both directions. Darkening
    /// the same 304° hue to `#D500C7` reaches 4.51:1 and to `#FF33F1` reaches
    /// 3:1, but that is a deliberate pass of its own — the pink PNGs
    /// (PinkArrow, PinkEllipse, PinkButton) would have to be re-exported with
    /// it or the palette splits in two.
    static let haruAccent = Color(red: 1, green: 0.53, blue: 0.97)
}
