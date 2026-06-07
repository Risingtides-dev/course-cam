import XCTest
@testable import CourseCam

final class CourseGeometryTests: XCTestCase {

    func testOneArcminuteOfLatitudeIsAboutANauticalMile() {
        let a = GeoPoint(latitude: 36.0, longitude: -121.0)
        let b = GeoPoint(latitude: 36.0 + 1.0 / 60.0, longitude: -121.0)
        // 1 arcminute of latitude ≈ 1 nautical mile ≈ 2025 yards.
        XCTAssertEqual(CourseGeometry.yards(from: a, to: b), 2025, accuracy: 20)
    }

    func testZeroDistance() {
        let a = GeoPoint(latitude: 10, longitude: 20)
        XCTAssertEqual(CourseGeometry.yards(from: a, to: a), 0, accuracy: 0.001)
    }

    func testDistanceIsSymmetric() {
        let a = GeoPoint(latitude: 40.0, longitude: -74.0)
        let b = GeoPoint(latitude: 40.01, longitude: -74.02)
        XCTAssertEqual(CourseGeometry.yards(from: a, to: b),
                       CourseGeometry.yards(from: b, to: a), accuracy: 0.001)
    }

    func testPointInPolygonSquare() {
        let square = [
            GeoPoint(latitude: 0, longitude: 0),
            GeoPoint(latitude: 0, longitude: 1),
            GeoPoint(latitude: 1, longitude: 1),
            GeoPoint(latitude: 1, longitude: 0),
        ]
        XCTAssertTrue(CourseGeometry.contains(GeoPoint(latitude: 0.5, longitude: 0.5), polygon: square))
        XCTAssertFalse(CourseGeometry.contains(GeoPoint(latitude: 1.5, longitude: 0.5), polygon: square))
        XCTAssertFalse(CourseGeometry.contains(GeoPoint(latitude: 0.5, longitude: 2.0), polygon: square))
    }

    func testDegeneratePolygonIsNeverInside() {
        XCTAssertFalse(CourseGeometry.contains(
            GeoPoint(latitude: 0, longitude: 0),
            polygon: [GeoPoint(latitude: 0, longitude: 0), GeoPoint(latitude: 1, longitude: 1)]))
    }

    func testHoleContainingDispatchesToTheRightPolygon() {
        let polys: [Int: [GeoPoint]] = [
            7: [GeoPoint(latitude: 0, longitude: 0), GeoPoint(latitude: 0, longitude: 1),
                GeoPoint(latitude: 1, longitude: 1), GeoPoint(latitude: 1, longitude: 0)],
        ]
        XCTAssertEqual(CourseGeometry.hole(containing: GeoPoint(latitude: 0.5, longitude: 0.5), polygons: polys), 7)
        XCTAssertNil(CourseGeometry.hole(containing: GeoPoint(latitude: 9, longitude: 9), polygons: polys))
    }

    func testDistanceToPinNilWhenGreenUnmapped() {
        let hole = CourseHole(number: 1, par: 4, handicapIndex: 5, yardage: 400)
        XCTAssertNil(CourseGeometry.distanceToPin(from: GeoPoint(latitude: 0, longitude: 0), hole: hole))
    }
}
