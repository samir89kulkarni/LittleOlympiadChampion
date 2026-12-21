import SwiftUI

struct HomeView: View {
    @Environment(\.appDependencies) private var dependencies
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Little Olympiad Champion ⭐").font(.title2.bold())
                        Text("Learn a little. Shine a lot!").font(.headline)
                        Text("Class 1 • 500 questions · 50 topics").font(.subheadline)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(22)
                    .background(
                        LinearGradient(colors: [.indigo, .blue], startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 24)
                    )

                    Text("Choose a subject").font(.title3.bold())

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(Subject.allCases) { subject in
                            NavigationLink {
                                QuestionBrowser(subject: subject)
                            } label: {
                                SubjectCard(subject: subject, questionRepository: dependencies.questions)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    NavigationLink {
                        QuizView(title: "Mixed Mock Test", questions: dependencies.questions.mixedTest(count: 25))
                    } label: {
                        Label("Start 25-question mixed test", systemImage: "trophy.fill")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.orange, in: RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Welcome!")
        }
    }
}

struct SubjectCard: View {
    let subject: Subject
    let questionRepository: any QuestionRepository
    private var count: Int { questionRepository.questions(for: subject).count }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: subject.symbol)
                .font(.system(size: 27, weight: .semibold))
                .foregroundStyle(subject.color)
                .frame(width: 50, height: 50)
                .background(subject.color.opacity(0.13), in: RoundedRectangle(cornerRadius: 14))
            Text(subject.rawValue).font(.headline).foregroundStyle(.primary)
            Text("\(count) questions").font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }
}
