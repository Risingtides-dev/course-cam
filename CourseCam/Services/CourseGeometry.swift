import Foundation

/// Pure geospatial helpers — the math behind yardages and "which hole / on the
/// green" detection. No network, fully deterministic, unit-tested.
enum CourseGeometry {

    private static let earthRadiusMeters = 6_371_000.0
    private static let yardsPerMeter = 1.0936133

    /// Great-circle distance between two points, in yards (haversine).
    static func yards(from a: GeoPoint, to b: GeoPoint) -> Double {
        let lat1 = a.latitude * .pi / 180
        let lat2 = b.latitude * .pi / 180
        let dLat = (b.latitude - a.latitude) * .pi / 180
        let dLon = (b.longitude - a.longitude) * .pi / 180
        let h = sin(dLat / 2) * sin(dLat / 2)
              + cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2)
        let meters = 2 * earthRadiusMeters * asin(min(1, sqrt(h)))
        return meters * yardsPerMeter
    }

    /// Yards from a position to a hole's green (pin). Nil if the green isn't mapped yet.
    static func distanceToPin(from point: GeoPoint, hole: CourseHole) -> Int? {
        guard let green = hole.green else { return nil }
        return Int(yards(from: point, to: green).rounded())
    }

    /// Ray-casting point-in-polygon. `polygon` is a ring of points (latitude as
    /// the scan axis, longitude as the crossing axis); open or closed ring both work.
    static func contains(_ point: GeoPoint, polygon: [GeoPoint]) -> Bool {
        guard polygon.count >= 3 else { return false }
        var inside = false
        var j = polygon.count - 1
        for i in 0..<polygon.count {
            let pi = polygon[i]
            let pj = polygon[j]
            if (pi.latitude > point.latitude) != (pj.latitude > point.latitude) {
                let t = (point.latitude - pi.latitude) / (pj.latitude - pi.latitude)
                let lonAtCrossing = pi.longitude + t * (pj.longitude - pi.longitude)
                if point.longitude < lonAtCrossing { inside.toggle() }
            }
            j = i
        }
        return inside
    }

    /// Which hole (by number) a position falls within, given mapped green/fairway
    /// polygons. Used to auto-advance the hole during a round. Nil if none contain it.
    static func hole(containing point: GeoPoint, polygons: [Int: [GeoPoint]]) -> Int? {
        polygons.first { contains(point, polygon: $0.value) }?.key
    }
}
