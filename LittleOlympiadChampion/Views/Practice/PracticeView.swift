import SwiftUI

struct PracticeView: View {
    var body: some View {
        NavigationStack {
            List(Subject.allCases) { subject in
                NavigationLink {
                    QuestionBrowser(subject: subject)
                } label: {
                    Label(subject.rawValue, systemImage: subject.symbol)
                }
            }
            .navigationTitle("Practice")
        }
    }
}

struct QuestionBrowser: View {
    let subject: Subject
    @Environment(\.appDependencies) private var dependencies
    @State private var selectedTopic: String?
    @State private var difficulty = "All levels"

    private var topics: [String] { dependencies.questions.topics(for: subject) }
    private var filtered: [Question] {
        guard let selectedTopic else { return [] }
        return dependencies.questions.questions(for: subject, topic: selectedTopic, difficulty: difficulty)
    }

    var body: some View {
        List {
            Section("Choose a topic · 10 questions each") {
                ForEach(topics, id: \.self) { topic in
                    let progress = dependencies.progress.topicProgress(subject: subject.rawValue, topic: topic)
                    Button {
                        selectedTopic = topic
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(topic).font(.headline).foregroundStyle(.primary)
                                Text("10 questions · \(progress.answered) answered · \(progress.accuracy)% accuracy")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if selectedTopic == topic {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(.indigo)
                            } else {
                                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            if let selectedTopic {
                Section("Practice: \(selectedTopic)") {
                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(["All levels", "Easy", "Medium", "Hard"], id: \.self) {
                            Text($0).tag($0)
                        }
                    }
                    .pickerStyle(.segmented)
                    Text("\(filtered.count) questions in this selection")
                        .font(.caption).foregroundStyle(.secondary)
                    NavigationLink {
                        QuizView(title: selectedTopic, questions: filtered.shuffled())
                    } label: {
                        Label("Start topic practice", systemImage: "play.fill")
                            .font(.headline)
                    }
                    .disabled(filtered.isEmpty)
                    ForEach(filtered) { question in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(question.question).font(.subheadline.weight(.medium))
                            Text("\(question.difficulty) · \(question.sourceType)")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 3)
                    }
                }
            }
        }
        .navigationTitle(subject.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
}
