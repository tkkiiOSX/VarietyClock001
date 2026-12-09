import SwiftUI

private enum BallClockColors {
    static let darkBlue = Color(red: 0.05, green: 0.20, blue: 0.55)
    static let lightBlue = Color(red: 0.35, green: 0.70, blue: 1.0)
    static let darkGreen = Color(red: 0.05, green: 0.40, blue: 0.18)
    static let lightGreen = Color(red: 0.40, green: 0.90, blue: 0.50)
    static let darkRed = Color(red: 0.55, green: 0.03, blue: 0.03)
    static let lightRed = Color(red: 1.0, green: 0.45, blue: 0.45)
}

struct BallClockView: View {
    let date: Date
    let timeZone: TimeZone
    let uses24HourFormat: Bool

    private let clockSize: CGFloat = 300
    private let center = CGPoint(x: 150, y: 150)

    var body: some View {
        let values = clockValues

        ZStack {
            Circle()
                .stroke(.primary.opacity(0.25), lineWidth: 2)
                .frame(width: 282, height: 282)

            Circle()
                .stroke(.green.opacity(0.75), lineWidth: 2)
                .frame(width: 210, height: 210)

            Circle()
                .stroke(.blue.opacity(0.75), lineWidth: 2)
                .frame(width: 138, height: 138)

            ForEach((1...60).filter { $0 <= values.completedSecond }, id: \.self) { second in
                BallOrbitBall(
                    text: "\(second)",
                    color: BallClockColors.darkRed,
                    progress: Double(second) / 60,
                    radius: 126,
                    center: center,
                    size: 28,
                    isCounterclockwise: false
                )
            }

            if values.activeSecond <= 60 {
                BallOrbitBall(
                    text: "\(values.activeSecond)",
                    color: BallClockColors.lightRed,
                    progress: values.activeSecondProgress
                        * (1 - Double(values.activeSecond) / 60),
                    radius: 126,
                    center: center,
                    size: 28,
                    isCounterclockwise: true
                )
            }

            if values.second > 0 {
                BallOrbitBall(
                    text: "\(values.second)",
                    color: .red,
                    progress: Double(values.second) / 60,
                    radius: 126,
                    center: center,
                    size: 28,
                    isCounterclockwise: false
                )
            }

            ForEach((1...60).filter { $0 <= values.completedMinute }, id: \.self) { minute in
                BallOrbitBall(
                    text: "\(minute)",
                    color: BallClockColors.darkGreen,
                    progress: Double(minute) / 60,
                    radius: 90,
                    center: center,
                    size: 26,
                    isCounterclockwise: false
                )
            }

            if values.activeMinute <= 60 {
                BallOrbitBall(
                    text: "\(values.activeMinute)",
                    color: BallClockColors.lightGreen,
                    progress: values.activeMinuteProgress
                        * (1 - Double(values.activeMinute) / 60),
                    radius: 90,
                    center: center,
                    size: 26,
                    isCounterclockwise: true
                )
            }

            if values.minute > 0 {
                BallOrbitBall(
                    text: "\(values.minute)",
                    color: .green,
                    progress: Double(values.minute) / 60,
                    radius: 90,
                    center: center,
                    size: 26,
                    isCounterclockwise: false
                )
            }

            if uses24HourFormat {
                ForEach((1...24).filter {
                    $0 <= values.completedHour
                }, id: \.self) { hour in
                    BallOrbitBall(
                        text: "\(hour)",
                        color: BallClockColors.darkBlue,
                        progress: Double(hour % 24) / 24,
                        radius: 54,
                        center: center,
                        size: 20,
                        isCounterclockwise: false
                    )
                }

                if values.activeHour <= 24 {
                    BallOrbitBall(
                        text: "\(values.activeHour)",
                        color: BallClockColors.lightBlue,
                        progress: values.activeHourProgress
                            * (1 - Double(values.activeHour % 24) / 24),
                        radius: 54,
                        center: center,
                        size: 20,
                        isCounterclockwise: true
                    )
                }

                if values.completedHour > 0 {
                    BallOrbitBall(
                        text: "\(values.completedHour)",
                        color: .blue,
                        progress: Double(values.completedHour % 24) / 24,
                        radius: 54,
                        center: center,
                        size: 20,
                        isCounterclockwise: false
                    )
                }
            } else {
                ForEach((1...12).filter {
                    $0 <= values.completedHour
                }, id: \.self) { hour in
                    BallOrbitBall(
                        text: "\(hour)",
                        color: BallClockColors.darkBlue,
                        progress: Double(hour % 12) / 12,
                        radius: 54,
                        center: center,
                        size: 24,
                        isCounterclockwise: false
                    )
                }

                if values.activeHour <= 12 {
                    BallOrbitBall(
                        text: "\(values.activeHour)",
                        color: BallClockColors.lightBlue,
                        progress: values.activeHourProgress
                            * (1 - Double(values.activeHour % 12) / 12),
                        radius: 54,
                        center: center,
                        size: 24,
                        isCounterclockwise: true
                    )
                }

                if values.completedHour > 0 {
                    BallOrbitBall(
                        text: "\(values.completedHour)",
                        color: .blue,
                        progress: Double(values.completedHour % 12) / 12,
                        radius: 54,
                        center: center,
                        size: 24,
                        isCounterclockwise: false
                    )
                }
            }

            if !uses24HourFormat {
                Circle()
                    .stroke(.purple.opacity(0.75), lineWidth: 2)
                    .frame(width: 58, height: 58)

                if values.isPM {
                    BallOrbitBall(
                        text: "PM",
                        color: .purple,
                        progress: 0.5,
                        radius: 24,
                        center: center,
                        size: 22,
                        isCounterclockwise: false
                    )
                } else {
                    BallOrbitBall(
                        text: "AM",
                        color: .orange,
                        progress: 0,
                        radius: 24,
                        center: center,
                        size: 22,
                        isCounterclockwise: false
                    )
                }
            }

            Circle()
                .fill(.primary)
                .frame(width: 8, height: 8)
                .position(center)
        }
        .frame(width: clockSize, height: clockSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("BallClock")
        .accessibilityValue("\(values.displayHour)時\(values.minute)分\(values.second)秒")
    }

    private var clockValues: ClockValues {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        let components = calendar.dateComponents(
            [.hour, .minute, .second, .nanosecond],
            from: date
        )
        let hour = components.hour ?? 0
        let minute = components.minute ?? 0
        let second = components.second ?? 0
        let nanosecond = components.nanosecond ?? 0
        let secondValue = Double(second) + Double(nanosecond) / 1_000_000_000
        let displayHour = uses24HourFormat
            ? hour
            : ((hour - 1 + 12) % 12 + 1)
        let hourNumber = uses24HourFormat
            ? (hour == 0 ? 24 : hour)
            : ((hour - 1 + 12) % 12 + 1)
        let hourProgress = (
            Double(hour % 12)
            + Double(minute) / 60
            + secondValue / 3600
        ) / 12
        let isHourReset = (uses24HourFormat && hour == 0)
            || (!uses24HourFormat && hour % 12 == 0)

        return ClockValues(
            displayHour: displayHour,
            minute: minute,
            second: second,
            completedSecond: min(second, 59),
            activeSecond: second + 1,
            activeSecondProgress: secondValue - Double(second),
            completedMinute: min(minute, 59),
            activeMinute: minute + 1,
            activeMinuteProgress: secondValue / 60,
            completedHour: isHourReset ? -1 : hourNumber,
            activeHour: isHourReset
                ? 1
                : (hourNumber == (uses24HourFormat ? 23 : 12)
                    ? (uses24HourFormat ? 24 : 1)
                    : hourNumber + 1),
            activeHourProgress: isHourReset ? 0 : hourProgress,
            hourCount: uses24HourFormat ? 24 : 12,
            hourProgress: hourProgress,
            isPM: hour >= 12
        )
    }
}

private struct ClockValues {
    let displayHour: Int
    let minute: Int
    let second: Int
    let completedSecond: Int
    let activeSecond: Int
    let activeSecondProgress: Double
    let completedMinute: Int
    let activeMinute: Int
    let activeMinuteProgress: Double
    let completedHour: Int
    let activeHour: Int
    let activeHourProgress: Double
    let hourCount: Int
    let hourProgress: Double
    let isPM: Bool
}

private struct BallOrbitBall: View {
    let text: String
    let color: Color
    let progress: Double
    let radius: CGFloat
    let center: CGPoint
    let size: CGFloat
    let isCounterclockwise: Bool

    var body: some View {
        Text(text)
            .font(.system(size: size * 0.38, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(color, in: Circle())
            .overlay {
                Circle()
                    .stroke(.white.opacity(0.9), lineWidth: 1.5)
            }
            .shadow(color: color.opacity(0.45), radius: 8)
            .position(orbitPoint)
    }

    private var orbitPoint: CGPoint {
        let direction = isCounterclockwise ? -1.0 : 1.0
        let angle = -Double.pi / 2
            + direction * progress.truncatingRemainder(dividingBy: 1) * 2 * Double.pi
        return CGPoint(
            x: center.x + cos(angle) * radius,
            y: center.y + sin(angle) * radius
        )
    }
}
