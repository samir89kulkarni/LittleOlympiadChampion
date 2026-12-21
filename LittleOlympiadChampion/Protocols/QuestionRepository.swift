import Foundation

protocol QuestionRepository {
    var allQuestions: [Question] { get }
    func questions(for subject: Subject) -> [Question]
    func topics(for subject: Subject) -> [String]
    func questions(for subject: Subject, topic: String, difficulty: String) -> [Question]
    func mixedTest(count: Int) -> [Question]
}
