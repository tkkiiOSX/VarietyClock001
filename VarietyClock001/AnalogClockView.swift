import SwiftUI

struct AnalogClockView: View {
    let date: Date
    let timeZone: TimeZone
    private let clockSize: CGFloat = 190

    var body: some View {
        let components = calendar.dateComponents([.hour, .minute, .second], from: date)
        let hour = Double((components.hour ?? 0) % 12)
        let minute = Double(components.minute ?? 0)
        let second = Double(components.second ?? 0)

        ZStack {
            Circle()
                .fill(.background)
                .overlay {
                    Circle().stroke(.primary.opacity(0.25), lineWidth: 2)
                }

            ForEach(0..<12, id: \.self) { index in
                Capsule()
                    .fill(.primary.opacity(index % 3 == 0 ? 0.8 : 0.4))
                    .frame(
                        width: index % 3 == 0 ? 3 : 2,
                        height: index % 3 == 0 ? 14 : 8
                    )
                    .offset(y: -(clockSize / 2 - 16))
                    .rotationEffect(.degrees(Double(index) * 30))
            }

            ClockHand(length: clockSize * 0.27, width: 6, color: .primary)
                .rotationEffect(.degrees(hour * 30 + minute * 0.5))
            ClockHand(length: clockSize * 0.37, width: 4, color: .primary)
                .rotationEffect(.degrees(minute * 6 + second * 0.1))
            ClockHand(length: clockSize * 0.40, width: 2, color: .red)
                .rotationEffect(.degrees(second * 6))

            Circle().fill(.red).frame(width: 10, height: 10)
        }
        .frame(width: clockSize, height: clockSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("アナログ時計")
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}

private struct ClockHand: View {
    let length: CGFloat
    let width: CGFloat
    let color: Color

    var body: some View {
        Capsule()
            .fill(color)
            .frame(width: width, height: length)
            .offset(y: -length / 2)
    }
}

