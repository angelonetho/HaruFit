//
//  HistoryView.swift
//  HaruFit
//
//  The practice history screen: a month calendar of breathing days, a summary
//  of totals and a per-technique breakdown. Presented full screen rather than
//  as a sheet.
//

import SwiftUI

struct HistoryView: View {

    @ObservedObject private var store = StreakStore.shared

    @Environment(\.dismiss) private var dismiss

    @State private var visibleMonth = Date()

    private let ink = Color(red: 0.31, green: 0.31, blue: 0.31)
    private let accent = Color.haruAccent

    private let daySize: CGFloat = 32

    var body: some View {
        ZStack {
            StripedBackground()
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    // No section title here: "History" above it already names
                    // this content, and two stacked headings said the same
                    // thing twice.
                    calendar

                    VStack(alignment: .leading, spacing: 12) {
                        sectionTitle(String(localized: "Techniques"))
                        techniques
                    }
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .phoneSizedContent(limitHeight: false)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("History")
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

    // MARK: - Calendar

    private var calendar: some View {
        VStack(spacing: 16) {
            HStack {
                monthButton(months: -1, flipped: true, enabled: canShowPreviousMonth)
                    .accessibilityLabel(Text("Previous month"))

                Spacer()

                Text(monthTitle)
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .foregroundColor(ink)

                Spacer()

                monthButton(months: 1, flipped: false, enabled: canShowNextMonth)
                    .accessibilityLabel(Text("Next month"))
            }

            HStack(spacing: 0) {
                ForEach(Array(store.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundColor(ink.opacity(0.5))
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 17), count: 7), spacing: 12) {
                ForEach(store.monthDays(for: visibleMonth)) { day in
                    dayCell(day)
                }
            }

            if store.totalSessions > 0 {
                Divider().opacity(0.4)
                typedSummary(streakText)
            }
        }
        .haruCard()
    }

    /// There is no practice to show past the current month, so the calendar
    /// stops there rather than paging into empty future months.
    private var canShowNextMonth: Bool {
        Foundation.Calendar.current.compare(
            visibleMonth, to: Date(), toGranularity: .month
        ) == .orderedAscending
    }

    /// Going back stops at the first month with a session. With no sessions at
    /// all there is nothing to anchor to, and disabling both arrows would leave
    /// the calendar looking broken on a first run, so navigation stays open.
    private var canShowPreviousMonth: Bool {
        guard let first = store.firstRecordedMonth else { return true }
        return Foundation.Calendar.current.compare(
            visibleMonth, to: first, toGranularity: .month
        ) == .orderedDescending
    }

    private func monthButton(months: Int, flipped: Bool, enabled: Bool) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_bright_glass_double_tap")
            if let next = Foundation.Calendar.current.date(byAdding: .month, value: months, to: visibleMonth) {
                visibleMonth = next
            }
        } label: {
            Image("PinkArrow")
                .resizable()
                .frame(width: 15, height: 25)
                .rotationEffect(.degrees(flipped ? 180 : 0))
                .grayscale(enabled ? 0 : 1)
                .opacity(enabled ? 1 : 0.35)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .disabled(!enabled)
        .accessibilityHidden(!enabled)
    }

    private func dayCell(_ day: MonthDay) -> some View {
        ZStack {
            if day.date != nil {
                if day.isCompleted {
                    Image("PinkEllipse")
                        .resizable()
                        .frame(width: daySize, height: daySize)
                } else {
                    // A flat, near-invisible slot. The bevelled grey asset put
                    // 30 opaque pucks on the card and left its own numeral at
                    // ~1.9:1 contrast — heavy in bulk and unreadable up close.
                    Circle().fill(ink.opacity(0.06))
                }

                Text("\(day.dayNumber)")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(day.isCompleted ? .white : ink.opacity(0.75))
            }
        }
        // Neighbouring months keep the grid six weeks tall without an empty
        // band, but they recede so the month on show still reads as the month.
        .opacity(day.isOutsideMonth ? 0.3 : 1)
        .frame(width: daySize, height: daySize)
        .frame(maxWidth: .infinity)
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

    // MARK: - Summary

    /// A card footer. The finished sentence reserves the height so the typing
    /// fills it in instead of growing the card line by line.
    private func typedSummary(_ text: AttributedString) -> some View {
        summaryLine(Text(text))
            .opacity(0)
            .accessibilityHidden(true)
            .overlay(alignment: .topLeading) {
                summaryLine(Typewriter(text))
            }
    }

    private func summaryLine<Content: View>(_ content: Content) -> some View {
        content
            // Caption scale: the sentence closes the card, so it should read
            // lighter than the content it is summarising.
            .font(.system(size: 17, weight: .medium, design: .rounded))
            .foregroundColor(ink.opacity(0.8))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Closes the calendar: the pink run above it, said in words.
    private var streakText: AttributedString {
        let days = daysLabel(store.longestStreak)
        return highlighting(String(localized: "Your longest streak is \(days)."), [days])
    }

    /// Closes the technique list: the sum of the rows above it. "In total"
    /// keeps it from reading as a total for any single technique.
    private var totalText: AttributedString {
        let minutes = totalMinutesLabel
        let sessions = sessionsLabel(store.totalSessions)
        return highlighting(
            String(localized: "In total, you've breathed for \(minutes) across \(sessions)."),
            [minutes, sessions]
        )
    }

    private func highlighting(_ sentence: String, _ parts: [String]) -> AttributedString {
        var text = AttributedString(sentence)
        for part in parts {
            guard let range = text.range(of: part) else { continue }
            text[range].foregroundColor = accent
            text[range].font = .system(size: 17, weight: .bold, design: .rounded)
        }
        return text
    }

    // MARK: - Techniques, reminder, Health

    private var techniques: some View {
        Group {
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
                .haruCard()
            } else {
                VStack(spacing: 0) {
                    ForEach(store.techniqueTotals) { total in
                        HStack {
                            Text(total.title)
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(ink)
                            Spacer()
                            // Grey, not pink: a per-technique total is the
                            // least important number here and was competing
                            // with the streak at equal intensity. 3.74:1.
                            Text(minutesLabel(total.seconds))
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(ink.opacity(0.7))
                        }
                        .padding(.vertical, 12)
                        .accessibilityElement(children: .combine)

                        Divider().opacity(0.4)
                    }

                    typedSummary(totalText)
                        .padding(.top, 12)
                }
                // The rows carry 12pt of their own, so the card only adds the
                // remaining 4 at the top to land on the same 16pt inset as
                // every other card on the screen.
                .haruCard(EdgeInsets(top: 4, leading: 16, bottom: 16, trailing: 16))
            }
        }
    }

    // MARK: - Helpers

    private var monthTitle: String {
        visibleMonth.formatted(.dateTime.month(.wide))
    }

    private func daysLabel(_ days: Int) -> String {
        String(localized: "\(days) days")
    }

    private func sessionsLabel(_ sessions: Int) -> String {
        String(localized: "\(sessions) sessions")
    }

    /// The running total, which must be able to read zero.
    private var totalMinutesLabel: String {
        String(localized: "\(Int((store.totalSeconds / 60).rounded())) minutes")
    }

    /// A single technique's time, rounded up so a short session never reads as
    /// zero minutes against a row that clearly has sessions behind it.
    private func minutesLabel(_ seconds: TimeInterval) -> String {
        String(localized: "\(max(1, Int((seconds / 60).rounded()))) minutes")
    }
}

#Preview {
    HistoryView()
}
