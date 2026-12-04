import SwiftUI

struct DigitalClockView: View {
    let date: Date
    let timeZone: TimeZone
    let uses24HourFormat: Bool

    var body: some View {
        Text(
            date,
            format: Date.FormatStyle()
                .hour(
                    uses24HourFormat
                        ? .twoDigits(amPM: .omitted)
                        : .twoDigits(amPM: .abbreviated)
                )
                .minute(.twoDigits)
                .second(.twoDigits)
        )
        .font(.system(size: 48, weight: .medium, design: .rounded))
        .monospacedDigit()
        .environment(\.timeZone, timeZone)
    }
}

