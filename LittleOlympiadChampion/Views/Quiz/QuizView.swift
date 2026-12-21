import SwiftUI

struct QuizView: View {
    let title: String
    let questions: [Question]

    @Environment(\.appDependencies) private var dependencies
    @AppStorage("answeredCount") private var answeredCount = 0
    @AppStorage("correctCount") private var correctCount = 0
    @AppStorage("bestScore") private var bestScore = 0
    @State private var index = 0
    @State private var selected: Int?
    @State private var score = 0
    @State private var finished = false

    var body: some View {
        Group {
            if questions.isEmpty {
                ContentUnavailableView("No questions found", systemImage: "questionmark.circle")
            } else if finished {
                results
            } else {
                quiz
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var quiz: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 17) {
                HStack {
                    Text("Question \(index + 1) of \(questions.count)").font(.subheadline.weight(.semibold))
                    Spacer()
                    Text("⭐ \(score)").foregroundStyle(.orange).font(.headline)
                }
                ProgressView(value: Double(index + 1), total: Double(questions.count)).tint(.indigo)
                HStack {
                    Text(questions[index].topic).font(.caption.weight(.semibold))
                    Spacer()
                    Text(questions[index].difficulty).font(.caption)
                }
                .foregroundStyle(.secondary)

                Text(questions[index].question)
                    .font(.title2.bold())
                    .fixedSize(horizontal: false, vertical: true)

                ForEach(questions[index].options.indices, id: \.self) { option in
                    Button {
                        guard selected == nil else { return }
                        selected = option
                        let isCorrect = option == questions[index].correctAnswer
                        dependencies.progress.recordAnswer(subject: questions[index].subject, topic: questions[index].topic, isCorrect: isCorrect)
                        answeredCount += 1
                        if isCorrect {
                            score += 1
                            correctCount += 1
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Text(["A", "B", "C", "D"][option])
                                .font(.headline)
                                .frame(width: 32, height: 32)
                                .background(.quaternary, in: Circle())
                            Text(questions[index].options[option]).multilineTextAlignment(.leading)
                            Spacer()
                            if selected != nil && option == questions[index].correctAnswer {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                            } else if selected == option {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
                            }
                        }
                        .foregroundStyle(.primary)
                        .padding()
                        .background(optionFill(option), in: RoundedRectangle(cornerRadius: 15))
                        .overlay(RoundedRectangle(cornerRadius: 15).stroke(optionStroke(option), lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                    .disabled(selected != nil)
                }

                if selected != nil {
                    VStack(alignment: .leading, spacing: 9) {
                        Text(selected == questions[index].correctAnswer ? "🎉 Correct!" : "💡 Keep learning!")
                            .font(.headline)
                            .foregroundStyle(selected == questions[index].correctAnswer ? .green : .orange)
                        Text(questions[index].explanation).font(.subheadline).foregroundStyle(.secondary)
                        Text("Answer: \(questions[index].options[questions[index].correctAnswer])")
                            .font(.subheadline.weight(.semibold))
                        Button(index == questions.count - 1 ? "See Results" : "Next Question") {
                            if index == questions.count - 1 {
                                dependencies.progress.updateBestScore(score)
                                bestScore = max(bestScore, score)
                                finished = true
                            } else {
                                index += 1
                                selected = nil
                            }
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.indigo, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .padding()
                    .background(.background, in: RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    private func optionFill(_ option: Int) -> Color {
        guard selected != nil else { return Color(.secondarySystemGroupedBackground) }
        if option == questions[index].correctAnswer { return .green.opacity(0.10) }
        if option == selected { return .red.opacity(0.08) }
        return Color(.secondarySystemGroupedBackground)
    }

    private func optionStroke(_ option: Int) -> Color {
        guard selected != nil else { return Color(.separator).opacity(0.35) }
        if option == questions[index].correctAnswer { return .green }
        if option == selected { return .red }
        return Color(.separator).opacity(0.35)
    }

    private var results: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "trophy.circle.fill").font(.system(size: 80)).foregroundStyle(.orange)
            Text(score == questions.count ? "Perfect Score!" : "Well Done!").font(.largeTitle.bold())
            Text("\(score) / \(questions.count)").font(.title.bold())
            Text("Accuracy: \(Int(Double(score) / Double(questions.count) * 100))%").foregroundStyle(.secondary)
            Spacer()
            Button("Try Again") {
                index = 0
                selected = nil
                score = 0
                finished = false
            }
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(.indigo, in: RoundedRectangle(cornerRadius: 15))
            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}
