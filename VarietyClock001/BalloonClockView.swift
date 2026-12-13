import SwiftUI

struct BalloonClockView: View {
    let date: Date
    let timeZone: TimeZone
    let uses24HourFormat: Bool

    var body: some View {
        let values = clockValues
        let hourBallSize: CGFloat = uses24HourFormat ? 24 : 32

        HStack(alignment: .bottom, spacing: 6) {
            ZStack(alignment: .bottomLeading) {
                BalloonColumn(
                    title: "HH",
                    completedBallCount: values.completedHourBallCount,
                    activeBallNumber: values.activeHourBallNumber,
                    color: .blue,
                    progress: values.hourProgress,
                    ballSize: hourBallSize
                )

                if !uses24HourFormat {
                    MeridiemBall(title: values.isAM ? "AM" : "PM")
                        .offset(x: -8, y: -30)
                }
            }

                BalloonColumn(
                    title: "MM",
                    completedBallCount: values.completedMinuteBallCount,
                    activeBallNumber: values.activeMinuteBallNumber,
                    color: .green,
                    progress: values.minuteProgress,
                    ballSize: 16
            )

                BalloonColumn(
                    title: "SS",
                    completedBallCount: values.completedSecondBallCount,
                    activeBallNumber: values.activeSecondBallNumber,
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
        let elapsedHourIn12HourCycle = Double(hour % 12)
            + Double(minute) / 60
            + (Double(second) + secondFraction) / 3600
        let elapsedMinute = Double(minute)
            + (Double(second) + secondFraction) / 60
        let elapsedSecond = Double(second) + secondFraction
        let hourElapsedForDisplay = uses24HourFormat
            ? elapsedHour
            : elapsedHourIn12HourCycle
        func ballState(
            elapsed: Double,
            maximum: Int
        ) -> (completed: Int, active: Int?, progress: Double) {
            let current = Int(floor(elapsed))
            guard current > 0 else {
                return (0, nil, elapsed)
            }

            return (
                min(maximum, current - 1),
                current <= maximum ? current : nil,
                elapsed - Double(current)
            )
        }

        let hourState = ballState(
            elapsed: hourElapsedForDisplay,
            maximum: uses24HourFormat ? 24 : 12
        )
        let minuteState = ballState(elapsed: elapsedMinute, maximum: 60)
        let secondState = ballState(elapsed: elapsedSecond, maximum: 60)

        return BalloonClockValues(
            displayHour: uses24HourFormat
                ? hour
                : ((hour - 1 + 12) % 12 + 1),
            minute: minute,
            second: second,
            completedHourBallCount: hourState.completed,
            activeHourBallNumber: hourState.active,
            completedMinuteBallCount: minuteState.completed,
            activeMinuteBallNumber: minuteState.active,
            completedSecondBallCount: secondState.completed,
            activeSecondBallNumber: secondState.active,
            hourProgress: hourState.progress,
            minuteProgress: minuteState.progress,
            secondProgress: secondState.progress,
            isAM: hour < 12
        )
    }
}

private struct BalloonClockValues {
    let displayHour: Int
    let minute: Int
    let second: Int
    let completedHourBallCount: Int
    let activeHourBallNumber: Int?
    let completedMinuteBallCount: Int
    let activeMinuteBallNumber: Int?
    let completedSecondBallCount: Int
    let activeSecondBallNumber: Int?
    let hourProgress: Double
    let minuteProgress: Double
    let secondProgress: Double
    let isAM: Bool
}

private struct MeridiemBall: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 10, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: 30, height: 30)
            .background(.purple, in: Circle())
            .overlay {
                Circle()
                    .stroke(.white.opacity(0.85), lineWidth: 1)
            }
    }
}

private struct BalloonColumn: View {
    let title: String
    let completedBallCount: Int
    let activeBallNumber: Int?
    let color: Color
    let progress: Double
    let ballSize: CGFloat

    private let columnWidth: CGFloat = 96
    private let columnHeight: CGFloat = 260

