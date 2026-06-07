import XCTest
@testable import CourseCam

/// Decoding tests against a trimmed-but-real payload captured from the live
/// OpenGolfAPI (`GET /v1/courses/{id}`). Proves the wire DTO → domain mapping
/// survives the actual field names and the many extra keys we ignore.
final class OpenGolfDecodingTests: XCTestCase {

    private let courseJSON = """
    {
      "id": "fabcaa2f-08af-4278-b7d0-64effdcbb912",
      "osm_id": 615799003,
      "course_name": "Sandy Pebbles Golf Course",
      "club_name": "Sandy Pebbles Golf Course",
      "city": "Ahmeek",
      "state": "MI",
      "country": "United States",
      "latitude": 47.3149044,
      "longitude": -88.4127291,
      "holes_count": 18,
      "par_total": 36,
      "total_yardage": null,
      "year_built": 2002,
      "scorecard": [
        {"hole_number": 1, "par": 3, "handicap_index": 17},
        {"hole_number": 2, "par": 4, "handicap_index": 3},
        {"hole_number": 3, "par": 5, "handicap_index": 9},
        {"hole_number": 4, "par": 4, "handicap_index": 7},
        {"hole_number": 5, "par": 4, "handicap_index": 13},
        {"hole_number": 6, "par": 4, "handicap_index": 15},
        {"hole_number": 7, "par": 4, "handicap_index": 11},
        {"hole_number": 8, "par": 3, "handicap_index": 5},
        {"hole_number": 9, "par": 5, "handicap_index": 1}
      ]
    }
    """.data(using: .utf8)!

    private let searchJSON = """
    { "count": 1, "courses": [ {
        "id": "abc", "course_name": "Pebble Beach Golf Links",
        "city": "Pebble Beach", "state": "CA",
        "latitude": 36.5681, "longitude": -121.9498,
        "holes_count": 18, "par_total": 72
    } ] }
    """.data(using: .utf8)!

    func testDecodeCourseDetailToDomain() throws {
        let course = try JSONDecoder().decode(OGACourse.self, from: courseJSON).domain
        XCTAssertEqual(course.id, "fabcaa2f-08af-4278-b7d0-64effdcbb912")
        XCTAssertEqual(course.name, "Sandy Pebbles Golf Course")
        XCTAssertEqual(course.holes.count, 9)
        XCTAssertEqual(course.parTotal, 36)
        XCTAssertEqual(course.location?.latitude ?? 0, 47.3149044, accuracy: 1e-6)

        let ninth = course.holes.first { $0.number == 9 }
        XCTAssertEqual(ninth?.par, 5)
        XCTAssertEqual(ninth?.handicapIndex, 1)
    }

    func testDecodeSearchResponseToSummaries() throws {
        let summaries = try JSONDecoder().decode(OGASearchResponse.self, from: searchJSON).courses.map(\.summary)
        XCTAssertEqual(summaries.count, 1)
        XCTAssertEqual(summaries.first?.name, "Pebble Beach Golf Links")
        XCTAssertEqual(summaries.first?.locationText, "Pebble Beach, CA")
        XCTAssertEqual(summaries.first?.parTotal, 72)
    }
}
