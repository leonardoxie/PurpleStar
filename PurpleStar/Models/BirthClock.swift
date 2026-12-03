import Foundation

/// The pickers represent civil fields, independent of the device's time zone.
enum BirthClock {
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }()

    static func offset(in zone: TimeZone, date: Date, time: Date?) -> Int? {
        var fields = calendar.dateComponents([.year, .month, .day], from: date)
        fields.hour = time.map { calendar.component(.hour, from: $0) } ?? 12
        fields.minute = time.map { calendar.component(.minute, from: $0) } ?? 0
        guard let wallTime = calendar.date(from: fields) else { return nil }
        var local = calendar
        local.timeZone = zone
        // Reject skipped spring-forward times. Use the first occurrence when clocks fall back.
        guard let instant = local.nextDate(after: wallTime.addingTimeInterval(-172_800), matching: fields,
                                          matchingPolicy: .strict, repeatedTimePolicy: .first) else { return nil }
        return zone.secondsFromGMT(for: instant) / 60
    }
}

extension BirthPlace {
    func offset(on date: Date, at time: Date?) -> Int? {
        guard let id = timeZoneId, let zone = TimeZone(identifier: id) else { return utcOffsetMinutes }
        return BirthClock.offset(in: zone, date: date, time: time)
    }
}
