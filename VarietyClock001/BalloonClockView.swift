import SwiftUI

struct BalloonClockView: View {
    let date: Date
    let timeZone: TimeZone
    let uses24HourFormat: Bool

    var body: some View {
        let values = clockValues
        let hourBallCount = uses24HourFormat ? 24 : 12
        let hourBallSize: CGFloat = uses24HourFormat ? 24 : 32

        HStack(alignment: .bottom, spacing: 6) {
            BalloonColumn(
                title: "HH",
                visibleBallCount: values.hourBallCount,
                color: .blue,
                progress: values.hourProgress,
                ballSize: hourBallSize
            )

            BalloonColumn(
                title: "MM",
                visibleBallCount: values.minuteBallCount,
                color: .green,
                progress: values.minuteProgress,
                ballSize: 16
            )

            BalloonColumn(
                title: "SS",
                visibleBallCount: values.secondBallCount,
                color: .red,
                progress: values.secondProgress,
                ballSize: 16
            )
        }
        .frame(width: 300, height: 300)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("BalloonClock")
        .accessibilityValue(
            "\(values.displayHour)時\(values.minute)分\(values.second)秒"
        )
    }

    private var clockValues: BalloonClockValues {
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

        let secondFraction = Double(nanosecond) / 1_000_000_000
        let elapsedHour = Double(hour)
            + Double(minute) / 60
            + (Double(second) + secondFraction) / 3600
        let elapsedMinute = Double(minute)
            + (Double(second) + secondFraction) / 60
        let elapsedSecond = Double(second) + secondFraction

        return BalloonClockValues(
            displayHour: uses24HourFormat
                ? hour
                : ((hour - 1 + 12) % 12 + 1),
            minute: minute,
            second: second,
            hourBallCount: min(
                uses24HourFormat ? 24 : 12,
                Int(floor(elapsedHour))
            ),
            minuteBallCount: min(60, Int(floor(elapsedMinute))),
            secondBallCount: min(60, Int(floor(elapsedSecond))),
            hourProgress: (
                Double(hour * 3600 + minute * 60 + second) + secondFraction
            ) / (24 * 3600),
            minuteProgress: (
                Double(minute * 60 + second) + secondFraction
            ) / (60 * 60),
            secondProgress: elapsedSecond / 60
        )
    }
}

private struct BalloonClockValues {
    let displayHour: Int
    let minute: Int
    let second: Int
    let hourBallCount: Int
    let minuteBallCount: Int
    let secondBallCount: Int
    let hourProgress: Double
    let minuteProgress: Double
    let secondProgress: Double
}

private struct BalloonColumn: View {
    let title: String
    let visibleBallCount: Int
    let color: Color
    let progress: Double
    let ballSize: CGFloat

    private let columnWidth: CGFloat = 96
    private let columnHeight: CGFloat = 260

    var body: some View {
        let normalizedProgress = min(max(progress, 0), 1)
        let visibleCount = max(0, visibleBallCount)

        let maximumColumns = ballSize <= 18 ? 5 : 3
        let columns = min(maximumColumns, max(1, visibleCount))
        let gridSpacing: CGFloat = 2
        let gridWidth = CGFloat(columns) * ballSize
            + CGFloat(columns - 1) * gridSpacing
        let rowHeight = ballSize + gridSpacing
        let rows = visibleCount == 0
            ? 1
            : (visibleCount + columns - 1) / columns

        // ボールが少ない時は小さく、多い時は行数に合わせて膨らませます。
        let balloonWidth = max(48, gridWidth + 8)
        let balloonHeight = max(
            70,
            CGFloat(rows) * rowHeight + 20
        )

        VStack(spacing: 4) {
            ZStack(alignment: .bottom) {
                ZStack {
                    BalloonShape()
                        .fill(color.opacity(0.16))
                        .overlay {
                            BalloonShape()
                                .stroke(color.opacity(0.8), lineWidth: 2)
                        }
                        .frame(width: balloonWidth, height: balloonHeight)

                    ForEach(0..<visibleCount, id: \.self) { index in
                        let row = index / columns
                        let column = index % columns
                        let x = (balloonWidth - gridWidth) / 2
                            + CGFloat(column) * rowHeight
                            + ballSize / 2
                        let y = balloonHeight - 18
                            - CGFloat(row) * rowHeight
                            - ballSize / 2

                        Circle()
                            .fill(color)
                            .overlay {
                                Circle()
                                    .stroke(.white.opacity(0.85), lineWidth: 1)
                            }
                            .frame(width: ballSize, height: ballSize)
                            .overlay {
                                Text("\(index + 1)")
                                    .font(
                                        .system(
                                            size: max(ballSize * 0.30, 7),
                                            weight: .bold,
                                            design: .rounded
                                        )
                                    )
                                    .foregroundStyle(.white)
                            }
                            .position(x: x, y: y)
                    }
                }
                .frame(width: columnWidth, height: balloonHeight)
                .offset(y: -CGFloat(normalizedProgress) * 35)

                Rectangle()
                    .fill(color.opacity(0.75))
                    .frame(width: 2, height: 12)
                    .offset(y: 8)
            }
            .frame(width: columnWidth, height: columnHeight, alignment: .bottom)

            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(width: columnWidth)
    }
}

private struct BalloonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let centerX = rect.midX
        let bottomY = rect.maxY
        var path = Path()

        path.move(to: CGPoint(x: centerX, y: bottomY))
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.height * 0.52),
            control1: CGPoint(x: rect.width * 0.22, y: rect.height * 0.96),
            control2: CGPoint(x: rect.minX, y: rect.height * 0.78)
        )
        path.addCurve(
            to: CGPoint(x: centerX, y: rect.minY),
            control1: CGPoint(x: rect.minX, y: rect.height * 0.12),
            control2: CGPoint(x: rect.width * 0.22, y: rect.minY)
        )
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.height * 0.52),
            control1: CGPoint(x: rect.width * 0.78, y: rect.minY),
            control2: CGPoint(x: rect.maxX, y: rect.height * 0.12)
        )
        path.addCurve(
            to: CGPoint(x: centerX, y: bottomY),
            control1: CGPoint(x: rect.maxX, y: rect.height * 0.78),
            control2: CGPoint(x: rect.width * 0.78, y: rect.height * 0.96)
        )
        path.closeSubpath()

        return path
    }
}
