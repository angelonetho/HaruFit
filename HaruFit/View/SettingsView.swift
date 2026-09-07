//
//  SettingsView.swift
//  HaruFit
//
//  App-level preferences. These used to live at the bottom of the history
//  screen, which made a data screen half a settings screen; they belong to the
//  app, not to the practice log.
//

import SwiftUI

struct SettingsView: View {

    @ObservedObject private var reminders = ReminderStore.shared
    @ObservedObject private var ambient = AmbientSoundStore.shared
    private let health = HealthKitManager.shared

    @Environment(\.dismiss) private var dismiss

    @State private var healthConnected = HealthKitManager.shared.canWrite

    private let ink = Color.haruInk
    private let accent = Color.haruAccent

    /// Shared by the reminder switch and the time field so the two controls in
    /// that card line up on both edges. Wide enough for a 12-hour time.
    private static let controlWidth: CGFloat = 88

    var body: some View {
        ZStack {
            StripedBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    VStack(alignment: .leading, spacing: 12) {
                        sectionTitle(String(localized: "Sound"))
                        soundSection
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        sectionTitle(String(localized: "Daily reminder"))
                        reminderSection
                    }

                    healthSection

                    about
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .phoneSizedContent(limitHeight: false)
        }
    }

    private var header: some View {
        HStack {
            Text("Settings")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(ink)

            Spacer()

            CloseButton { dismiss() }
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 24, weight: .semibold, design: .rounded))
            .foregroundColor(ink)
    }

    private var soundSection: some View {
        Toggle(isOn: $ambient.isEnabled) {
            Text("Background music")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(ink)
        }
        .toggleStyle(HaruToggleStyle(trackWidth: Self.controlWidth))
        .haruCard()
    }

    private var reminderSection: some View {
        VStack(spacing: 12) {
            Toggle(isOn: $reminders.isEnabled) {
                Text("Remind me to breathe")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(ink)
            }
            .toggleStyle(HaruToggleStyle(trackWidth: Self.controlWidth))

            if reminders.isEnabled {
                HaruTimePicker(
                    time: Binding(get: { reminders.time }, set: { reminders.time = $0 }),
                    width: Self.controlWidth
                )
            }
        }
        .haruCard()
    }

    @ViewBuilder
    private var healthSection: some View {
        if health.isAvailable {
            VStack(alignment: .leading, spacing: 12) {
                sectionTitle(String(localized: "Apple Health"))

                VStack(alignment: .leading, spacing: 12) {
                    Text("Completed sessions are saved to Health as Mindful Minutes.")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(ink.opacity(0.6))
                        .fixedSize(horizontal: false, vertical: true)

                    if healthConnected {
                        Label {
                            Text("Connected")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                        } icon: {
                            Image(systemName: "checkmark.circle.fill")
                        }
                        .foregroundColor(accent)
                    } else {
                        Button {
                            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                            // The affirmative cue, as used for starting a
                            // session — not the dismiss cue the close buttons use.
                            AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_positive_item_unlocked_bright_bellish_04")
                            health.requestAuthorization { _ in
                                healthConnected = health.canWrite
                            }
                        } label: {
                            Text("Connect to Apple Health")
                                .haruPrimaryButton()
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .haruCard()
            }
        }
    }

    // MARK: - About

    private var about: some View {
        VStack(spacing: 4) {
            Text("Version \(appVersion) (\(buildNumber))")

            if let buildDate {
                Text("Updated on \(buildDate.formatted(date: .long, time: .omitted))")
            }

            Text(verbatim: "© \(copyrightYear) Angelo Andrioli Netho · Haru Studios")
        }
        // 0.8 rather than the lighter grey a footer usually gets: at 13pt this
        // is small text, which needs 4.5:1. This measures 4.81:1.
        .font(.system(size: 13, weight: .medium, design: .rounded))
        .foregroundColor(ink.opacity(0.8))
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
        .accessibilityElement(children: .combine)
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
    }

    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "—"
    }

    /// When this build was produced. Taken from the bundled Info.plist, since
    /// nothing records a release date for us.
    private var buildDate: Date? {
        guard let url = Bundle.main.url(forResource: "Info", withExtension: "plist") else { return nil }
        return try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
    }

    private var copyrightYear: String {
        let year = Foundation.Calendar.current.component(.year, from: buildDate ?? Date())
        return String(year)
    }
}

#Preview {
    SettingsView()
}
