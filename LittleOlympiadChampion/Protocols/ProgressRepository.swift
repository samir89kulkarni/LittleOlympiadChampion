import Foundation

struct ProgressSnapshot {
    let answeredCount: Int
    let correctCount: Int
    let bestScore: Int
    var accuracy: Int {
        answeredCount == 0 ? 0 : Int(Double(correctCount) / Double(answeredCount) * 100)
    }
}

struct TopicProgress: Identifiable {
    let subject: String
    let topic: String
    let answered: Int
    let correct: Int
    var id: String { "\(subject)::\(topic)" }
    var accuracy: Int { answered == 0 ? 0 : Int(Double(correct) / Double(answered) * 100) }
}

protocol ProgressRepository {
    func snapshot() -> ProgressSnapshot
    func topicProgress(subject: String, topic: String) -> TopicProgress
    func allTopicProgress() -> [TopicProgress]
    func recordAnswer(subject: String, topic: String, isCorrect: Bool)
    func updateBestScore(_ score: Int)
}
