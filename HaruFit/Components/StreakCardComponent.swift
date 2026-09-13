//
//  StreakCardComponent.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 11/10/25.
//

import SwiftUI

struct StreakCardComponent: View {

    @ObservedObject private var store = StreakStore.shared

    /// Height of the card's content, as designed. The week strip and the
    /// headline sit inside deliberate breathing room rather than filling it.
    private static let contentHeight: CGFloat = 202

    private var streak: Int { store.currentStreak }

    /// Text before the gradient-styled number. Empty in English ("5 day
    /// streak"), populated in languages that lead with words ("Sequência de 5…").
    private var streakPrefix: String { String(localized: "streak.prefix", defaultValue: "") }

    /// Text after the number, plural-aware and locale-specific.
    private var daySuffix: String {
        streak == 1
            ? String(localized: "streak.suffix.singular", defaultValue: " day streak")
            : String(localized: "streak.suffix.plural", defaultValue: " days streak")
    }

    var body: some View {
        VStack {
            HStack {
                headline

                Spacer()
            }

            weekStrip
                .padding(.vertical, 10)
        }
        .frame(height: Self.contentHeight)
        .haruCard(cornerRadius: 16)
    }

    private var headline: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(streakPrefix)
                .font(Font.system(size: 24, weight: .semibold, design: .rounded))
                .foregroundColor(.haruInk)
            Text("\(streak)")
                .font(Font.custom("Chillax Bold", size: 24))
                .foregroundStyle(
                    LinearGradient(
                        stops: [
                            Gradient.Stop(color: Color.haruAccent, location: 0.00),
                            Gradient.Stop(color: Color(red: 1, green: 0.67, blue: 0.98), location: 1.00),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            Text(daySuffix)
                .font(Font.system(size: 24, weight: .semibold, design: .rounded))
                .foregroundColor(.haruInk)
        }
    }

    /// The seven days are pinned to the card's edges and share the slack
    /// between them, so the strip stays aligned with the headline on any
    /// screen width instead of keeping a gap sized for one device.
    private var weekStrip: some View {
        HStack(spacing: 0) {
            ForEach(Array(store.weekDays().enumerated()), id: \.element.id) { index, day in
                if index > 0 {
                    Spacer(minLength: 8)
                }

                DayCell(day: day)
            }
        }
    }
}

private struct DayCell: View {
    let day: StreakDay

    /// Shared size for both the completed and empty circle so they render
    /// identically and stay aligned regardless of the source asset's pixels.
    private let circleSize: CGFloat = 33

    var body: some View {
        VStack(spacing: 4) {
            Text(day.label)
                .font(Font.system(size: 24, weight: .black, design: .rounded))
                .foregroundColor(
                    Color.haruInk
                        .opacity(day.isToday ? 1.0 : 0.5)
                )

            ZStack {
                Image(day.isCompleted ? "PinkEllipse" : "GreyEllipse")
                    .resizable()
                    .frame(width: circleSize, height: circleSize)

                if day.isCompleted {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.white)
                        .font(Font.system(size: 16, weight: .bold, design: .rounded))
                }
            }
            .frame(width: circleSize, height: circleSize)
        }
    }
}

#Preview {
    StreakCardComponent()
        .padding(16)
}
