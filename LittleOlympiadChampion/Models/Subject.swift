import SwiftUI

enum Subject: String, CaseIterable, Identifiable {
    case maths = "Maths"
    case english = "English"
    case science = "Science"
    case generalKnowledge = "General Knowledge"
    case logicalReasoning = "Logical Reasoning"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .maths: return "number"
        case .english: return "book.closed.fill"
        case .science: return "leaf.fill"
        case .generalKnowledge: return "globe.asia.australia.fill"
        case .logicalReasoning: return "puzzlepiece.fill"
        }
    }

    var color: Color {
        switch self {
        case .maths: return .blue
        case .english: return .purple
        case .science: return .green
        case .generalKnowledge: return .orange
        case .logicalReasoning: return .pink
        }
    }
}
