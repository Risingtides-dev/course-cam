import Foundation

/// A golf course and its holes, as used across the app. Distinct from `Round`
/// (a *played* round) — a `Course` is the static venue: identity, location, and
/// per-hole par/handicap. Green/tee coordinates are optional because the
/// scorecard source (OpenGolfAPI) provides par/handicap but not geometry; the
/// coordinates are filled from OSM in a later pass.
struct Course: Identifiable, Hashable {
    let id: String
    let name: String
    let club: String?
    let city: String?
    let state: String?
    let location: GeoPoint?
    let holes: [CourseHole]

    var holeCount: Int { holes.count }
    var parTotal: Int { holes.reduce(0) { $0 + $1.par } }

    var locationText: String? {
        switch (city, state) {
        case let (city?, state?): return "\(city), \(state)"
        case let (city?, nil): return city
        case let (nil, state?): return state
        default: return nil
        }
    }
}

struct CourseHole: Identifiable, Hashable {
    var id: Int { number }
    let number: Int
    let par: Int
    let handicapIndex: Int?
    var yardage: Int? = nil
    var tee: GeoPoint? = nil      // filled from OSM later
    var green: GeoPoint? = nil    // filled from OSM later
}

/// Lightweight course hit from a search query (list rows, pickers).
struct CourseSummary: Identifiable, Hashable {
    let id: String
    let name: String
    let city: String?
    let state: String?
    let holeCount: Int?
    let parTotal: Int?
    let location: GeoPoint?

    var locationText: String? {
        switch (city, state) {
        case let (city?, state?): return "\(city), \(state)"
        case let (city?, nil): return city
        case let (nil, state?): return state
        default: return nil
        }
    }
}
