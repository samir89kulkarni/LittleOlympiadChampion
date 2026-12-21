import SwiftUI

struct ProgressScreen: View {
    @Environment(\.appDependencies) private var dependencies
    @AppStorage("answeredCount") private var answeredCount = 0
    @AppStorage("correctCount") private var correctCount = 0
    @AppStorage("bestScore") private var bestScore = 0

    private var accuracy: Int {
        answeredCount == 0 ? 0 : Int(Double(correctCount) / Double(answeredCount) * 100)
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Overall") {
                    HStack {
                        StatCard(title: "Answered", value: "\(answeredCount)", symbol: "checkmark.circle.fill", color: .blue)
                        StatCard(title: "Correct", value: "\(correctCount)", symbol: "star.fill", color: .orange)
                    }
                    HStack {
                        StatCard(title: "Accuracy", value: "\(accuracy)%", symbol: "target", color: .green)
                        StatCard(title: "Best score", value: "\(bestScore)", symbol: "trophy.fill", color: .purple)
                    }
                }
                ForEach(Subject.allCases) { subject in
                    Section(subject.rawValue) {
                        ForEach(dependencies.questions.topics(for: subject), id: \.self) { topic in
                            let item = dependencies.progress.topicProgress(subject: subject.rawValue, topic: topic)
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(topic).font(.subheadline.weight(.medium))
                                    Spacer()
                                    Text("\(min(item.answered, 10))/10").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                                    Text("\(item.accuracy)%").font(.caption.weight(.semibold))
                                }
                                ProgressView(value: Double(min(item.answered, 10)), total: 10).tint(.indigo)
                            }
                            .padding(.vertical, 3)
                        }
                    }
                }
            }
            .navigationTitle("My Progress")
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let symbol: String
    let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol).font(.title2).foregroundStyle(color)
            Text(value).font(.title2.bold())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}
