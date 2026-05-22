import SwiftUI
import SwiftData

struct ExerciseListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Exercise.name) private var allExercises: [Exercise]
    @State private var searchText = ""
    @State private var selectedCategory: ExerciseCategory?
    @State private var showCreateSheet = false

    var filteredExercises: [Exercise] {
        var results = allExercises
        if let category = selectedCategory {
            results = results.filter { $0.category == category }
        }
        if !searchText.isEmpty {
            results = results.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        return results
    }

    var groupedExercises: [ExerciseCategory: [Exercise]] {
        Dictionary(grouping: filteredExercises) { $0.category }
    }

    var body: some View {
        List {
            ForEach(ExerciseCategory.allCases, id: \.self) { category in
                if let exercises = groupedExercises[category], !exercises.isEmpty {
                    Section(category.rawValue) {
                        ForEach(exercises) { exercise in
                            NavigationLink(destination: ExerciseDetailView(exercise: exercise)) {
                                HStack {
                                    Image(systemName: category.iconName)
                                        .foregroundStyle(category.color)
                                    Text(exercise.name)
                                    if exercise.isPreset {
                                        Text("预设")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color(.tertiarySystemFill), in: Capsule())
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .searchable(text: $searchText, prompt: "搜索动作")
        .navigationTitle("动作库")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showCreateSheet = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showCreateSheet) {
            CreateExerciseView()
        }
        .overlay {
            if filteredExercises.isEmpty && !searchText.isEmpty {
                ContentUnavailableView.search(text: searchText)
            }
        }
    }
}
