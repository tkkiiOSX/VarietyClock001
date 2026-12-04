import SwiftUI

struct BouncingClockView: View {
    let date: Date
    let timeZone: TimeZone
    let uses24HourFormat: Bool

    private let faceCenter = CGPoint(x: 150, y: 142.5)

    var body: some View {
        let components = calendar.dateComponents(
            [.hour, .minute, .second, .nanosecond],
            from: date
        )
        let hour = components.hour ?? 0
        let minute = components.minute ?? 0
        let second = components.second ?? 0
        let nanosecond = components.nanosecond ?? 0
        let displayHour = uses24HourFormat ? hour : ((hour - 1 + 12) % 12 + 1)
        let secondValue = Double(second) + Double(nanosecond) / 1_000_000_000
        let hourElapsedSeconds = calendar.dateInterval(of: .hour, for: date)
            .map { date.timeIntervalSince($0.start) } ?? 0
        let hourCycleDuration: TimeInterval = 60 * 60
        let hourCycleProgress = hourElapsedSeconds / hourCycleDuration
        let minuteCycleProgress = secondValue / 60
        let secondCycleProgress = Double(nanosecond) / 1_000_000_000

        ZStack {
            Color(red: 0.45, green: 0.45, blue: 0.47)

            VStack(spacing: 0) {
                Text("BOUNCING CLOCK")
                    .font(.system(size: 13, weight: .semibold))
                    .tracking(4)
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.top, 12)

                ZStack {
                    TwelveSidedClockShape()
                        .stroke(.orange, lineWidth: 2)
                        .frame(width: 230, height: 230)

                    BouncingHourLabels(center: faceCenter, radius: 115)

                    BouncingBall(
                        value: String(format: "%02d", displayHour),
                        color: .blue,
                        positions: orbitalPositions(
                            targetProgress: Double(hour % 12) / 12,
                            cycleProgress: hourCycleProgress,
                            radius: 98
                        )
                    )

                    BouncingBall(
                        value: String(format: "%02d", minute),
                        color: .green,
                        positions: orbitalPositions(
                            targetProgress: Double(minute) / 60,
                            cycleProgress: minuteCycleProgress,

                            radius: 98
                        )
                    )
                    BouncingBall(
                        value: String(format: "%02d", second),
                        color: .red,
                        positions: orbitalPositions(
                            targetProgress: Double(second) / 60,
                            cycleProgress: secondCycleProgress,
                            radius: 98
                        )
                    )
                }
                .frame(width: 300, height: 285)

                HStack(spacing: 18) {
                    BouncingLegendItem(color: .blue, title: "HH")
                    BouncingLegendItem(color: .green, title: "MM")
                    BouncingLegendItem(color: .red, title: "SS")
                }
                .padding(.bottom, 10)
            }
        }
        .frame(width: 300, height: 370)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Bouncing Clock")
        .accessibilityValue("\\(displayHour)時\\(minute)分\\(second)秒")
    }

    private func orbitalPositions(
        targetProgress: Double,
        cycleProgress: Double,
        radius: CGFloat
    ) -> [CGPoint] {
        let target = clockPoint(progress: targetProgress, radius: radius)

        return (0..<7).map { index in
            let trailProgress = triangleProgress(
                cycleProgress - Double(6 - index) * 0.015
            )
            return CGPoint(
                x: faceCenter.x + (target.x - faceCenter.x) * trailProgress,
                y: faceCenter.y + (target.y - faceCenter.y) * trailProgress
            )
        }
    }

    private func triangleProgress(_ progress: Double) -> CGFloat {
        let normalized = progress - floor(progress)
        let value = normalized <= 0.5
            ? normalized * 2
            : (1 - normalized) * 2
        return CGFloat(value)
    }

    private func clockPoint(progress: Double, radius: CGFloat) -> CGPoint {
        let angle = progress * 2 * Double.pi
        return CGPoint(
            x: faceCenter.x + sin(angle) * radius,
            y: faceCenter.y - cos(angle) * radius
        )
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}

private struct BouncingHourLabels: View {
    let center: CGPoint
    let radius: CGFloat

    var body: some View {
        ForEach(1...12, id: \.self) { hour in
            Text(String(hour))
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.9))
                .position(position(for: hour))
        }
        .frame(width: 300, height: 285)
    }

    private func position(for hour: Int) -> CGPoint {
        let angle = Double(hour % 12) / 12 * 2 * Double.pi
        return CGPoint(
            x: center.x + sin(angle) * radius,
            y: center.y - cos(angle) * radius
        )
    }
}


private struct BouncingBall: View {
    let value: String
    let color: Color
    let positions: [CGPoint]

    var body: some View {

        ZStack {
            ForEach(0..<positions.count, id: \.self) { index in
                Circle()
                    .fill(color.opacity(Double(index + 1) / Double(positions.count) * 0.12))
                    .frame(
                        width: 50 + CGFloat(index) * 8,

                        height: 50 + CGFloat(index) * 8
                    )
                    .blur(radius: 8)
                    .position(positions[index])

            }

            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))

                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(color, in: Circle())
                .overlay { Circle().stroke(.white.opacity(0.85), lineWidth: 1.5) }
                .shadow(color: color.opacity(0.85), radius: 14)
                .position(positions.last ?? CGPoint(x: 150, y: 180))
        }
        .frame(width: 300, height: 285)
    }
}

private struct BouncingLegendItem: View {
    let color: Color
    let title: String

    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.9))
        }
    }
}

private struct TwelveSidedClockShape: Shape {
    func path(in rect: CGRect) -> Path {
        polygonPath(in: rect, sides: 12)
    }
}

private func polygonPath(in rect: CGRect, sides: Int) -> Path {
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let radius = min(rect.width, rect.height) / 2
    var path = Path()

    for index in 0..<sides {
        let angle = -Double.pi / 2 + Double(index) * 2 * Double.pi / Double(sides)
        let point = CGPoint(
            x: center.x + cos(angle) * radius,
            y: center.y + sin(angle) * radius
        )

        if index == 0 {
            path.move(to: point)
        } else {
            path.addLine(to: point)
        }
    }

    path.closeSubpath()
    return path
}

