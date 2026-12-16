import Foundation

struct TelegramInfo {

    static func detectDataCenter(fromProfilePhotoFileId fileId: String) -> String {
        guard let data = Data(base64Encoded: fileId), data.count > 4 else {
            return "Неизвестно"
        }

        let dcId = Int(data[4])

        switch dcId {
        case 1: return "DC1 — Майами (США)"
        case 2: return "DC2 — Амстердам (Нидерланды)"
        case 3: return "DC3 — Майами (США)"
        case 4: return "DC4 — Амстердам (Нидерланды)"
        case 5: return "DC5 — Сингапур"
        default: return "DC\(dcId)"
        }
    }

    private static let referencePoints: [(id: Int64, date: String)] = [
        (1_000_000, "2013-08"),
        (10_000_000, "2014-06"),
        (50_000_000, "2016-01"),
        (100_000_000, "2017-06"),
        (500_000_000, "2019-01"),
        (1_000_000_000, "2020-06"),
        (2_000_000_000, "2022-01"),
        (5_000_000_000, "2024-01")
    ]

    static func estimateRegistrationDate(userId: Int64) -> String {
        guard let lower = referencePoints.last(where: { $0.id <= userId }),
              let upper = referencePoints.first(where: { $0.id > userId }) else {
            if let first = referencePoints.first, userId < first.id {
                return first.date
            }
            if let last = referencePoints.last, userId >= last.id {
                return last.date
            }
            return "Неизвестно"
        }

        let fraction = Double(userId - lower.id) / Double(upper.id - lower.id)
        return interpolateDate(from: lower.date, to: upper.date, fraction: fraction)
    }

    private static func interpolateDate(
        from: String,
        to: String,
        fraction: Double
    ) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"

        guard let d1 = formatter.date(from: from),
              let d2 = formatter.date(from: to) else {
            return from
        }

        let interval = d2.timeIntervalSince(d1)
        let estimated = d1.addingTimeInterval(interval * fraction)
        return formatter.string(from: estimated)
    }
}
