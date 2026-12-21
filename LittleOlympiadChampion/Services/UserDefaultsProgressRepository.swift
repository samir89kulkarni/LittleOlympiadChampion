import Foundation

struct UserDefaultsProgressRepository: ProgressRepository {
    private let defaults: UserDefaults
    private let answeredKey = "answeredCount"
    private let correctKey = "correctCount"
    private let bestScoreKey = "bestScore"

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    func snapshot() -> ProgressSnapshot {
        ProgressSnapshot(answeredCount: defaults.integer(forKey: answeredKey),
                         correctCount: defaults.integer(forKey: correctKey),
                         bestScore: defaults.integer(forKey: bestScoreKey))
    }

    private func key(_ subject: String, _ topic: String, _ metric: String) -> String {
        "topicProgress.\(subject).\(topic).\(metric)"
    }

    func topicProgress(subject: String, topic: String) -> TopicProgress {
        TopicProgress(subject: subject, topic: topic,
                      answered: defaults.integer(forKey: key(subject, topic, "answered")),
                      correct: defaults.integer(forKey: key(subject, topic, "correct")))
    }

    func recordAnswer(subject: String, topic: String, isCorrect: Bool) {
        defaults.set(defaults.integer(forKey: answeredKey) + 1, forKey: answeredKey)
        if isCorrect { defaults.set(defaults.integer(forKey: correctKey) + 1, forKey: correctKey) }
        let answerKey = key(subject, topic, "answered")
        defaults.set(defaults.integer(forKey: answerKey) + 1, forKey: answerKey)
        if isCorrect {
            let correctTopicKey = key(subject, topic, "correct")
            defaults.set(defaults.integer(forKey: correctTopicKey) + 1, forKey: correctTopicKey)
        }
    }

    func updateBestScore(_ score: Int) {
        defaults.set(max(defaults.integer(forKey: bestScoreKey), score), forKey: bestScoreKey)
    }
}
