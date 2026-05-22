import Foundation
import SwiftData

@MainActor
final class PresetExerciseLoader {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    private struct PresetExerciseData: Codable {
        let name: String
        let category: String
        let muscleGroup: String?
    }

    func loadIfNeeded() throws {
        let descriptor = FetchDescriptor<Exercise>()
        let count = try context.fetchCount(descriptor)
        if count > 0 { return }

        guard let url = Bundle.main.url(forResource: "PresetExercises", withExtension: "json") else {
            throw LoadError.fileNotFound
        }

        let data = try Data(contentsOf: url)
        let presets = try JSONDecoder().decode([PresetExerciseData].self, from: data)

        for preset in presets {
            let exercise = Exercise(
                name: preset.name,
                category: ExerciseCategory(rawValue: preset.category) ?? .other,
                muscleGroup: preset.muscleGroup,
                isPreset: true
            )
            context.insert(exercise)
        }

        try context.save()
    }

    enum LoadError: LocalizedError {
        case fileNotFound

        var errorDescription: String? {
            "预设动作文件未找到"
        }
    }
}
