import Foundation

struct Question: Codable, Identifiable {
    let id: String
    let subject: String
    let topic: String
    let difficulty: String
    let sourceType: String
    let question: String
    let options: [String]
    let correctAnswer: Int
    let explanation: String
}