    var body: some View {
        let normalizedProgress = min(max(progress, 0), 1)
        let completedCount = max(0, completedBallCount)
        let activeCount = activeBallNumber == nil ? 0 : 1
        let totalBallCount = completedCount + activeCount
        let gridSpacing: CGFloat = 2
        let rowHeight = ballSize + gridSpacing
        let maximumColumns = ballSize <= 18 ? 5 : 3
        let layoutPaddingRows = totalBallCount >= 40 ? 6 : 4
        let estimatedRows = max(
            1,
            totalBallCount == 0
                ? 1
                : Int(ceil(Double(totalBallCount)
                    / Double(maximumColumns))) + layoutPaddingRows
        )
        let widestRowWidth = CGFloat(maximumColumns) * ballSize
            + CGFloat(maximumColumns - 1) * gridSpacing

        // ボールが少ない時は小さく、多い時は行数に合わせて膨らませます。
        let balloonWidth = max(60, widestRowWidth + 16)
        let balloonHeight = max(
            90,
            CGFloat(estimatedRows) * rowHeight + 16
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

                    let packedCoordinates = packedCoordinates(
                        count: totalBallCount,
                        balloonWidth: balloonWidth,
                        balloonHeight: balloonHeight,
                        columnWidth: columnWidth,
                        ballSize: ballSize,
                        rowHeight: rowHeight,
                        gridSpacing: gridSpacing
                    )
                    let packedNumbers = shuffledNumbers(
                        count: completedCount,
                        seed: layoutSeed + completedCount * 97
                    )
                    let drawableCompletedCount = min(
                        completedCount,
                        packedCoordinates.count
                    )

                    ForEach(0..<drawableCompletedCount, id: \.self) { index in
                        let coordinate = packedCoordinates[index]

                        Circle()
                            .fill(color)
                            .overlay {
                                Circle()
                                    .stroke(.white.opacity(0.85), lineWidth: 1)
                            }
                            .frame(width: ballSize, height: ballSize)
                            .overlay {
                                Text("\(packedNumbers[index])")
                                    .font(
                                        .system(
                                            size: max(ballSize * 0.30, 7),
                                            weight: .bold,
                                            design: .rounded
                                        )
                                    )
                                    .foregroundStyle(.white)
                            }
                            .position(x: coordinate.x, y: coordinate.y)
                    }

                    if let activeBallNumber,
                       totalBallCount > completedCount,
                       packedCoordinates.indices.contains(completedCount) {
                        let destination = packedCoordinates[completedCount]
                        let entrance = CGPoint(
                            x: columnWidth / 2,
                            y: balloonHeight + ballSize / 2 + 8
                        )
                        let progress = CGFloat(normalizedProgress)
                        let easedProgress = 1 - pow(1 - progress, 1.12)
                        let boundaryWave = sin(progress * .pi * 2.5)
                            * min(balloonWidth * 0.12, 10)
                            * sin(progress * .pi)
                        let verticalWave = sin(progress * .pi * 4)
                            * 2
                            * sin(progress * .pi)
                        let coordinate = CGPoint(
                            x: entrance.x
                                + (destination.x - entrance.x) * easedProgress
                                + boundaryWave,
                            y: entrance.y
                                + (destination.y - entrance.y) * easedProgress
                                + verticalWave
                        )

                        Circle()
                            .fill(color.opacity(0.9))
                            .overlay {
                                Circle()
                                    .stroke(.white.opacity(0.9), lineWidth: 1)
                            }
                            .frame(width: ballSize, height: ballSize)
                            .overlay {
                                Text("\(activeBallNumber)")
                                    .font(
                                        .system(
                                            size: max(ballSize * 0.30, 7),
                                            weight: .bold,
                                            design: .rounded
                                        )
                                    )
                                    .foregroundStyle(.white)
                            }
                            .position(x: coordinate.x, y: coordinate.y)
                    }
                }
                .transaction { transaction in
                    transaction.animation = nil
                }
                .frame(width: columnWidth, height: balloonHeight)

                Rectangle()
                    .fill(color.opacity(0.75))
                    .frame(width: ballSize, height: 12)
                    .offset(y: 8)
            }
            .frame(width: columnWidth, height: columnHeight, alignment: .bottom)

            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(width: columnWidth)
    }

    private var layoutSeed: Int {
        switch title {
        case "HH": return 11
        case "MM": return 22
        default: return 33
        }
    }

    private func shuffledNumbers(count: Int, seed: Int) -> [Int] {
        guard count > 0 else {
            return []
        }

        var numbers = Array(1...count)
        var state = UInt64(abs(seed) + 1)

        if numbers.count > 1 {
            for index in stride(from: numbers.count - 1, through: 1, by: -1) {
                state = state &* 6_364_136_223_846_793_005
                    &+ 1_442_695_040_888_963_407
                let swapIndex = Int(state % UInt64(index + 1))
                numbers.swapAt(index, swapIndex)
            }
        }

        return numbers
    }

    private func packedCoordinates(
        count: Int,
        balloonWidth: CGFloat,
        balloonHeight: CGFloat,
        columnWidth: CGFloat,
        ballSize: CGFloat,
        rowHeight: CGFloat,
        gridSpacing: CGFloat
    ) -> [CGPoint] {
        guard count > 0 else {
            return []
        }

        let maximumColumns = ballSize <= 18 ? 5 : 3
        let layoutPaddingRows = count >= 40 ? 6 : 4
        let rowCount = max(
            1,
            Int(ceil(Double(max(count, 1)) / Double(maximumColumns)))
                + layoutPaddingRows
        )
        let contentHeight = CGFloat(rowCount) * rowHeight
        let topInset = max(2, (balloonHeight - contentHeight) / 2)
        let centerX = columnWidth / 2
        let centerY = balloonHeight * 0.52
        let verticalRadius = balloonHeight * 0.52
        let horizontalRadius = balloonWidth / 2
        var coordinates: [CGPoint] = []

        for row in 0..<rowCount where coordinates.count < count {
            let y = topInset + ballSize / 2 + CGFloat(row) * rowHeight
            let normalizedY = (y - centerY) / verticalRadius
            let ellipseFactor = sqrt(max(0, 1 - normalizedY * normalizedY))
            let availableHalfWidth = horizontalRadius * ellipseFactor
                - ballSize / 2
                - 3
            guard availableHalfWidth > 0 else {
                continue
            }

            let availableWidth = availableHalfWidth * 2
            let capacity = min(
                maximumColumns,
                max(
                    1,
                    Int(
                        floor(
                            (availableWidth + gridSpacing)
                                / (ballSize + gridSpacing)
                        )
                    )
                )
            )
            let remaining = count - coordinates.count
            let numberOfBalls = min(capacity, remaining)
            let rowWidth = CGFloat(numberOfBalls) * ballSize
                + CGFloat(numberOfBalls - 1) * gridSpacing
            let stagger = row.isMultiple(of: 2)
                ? 0
                : (ballSize + gridSpacing) * 0.25
            let startX = centerX - rowWidth / 2 + stagger
            let minX = centerX - availableHalfWidth + ballSize / 2
            let maxX = centerX + availableHalfWidth - ballSize / 2
            let adjustedStartX = min(
                max(startX, minX),
                maxX - rowWidth + ballSize
            )

            for column in 0..<numberOfBalls {
                coordinates.append(
                    CGPoint(
                        x: adjustedStartX
                            + CGFloat(column) * (ballSize + gridSpacing),
                        y: y
                    )
                )
            }
        }

        return coordinates
    }

    private func coordinatesForBalls(
        rowCounts: [Int],
        balloonWidth: CGFloat,
        balloonHeight: CGFloat,
        columnWidth: CGFloat,
        ballSize: CGFloat,
        rowHeight: CGFloat,
        gridSpacing: CGFloat
    ) -> [CGPoint] {
        let positions = positionsForBalls(
            rowCounts: rowCounts,
            ballSize: ballSize,
            rowHeight: rowHeight,
            gridSpacing: gridSpacing
        )
        let contentHeight = CGFloat(rowCounts.count) * rowHeight
            - gridSpacing
        let topInset = (balloonHeight - contentHeight) / 2
        let balloonOriginX = (columnWidth - balloonWidth) / 2
        let minimumDistance = ballSize + gridSpacing

        func baseCoordinate(
            for position: (row: Int, column: Int)
        ) -> CGPoint {
            let rowWidth = CGFloat(rowCounts[position.row]) * ballSize
                + CGFloat(rowCounts[position.row] - 1) * gridSpacing
            return CGPoint(
                x: balloonOriginX
                    + (balloonWidth - rowWidth) / 2
                    + CGFloat(position.column) * rowHeight
                    + ballSize / 2,
                y: topInset
                    + ballSize / 2
                    + CGFloat(rowCounts.count - 1 - position.row)
                        * rowHeight
            )
        }

        guard !positions.isEmpty else {
            return []
        }

        let center = CGPoint(
            x: columnWidth / 2,
            y: balloonHeight / 2
        )
        var coordinates = [center]

        for position in positions.dropFirst() {
            var coordinate = baseCoordinate(for: position)

            for _ in 0..<12 {
                var moved = false

                for existing in coordinates {
                    let deltaX = coordinate.x - existing.x
                    let deltaY = coordinate.y - existing.y
                    let distance = sqrt(deltaX * deltaX + deltaY * deltaY)

                    if distance < minimumDistance {
                        let directionX = distance > 0.1
                            ? deltaX / distance
                            : 0
                        let directionY = distance > 0.1
                            ? deltaY / distance
                            : 1
                        let adjustment = minimumDistance
                            - max(distance, 0.1)

                        coordinate.x += directionX * adjustment
                        coordinate.y += directionY * adjustment
                        moved = true
                    }
                }

                if !moved {
                    break
                }
            }

            coordinates.append(coordinate)
        }

        return coordinates
    }

    private func positionsForBalls(
        rowCounts: [Int],
        ballSize: CGFloat,
        rowHeight: CGFloat,
        gridSpacing: CGFloat
    ) -> [(row: Int, column: Int)] {
        let centerRow = CGFloat(rowCounts.count - 1) / 2
        let widestRow = rowCounts.max() ?? 1
        let widestRowWidth = CGFloat(widestRow) * ballSize
            + CGFloat(widestRow - 1) * gridSpacing

        var positions: [(row: Int, column: Int, distance: CGFloat)] = []

        for row in rowCounts.indices {
            let rowWidth = CGFloat(rowCounts[row]) * ballSize
                + CGFloat(rowCounts[row] - 1) * gridSpacing
            let rowCenterOffset = (widestRowWidth - rowWidth) / 2

            for column in 0..<rowCounts[row] {
                let x = rowCenterOffset
                    + CGFloat(column) * rowHeight
                    + ballSize / 2
                let y = CGFloat(row) * rowHeight + ballSize / 2
                let xDistance = x - widestRowWidth / 2
                let yDistance = y - centerRow * rowHeight - ballSize / 2
                let distance = xDistance * xDistance
                    + yDistance * yDistance

                positions.append((row, column, distance))
            }
        }

        return positions
            .sorted { first, second in
                if first.distance == second.distance {
                    return first.row < second.row
                }
                return first.distance < second.distance
            }
            .map { ($0.row, $0.column) }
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
