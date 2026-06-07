import SwiftUI

@MainActor
final class CourseSearchViewModel: ObservableObject {
    @Published var query = ""
    @Published var results: [CourseSummary] = []
    @Published var isLoading = false
    @Published var errorText: String?

    private let catalog: CourseCatalog
    private var task: Task<Void, Never>?

    init(catalog: CourseCatalog = OpenGolfAPIClient()) {
        self.catalog = catalog
    }

    /// Debounced-ish search: cancels any in-flight request before starting a new one.
    func search() {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        task?.cancel()
        guard q.count >= 2 else {
            results = []
            errorText = nil
            return
        }
        task = Task { [self, catalog] in
            isLoading = true
            errorText = nil
            defer { isLoading = false }
            do {
                let found = try await catalog.search(query: q)
                guard !Task.isCancelled else { return }
                results = found
                if found.isEmpty { errorText = "No courses found for “\(q)”." }
            } catch is CancellationError {
                // superseded by a newer query
            } catch {
                guard !Task.isCancelled else { return }
                results = []
                errorText = "Couldn't reach OpenGolfAPI. Check your connection."
            }
        }
    }
}

struct CourseSearchView: View {
    @StateObject private var model = CourseSearchViewModel()
    var onSelect: (CourseSummary) -> Void
    var onCancel: () -> Void

    var body: some View {
        NavigationStack {
            List {
                ForEach(model.results) { course in
                    Button { onSelect(course) } label: { CourseRow(course: course) }
                        .listRowBackground(Theme.card)
                }
                if model.results.isEmpty, !model.isLoading {
                    Text(model.errorText ?? "Search for the course you're playing.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                        .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Find a Course")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", action: onCancel).foregroundStyle(Theme.textSecondary)
                }
            }
            .searchable(text: $model.query, prompt: "Course or club name")
            .onChange(of: model.query) { _, _ in model.search() }
            .overlay {
                if model.isLoading { ProgressView().tint(Theme.accent) }
            }
        }
    }
}

struct CourseRow: View {
    let course: CourseSummary
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(course.name).font(.headline).foregroundStyle(Theme.textPrimary)
            HStack(spacing: 6) {
                if let loc = course.locationText { Text(loc) }
                if let h = course.holeCount { Text("· \(h) holes") }
                if let p = course.parTotal { Text("· Par \(p)") }
            }
            .font(.caption)
            .foregroundStyle(Theme.textSecondary)
        }
        .padding(.vertical, 4)
    }
}
