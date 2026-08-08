//
//  HaruFitApp.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 11/10/25.
//

import SwiftUI
import CoreText

@main
struct HaruFitApp: App {

    init() {
        Self.registerFonts()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }

    /// Registers the bundled Chillax fonts so `Font.custom` can resolve them.
    /// (The generated Info.plist has no UIAppFonts entry, so the .otf files
    /// would otherwise be bundled but never loaded.)
    private static func registerFonts() {
        let fontNames = ["Chillax-Regular", "Chillax-Medium", "Chillax-Semibold", "Chillax-Bold"]
        for name in fontNames {
            guard let url = Bundle.main.url(forResource: name, withExtension: "otf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}
