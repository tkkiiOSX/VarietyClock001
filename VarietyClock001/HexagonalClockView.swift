import SwiftUI

struct HexagonalClockView: View {
    let date: Date
    let timeZone: TimeZone
    let uses24HourFormat: Bool
    private let clockSize: CGFloat = 300

    var body: some View {
        let components = calendar.dateComponents([.hour, .minute, .second], from: date)
        let hour = components.hour ?? 0

        let minute = components.minute ?? 0

        let second = components.second ?? 0

        let displayHour = uses24HourFormat ? hour : ((hour - 1 + 12) % 12 + 1)



        ZStack {
            HexagonShape().stroke(.red, lineWidth: 4).frame(width: 280, height: 280)
            HexagonShape().stroke(.green, lineWidth: 4).frame(width: 200, height: 200)
            HexagonShape().stroke(.blue, lineWidth: 4).frame(width: 120, height: 120)

            HexagonalHand(progress: progress(second, 60), radius: 140)
            HexagonalHand(progress: progress(minute, 60), radius: 100)
            HexagonalHand(
                progress: progress(displayHour, uses24HourFormat ? 24 : 12),
                radius: 60
            )

            HexagonalValueLabel(
                text: String(format: "%02d", second),
                color: .orange,
                progress: progress(second, 60),
                radius: 140
            )
            HexagonalValueLabel(
                text: String(format: "%02d", minute),
                color: .green,
                progress: progress(minute, 60),
                radius: 100
            )
            HexagonalValueLabel(
                text: String(format: "%02d", displayHour),
                color: .blue,
                progress: progress(displayHour, uses24HourFormat ? 24 : 12),
                radius: 60
            )

            Circle().fill(.yellow).frame(width: 14, height: 14)
        }
        .frame(width: clockSize, height: clockSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("HexagonalClock")
        .accessibilityValue("\(displayHour)時\(minute)分\(second)秒")
    }

    private func progress(_ value: Int, _ maximum: Int) -> Double {
        Double(value) / Double(maximum)
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}

private struct HexagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        polygonPath(in: rect, sides: 6)
    }
}

private struct HexagonalHand: View {
    let progress: Double
    let radius: CGFloat

    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let center = CGPoint(
                    x: geometry.size.width / 2,
                    y: geometry.size.height / 2
                )
                let endpoint = hexagonPoint(
                    progress: progress,
                    radius: radius,
                    center: center
                )
                path.move(to: center)
                path.addLine(to: endpoint)
            }
            .stroke(.white.opacity(0.8), lineWidth: 4)
        }
        .frame(width: 300, height: 300)
    }
}

private struct HexagonalValueLabel: View {
    let text: String
    let color: Color
    let progress: Double
    let radius: CGFloat

    var body: some View {
        GeometryReader { geometry in
            Text(text)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

                .frame(width: 76, height: 52)
                .background(color.opacity(0.35), in: Capsule())

                .overlay { Capsule().stroke(color, lineWidth: 2) }
                .position(

                    hexagonPoint(
                        progress: progress,

                        radius: radius,
                        center: CGPoint(

                            x: geometry.size.width / 2,
                            y: geometry.size.height / 2
                        )
                    )
                )
        }
        .frame(width: 300, height: 300)
    }
}

private func hexagonPoint(
    progress: Double,
    radius: CGFloat,
    center: CGPoint
) -> CGPoint {
    let normalized = progress.truncatingRemainder(dividingBy: 1)
    let segment = normalized * 6
    let startIndex = Int(segment.rounded(.down)) % 6
    let interpolation = segment - floor(segment)
    let startAngle = -Double.pi / 2 + Double(startIndex) * Double.pi / 3
    let endAngle = startAngle + Double.pi / 3

    let start = CGPoint(
        x: center.x + cos(startAngle) * radius,
        y: center.y + sin(startAngle) * radius
    )
    let end = CGPoint(
        x: center.x + cos(endAngle) * radius,
        y: center.y + sin(endAngle) * radius
    )

    return CGPoint(
        x: start.x + (end.x - start.x) * interpolation,
        y: start.y + (end.y - start.y) * interpolation
    )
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
