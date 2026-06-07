import Foundation
import CoreGraphics

/// Sample content so the whole app runs in the simulator with no backend,
/// camera, or course-data subscription. Replace with live services later.
enum MockData {

    // A standard par layout that sums to 72.
    static let parTemplate = [4, 4, 5, 3, 4, 4, 3, 5, 4,
                              4, 3, 4, 5, 4, 4, 3, 5, 4]

    static func yardage(forPar par: Int) -> Int {
        switch par {
        case 3: return Int.random(in: 150...210)
        case 5: return Int.random(in: 510...580)
        default: return Int.random(in: 360...450)
        }
    }

    static func makeShots(par: Int, strokes: Int) -> [Shot] {
        (0..<strokes).map { i in
            let type: ShotType
            if strokes == 1 { type = .putt }
            else if i == 0 { type = (par == 3 ? .approach : .drive) }
            else if i == strokes - 1 { type = .putt }
            else if i == strokes - 2 { type = .chip }
            else { type = .approach }

            var shot = Shot(strokeNumber: i + 1, type: type)
            switch type {
            case .drive:
                shot.distanceYards = Int.random(in: 250...300)
                shot.club = "Driver"
                shot.tracer = .traced
            case .approach:
                shot.distanceYards = Int.random(in: 120...190)
                shot.club = "Iron"
                shot.tracer = .traced
            default:
                break
            }
            return shot
        }
    }

    /// Builds an 18-hole round that lands exactly `over` strokes over par by
    /// distributing the deltas deterministically — no hand-summing required.
    static func makeRound(course: String, courseId: String?, date: Date, over: Int) -> Round {
        var deltas = [Int](repeating: 0, count: parTemplate.count)
        var remaining = over
        var idx = 0
        while remaining != 0 {
            let step = remaining > 0 ? 1 : -1
            deltas[idx % parTemplate.count] += step
            remaining -= step
            idx += 1
        }
        let holes = parTemplate.enumerated().map { i, par -> Hole in
            let strokes = max(1, par + deltas[i])
            return Hole(number: i + 1, par: par, yardage: yardage(forPar: par),
                        shots: makeShots(par: par, strokes: strokes))
        }
        return Round(courseName: course, courseId: courseId, date: date, holes: holes)
    }

    static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day)) ?? Date()
    }

    // MARK: Recent rounds (Home screen library)

    static let recentRounds: [Round] = [
        makeRound(course: "Pebble Beach", courseId: "pebble-beach", date: date(2024, 4, 28), over: 10),
        makeRound(course: "TPC Scottsdale", courseId: "tpc-scottsdale", date: date(2024, 4, 24), over: 4),
        makeRound(course: "Local Municipal", courseId: "local-muni", date: date(2024, 4, 20), over: 17),
    ]

    /// Seeded into the RoundStore on first launch so the library isn't empty.
    static var seedLibrary: [Round] { recentRounds }

    // MARK: The finished round shown on Round Complete

    /// Pinehurst No. 2 — 82 (+10), with a deliberate birdie on hole 6 so
    /// "Best Hole · Birdie on 6" matches the storyboard.
    static var pinehurst: Round {
        let deltas = [1, 0, 1, 0, 1, -1, 1, 0, 1,
                      1, 0, 1, 1, 0, 1, 1, 0, 1]   // sums to +10, only -1 is hole 6
        let holes = parTemplate.enumerated().map { i, par -> Hole in
            let strokes = max(1, par + deltas[i])
            return Hole(number: i + 1, par: par, yardage: yardage(forPar: par),
                        shots: makeShots(par: par, strokes: strokes))
        }
        var round = Round(courseName: "Pinehurst No. 2", courseId: "pinehurst-2",
                          date: date(2024, 4, 28), holes: holes)
        round.vlogDuration = 18 * 60 + 42   // 18:42
        return round
    }

    static let highlights: [Highlight] = [
        Highlight(title: "Birdie on 6", duration: 32, symbol: "flag.fill"),
        Highlight(title: "Long Drive", duration: 28, symbol: "figure.golf"),
        Highlight(title: "Clutch Putt", duration: 21, symbol: "scope"),
    ]

    // MARK: Live record screen context (Hole 7, Par 4 — per the storyboard)

    static let liveHoleNumber = 7
    static let liveHolePar = 4
    static let liveYardsToPin = 392
    static let liveClub = "Driver"

    /// Schematic shot positions for the hole mini-map (normalized 0...1).
    static let liveHoleShotDots: [CGPoint] = [
        CGPoint(x: 0.5, y: 0.92),
        CGPoint(x: 0.42, y: 0.6),
        CGPoint(x: 0.55, y: 0.34),
        CGPoint(x: 0.5, y: 0.16),
    ]
}
