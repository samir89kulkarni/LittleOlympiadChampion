import Foundation

struct JSONQuestionRepository: QuestionRepository {
    private let loadedQuestions: [Question]

    init(resourceName: String = "question-bank") {
        guard let url = Bundle.main.url(forResource: resourceName, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let questions = try? JSONDecoder().decode([Question].self, from: data) else {
            assertionFailure("Could not load \(resourceName).json. Check Copy Bundle Resources.")
            loadedQuestions = []
            return
        }
        loadedQuestions = questions
    }

    var allQuestions: [Question] { loadedQuestions }
    func questions(for subject: Subject) -> [Question] {
        loadedQuestions.filter { $0.subject == subject.rawValue }
    }
    func topics(for subject: Subject) -> [String] {
        Array(Set(questions(for: subject).map(\.topic))).sorted()
    }
    func questions(for subject: Subject, topic: String, difficulty: String) -> [Question] {
        questions(for: subject).filter {
            (topic == "All topics" || $0.topic == topic) &&
            (difficulty == "All levels" || $0.difficulty == difficulty)
        }
    }
    func mixedTest(count: Int = 25) -> [Question] {
        let groups = Subject.allCases.map { subject in questions(for: subject).shuffled() }
        guard !groups.isEmpty else { return [] }
        let safeCount = min(max(count, 0), loadedQuestions.count)
        return (0..<safeCount).compactMap { index in
            let group = groups[index % groups.count]
            return group.indices.contains(index / groups.count) ? group[index / groups.count] : nil
        }.shuffled()
    }
}
