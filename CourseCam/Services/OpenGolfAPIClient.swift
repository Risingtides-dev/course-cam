import Foundation

/// Read-only course catalog. OpenGolfAPI is the v0 backing: free, ODbL,
/// no API key. Same interface can later front a paid vendor (Maps4Golf, iGolf)
/// for fuller coverage + hole illustrations.
protocol CourseCatalog {
    func search(query: String) async throws -> [CourseSummary]
    func course(id: String) async throws -> Course
}

enum CourseCatalogError: Error, LocalizedError {
    case http(Int)
    var errorDescription: String? {
        switch self {
        case .http(let code): return "Course service returned HTTP \(code)."
        }
    }
}

/// Live client for https://api.opengolfapi.org/v1
/// Endpoints (verified against the live API):
///   GET /courses/search?q={query}   -> { count, courses: [course] }
///   GET /courses/{id}               -> course (with `scorecard: [{hole_number,par,handicap_index}]`)
struct OpenGolfAPIClient: CourseCatalog {
    var baseURL = URL(string: "https://api.opengolfapi.org/v1")!
    var session: URLSession = .shared

    func search(query: String) async throws -> [CourseSummary] {
        var comps = URLComponents(
            url: baseURL.appendingPathComponent("courses/search"),
            resolvingAgainstBaseURL: false
        )!
        comps.queryItems = [URLQueryItem(name: "q", value: query)]
        let (data, resp) = try await session.data(from: comps.url!)
        try Self.validate(resp)
        return try JSONDecoder().decode(OGASearchResponse.self, from: data).courses.map(\.summary)
    }

    func course(id: String) async throws -> Course {
        let url = baseURL.appendingPathComponent("courses/\(id)")
        let (data, resp) = try await session.data(from: url)
        try Self.validate(resp)
        return try JSONDecoder().decode(OGACourse.self, from: data).domain
    }

    private static func validate(_ resp: URLResponse) throws {
        guard let http = resp as? HTTPURLResponse else { return }
        guard (200..<300).contains(http.statusCode) else {
            throw CourseCatalogError.http(http.statusCode)
        }
    }
}

// MARK: - Wire DTOs (decode the raw OpenGolfAPI JSON, then map to the domain)

struct OGASearchResponse: Decodable {
    let count: Int
    let courses: [OGACourse]
}

/// Decodes the subset of OpenGolfAPI fields the app consumes. Unknown keys are
/// ignored by Codable, so the many extra fields in the real payload are dropped.
struct OGACourse: Decodable {
    let id: String
    let course_name: String?
    let club_name: String?
    let city: String?
    let state: String?
    let latitude: Double?
    let longitude: Double?
    let holes_count: Int?
    let par_total: Int?
    let scorecard: [OGAHole]?

    var location: GeoPoint? {
        guard let latitude, let longitude else { return nil }
        return GeoPoint(latitude: latitude, longitude: longitude)
    }

    private var displayName: String { course_name ?? club_name ?? "Unknown Course" }

    var domain: Course {
        Course(
            id: id,
            name: displayName,
            club: club_name,
            city: city,
            state: state,
            location: location,
            holes: (scorecard ?? []).map(\.domain)
        )
    }

    var summary: CourseSummary {
        CourseSummary(
            id: id,
            name: displayName,
            city: city,
            state: state,
            holeCount: holes_count,
            parTotal: par_total,
            location: location
        )
    }
}

struct OGAHole: Decodable {
    let hole_number: Int
    let par: Int
    let handicap_index: Int?

    var domain: CourseHole {
        CourseHole(number: hole_number, par: par, handicapIndex: handicap_index, yardage: nil)
    }
}
