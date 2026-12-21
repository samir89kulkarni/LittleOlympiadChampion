import SwiftUI

/// Explicit dependency container. Tests/previews can inject fake repositories.
struct AppDependencies {
    let questions: any QuestionRepository
    let progress: any ProgressRepository

    static let live = AppDependencies(
        questions: JSONQuestionRepository(),
        progress: UserDefaultsProgressRepository()
    )
}

private struct AppDependenciesKey: EnvironmentKey {
    static let defaultValue = AppDependencies.live
}

extension EnvironmentValues {
    var appDependencies: AppDependencies {
        get { self[AppDependenciesKey.self] }
        set { self[AppDependenciesKey.self] = newValue }
    }
}
