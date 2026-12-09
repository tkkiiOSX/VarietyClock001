import Foundation

enum ClockDisplayStyle: Equatable {
    case digital
    case analog
    case hexagonal
    case bouncing
    case ball
    case balloon

    var title: String {
        switch self {
        case .digital:
            return "デジタル時計"
        case .analog:
            return "アナログ時計"
        case .hexagonal:
            return "HexagonalClock"
        case .bouncing:
            return "Bouncing Clock"
        case .ball:
            return "BallClock"
        case .balloon:
            return "BalloonClock"
        }
    }

    var next: ClockDisplayStyle {
        switch self {
        case .digital:
            return .analog
        case .analog:
            return .hexagonal
        case .hexagonal:
            return .bouncing
        case .bouncing:
            return .ball
        case .ball:
            return .balloon
        case .balloon:
            return .digital
        }
    }
}

struct ClockData: Identifiable, Equatable {
    let id: UUID
    var name: String
    var utcOffsetHours: Int
    var uses24HourFormat: Bool
    var displayStyle: ClockDisplayStyle

    init(
        id: UUID = UUID(),
        name: String,
        utcOffsetHours: Int = 0,
        uses24HourFormat: Bool = true,
        displayStyle: ClockDisplayStyle = .digital
    ) {
        self.id = id
        self.name = name
        self.utcOffsetHours = utcOffsetHours
        self.uses24HourFormat = uses24HourFormat
        self.displayStyle = displayStyle
    }

    static func defaultClock() -> ClockData {
        ClockData(
            name: "時計1",
            utcOffsetHours: 9
        )
    }

    var timeZone: TimeZone {
        TimeZone(secondsFromGMT: utcOffsetHours * 60 * 60) ?? .current
    }

    var utcOffsetText: String {
        let sign = utcOffsetHours >= 0 ? "+" : "-"
        return "GMT\(sign)\(abs(utcOffsetHours))"
    }
}
