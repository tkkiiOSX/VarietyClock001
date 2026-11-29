import Foundation

struct ClockData: Identifiable, Equatable {
    let id: UUID
    var name: String
    var utcOffsetHours: Int
    var uses24HourFormat: Bool

    init(
        id: UUID = UUID(),
        name: String,
        utcOffsetHours: Int = 0,
        uses24HourFormat: Bool = true
    ) {
        self.id = id
        self.name = name
        self.utcOffsetHours = utcOffsetHours
        self.uses24HourFormat = uses24HourFormat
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
