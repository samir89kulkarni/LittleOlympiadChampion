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

    func allTopicProgress() -> [TopicProgress] {
        let prefix = "topicProgress."
        var topics: [String: (subject: String, topic: String)] = [:]

        for storedKey in defaults.dictionaryRepresentation().keys {
            guard storedKey.hasPrefix(prefix) else { continue }
            let remainder = String(storedKey.dropFirst(prefix.count))
            let payload: String
            if remainder.hasSuffix(".answered") {
                payload = String(remainder.dropLast(".answered".count))
            } else if remainder.hasSuffix(".correct") {
                payload = String(remainder.dropLast(".correct".count))
            } else {
                continue
            }

            guard let separator = payload.firstIndex(of: ".") else { continue }
            let subject = String(payload[..<separator])
            let topic = String(payload[payload.index(after: separator)...])
            guard !subject.isEmpty && !topic.isEmpty else { continue }
            topics["\(subject)::\(topic)"] = (subject, topic)
        }

        return topics.values
            .sorted {
                if $0.subject == $1.subject {
                    return $0.topic < $1.topic
                }
                return $0.subject < $1.subject
            }
            .map { topicProgress(subject: $0.subject, topic: $0.topic) }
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
