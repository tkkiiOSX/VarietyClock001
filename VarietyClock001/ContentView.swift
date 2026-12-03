import SwiftUI

struct ContentView: View {
    @State private var clocks: [ClockData] = [.defaultClock()]

    var body: some View {
        NavigationStack {
            Group {
                if clocks.isEmpty {
                    ContentUnavailableView(
                        "時計がありません",
                        systemImage: "clock",
                        description: Text("右上の＋ボタンで時計を追加できます。")
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach($clocks) { $clock in
                                ClockCard(clock: $clock)
                            }
                            .onDelete(perform: deleteClocks)
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("時計")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: addClock) {
                        Label("時計を追加", systemImage: "plus")
                    }
                }
            }
        }
    }

    private func addClock() {
        clocks.append(ClockData(name: "時計\(clocks.count + 1)", utcOffsetHours: 9))
    }

    private func deleteClocks(at offsets: IndexSet) {
        clocks.remove(atOffsets: offsets)
    }
}

private struct ClockCard: View {
    @Binding var clock: ClockData

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(clock.name)
                    .font(.headline)

                Spacer()

                NavigationLink {
                    SettingDataA(clock: $clock)
                } label: {
                    Label("設定", systemImage: "gearshape")
                        .labelStyle(.iconOnly)
                }
                .accessibilityLabel("\(clock.name)の設定")
            }

            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                switch clock.displayStyle {
                case .digital:
                    DigitalClockView(
                        date: context.date,
                        timeZone: clock.timeZone,
                        uses24HourFormat: clock.uses24HourFormat
                    )
                case .analog:
                    AnalogClockView(date: context.date, timeZone: clock.timeZone)
                case .hexagonal:
                    HexagonalClockView(
                        date: context.date,
                        timeZone: clock.timeZone,
                        uses24HourFormat: clock.uses24HourFormat
                    )
                case .bouncing:
                    BouncingClockView(
                        date: context.date,
                        timeZone: clock.timeZone,
                        uses24HourFormat: clock.uses24HourFormat
                    )
                }
            }

            Text("\(clock.utcOffsetText)・\(clock.displayStyle.title)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}





private struct DigitalClockView: View {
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

private struct AnalogClockView: View {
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

private struct HexagonalClockView: View {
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

private struct BouncingClockView: View {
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

#Preview {
    ContentView()
}
