//
//  StreakCardComponent.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 11/10/25.
//

import SwiftUI

struct StreakCardComponent: View {

    @ObservedObject private var store = StreakStore.shared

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
        ZStack(alignment: .center) {
            Image("StreakCardComponent")
                .frame(width: 361, height: 234)
                .offset(y: 4)
            VStack {
                HStack {
                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        Text(streakPrefix)
                            .font(Font.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31))
                        Text("\(streak)")
                            .font(Font.custom("Chillax Bold", size: 24))
                            .foregroundStyle(
                                LinearGradient(
                                    stops: [
                                        Gradient.Stop(color: Color(red: 1, green: 0.53, blue: 0.97), location: 0.00),
                                        Gradient.Stop(color: Color(red: 1, green: 0.67, blue: 0.98), location: 1.00),
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        Text(daySuffix)
                            .font(Font.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31))
                    }

                    Spacer()
                }

                HStack(spacing: 16) {
                    ForEach(store.weekDays()) { day in
                        DayCell(day: day)
                    }
                }
                .padding(.vertical, 10)

            }
            .padding()
            .frame(width: 361, height: 234)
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
                    Color(red: 0.31, green: 0.31, blue: 0.31)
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
}
