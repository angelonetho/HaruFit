//
//  HistoryView.swift
//  HaruFit
//
//  The practice history: totals, a month-by-month calendar of breathing days,
//  a per-technique breakdown, and the daily reminder and Health settings.
//

import SwiftUI

struct HistoryView: View {

    @ObservedObject private var store = StreakStore.shared
    @ObservedObject private var reminders = ReminderStore.shared
    private let health = HealthKitManager.shared

    @Environment(\.dismiss) private var dismiss

    @State private var visibleMonth = Date()
    @State private var healthConnected = HealthKitManager.shared.canWrite

    private let ink = Color(red: 0.31, green: 0.31, blue: 0.31)
    private let accent = Color(red: 1, green: 0.53, blue: 0.97)

    var body: some View {
        ZStack {
            StripedBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    totals
                    calendar
                    techniques
                    reminderSection
                    healthSection
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .phoneSizedContent(limitHeight: false)
        }
    }

    // MARK: - Sections

    private var header: some View {
        HStack {
            Text("Your practice")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(ink)

            Spacer()

            Button {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_cute_fluttered_impact")
                dismiss()
            } label: {
                Image("SmallButton")
                    .resizable()
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundColor(ink.opacity(0.5))
                    )
            }
            .accessibilityLabel(Text("Close"))
        }
    }

    private var totals: some View {
        HStack(spacing: 12) {
            statTile(value: "\(store.totalSessions)", label: String(localized: "Sessions"))
            statTile(value: "\(Int((store.totalSeconds / 60).rounded()))", label: String(localized: "Minutes"))
            statTile(value: "\(store.longestStreak)", label: String(localized: "Best streak"))
        }
        .accessibilityElement(children: .combine)
    }

    private func statTile(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(Font.custom("Chillax Bold", size: 28))
                .foregroundColor(accent)
            Text(label)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(ink.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        // Fixed height so a two-line label ("Best streak" in some languages)
        // does not make its tile taller than the others.
        .frame(maxWidth: .infinity, minHeight: 92)
        .background(card)
    }

    private var calendar: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                monthButton(systemName: "chevron.left", months: -1)
                    .accessibilityLabel(Text("Previous month"))

                Spacer()

                Text(monthTitle)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(ink)

                Spacer()

                monthButton(systemName: "chevron.right", months: 1)
                    .accessibilityLabel(Text("Next month"))
            }

            HStack(spacing: 0) {
                ForEach(Array(store.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(ink.opacity(0.45))
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 6) {
                ForEach(store.monthDays(for: visibleMonth)) { day in
                    dayCell(day)
                }
            }
        }
        .padding(16)
        .background(card)
    }

    private func monthButton(systemName: String, months: Int) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            if let next = Foundation.Calendar.current.date(byAdding: .month, value: months, to: visibleMonth) {
                visibleMonth = next
            }
        } label: {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(accent)
                .frame(width: 32, height: 32)
        }
    }

    private func dayCell(_ day: MonthDay) -> some View {
        ZStack {
            if day.date != nil {
                Circle()
                    .fill(day.isCompleted ? accent : ink.opacity(0.08))
                Text("\(day.dayNumber)")
                    .font(.system(size: 13, weight: day.isToday ? .black : .medium, design: .rounded))
                    .foregroundColor(day.isCompleted ? .white : ink.opacity(day.isFuture ? 0.3 : 0.7))
            }
        }
        .frame(height: 34)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel(for: day))
        .accessibilityHidden(day.date == nil)
    }

    private func accessibilityLabel(for day: MonthDay) -> Text {
        guard let date = day.date else { return Text("") }
        let formatted = date.formatted(date: .long, time: .omitted)
        return day.isCompleted
            ? Text("\(formatted), practiced")
            : Text("\(formatted), no session")
    }

    private var techniques: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Techniques")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundColor(ink)

            if store.techniqueTotals.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("No sessions yet")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(ink)
                    Text("Breathe once and your history starts here.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(ink.opacity(0.6))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(card)
            } else {
                VStack(spacing: 0) {
                    ForEach(store.techniqueTotals) { total in
                        HStack {
                            Text(total.title)
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(ink)
                            Spacer()
                            Text(minutesLabel(total.seconds))
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(accent)
                        }
                        .padding(.vertical, 12)
                        .accessibilityElement(children: .combine)

                        if total.id != store.techniqueTotals.last?.id {
                            Divider().opacity(0.4)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .background(card)
            }
        }
    }

    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $reminders.isEnabled) {
                Text("Daily reminder")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(ink)
            }
            .tint(accent)

            if reminders.isEnabled {
                DatePicker(
                    selection: Binding(get: { reminders.time }, set: { reminders.time = $0 }),
                    displayedComponents: .hourAndMinute
                ) {
                    Text("Time")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundColor(ink.opacity(0.7))
                }
            }
        }
        .padding(16)
        .background(card)
    }

    @ViewBuilder
    private var healthSection: some View {
        if health.isAvailable {
            VStack(alignment: .leading, spacing: 12) {
                Text("Apple Health")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(ink)

                Text("Completed sessions are saved to Health as Mindful Minutes.")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(ink.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)

                if healthConnected {
                    Label {
                        Text("Connected")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                    } icon: {
                        Image(systemName: "checkmark.circle.fill")
                    }
                    .foregroundColor(accent)
                } else {
                    Button {
                        health.requestAuthorization { _ in
                            healthConnected = health.canWrite
                        }
                    } label: {
                        Text("Connect to Health")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 12).fill(accent)
                            )
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(card)
        }
    }

    // MARK: - Helpers

    private var card: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.white)
            .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
    }

    private var monthTitle: String {
        visibleMonth.formatted(.dateTime.month(.wide).year())
    }

    private func minutesLabel(_ seconds: TimeInterval) -> String {
        let minutes = max(1, Int((seconds / 60).rounded()))
        return String(localized: "\(minutes) min")
    }
}

#Preview {
    HistoryView()
}
