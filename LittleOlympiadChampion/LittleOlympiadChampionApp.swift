import SwiftUI

@main
struct LittleOlympiadChampionApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

enum Subject: String, CaseIterable, Identifiable {
    case maths = "Maths", english = "English", science = "Science"
    case generalKnowledge = "General Knowledge", logicalReasoning = "Logical Reasoning"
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

struct Question: Codable, Identifiable {
    let id, subject, topic, difficulty, sourceType, question: String
    let options: [String]
    let correctAnswer: Int
    let explanation: String
}
enum Bank {
    static let all: [Question] = {
        guard let url = Bundle.main.url(forResource: "question-bank", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let result = try? JSONDecoder().decode([Question].self, from: data) else { return [] }
        return result
    }()
}

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView().tabItem { Label("Home", systemImage: "house.fill") }
            PracticeView().tabItem { Label("Practice", systemImage: "pencil.and.list.clipboard") }
            MockView().tabItem { Label("Mock Test", systemImage: "timer") }
            ProgressScreen().tabItem { Label("Progress", systemImage: "chart.bar.fill") }
        }.tint(.indigo)
    }
}
struct HomeView: View {
    private let columns = [GridItem(.flexible()), GridItem(.flexible())]
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Little Olympiad Champion ⭐").font(.title2.bold())
                        Text("Learn a little. Shine a lot!").font(.headline)
                        Text("Class 1 • 1,000 questions").font(.subheadline)
                    }.foregroundStyle(.white).frame(maxWidth: .infinity, alignment: .leading)
                        .padding(22)
                        .background(LinearGradient(colors: [.indigo,.blue], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 24))
                    Text("Choose a subject").font(.title3.bold())
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(Subject.allCases) { s in
                            NavigationLink { QuestionBrowser(subject: s) } label: { SubjectCard(subject: s) }.buttonStyle(.plain)
                        }
                    }
                    NavigationLink { QuizView(title: "Mixed Mock Test", questions: Array(Bank.all.shuffled().prefix(25))) } label: {
                        Label("Start 25-question mixed test", systemImage: "trophy.fill").font(.headline)
                            .foregroundStyle(.white).frame(maxWidth: .infinity).padding()
                            .background(.orange, in: RoundedRectangle(cornerRadius: 16))
                    }
                }.padding()
            }.background(Color(.systemGroupedBackground)).navigationTitle("Welcome!")
        }
    }
}
struct SubjectCard: View {
    let subject: Subject
    var count: Int { Bank.all.filter { $0.subject == subject.rawValue }.count }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: subject.symbol).font(.system(size: 27, weight: .semibold)).foregroundStyle(subject.color)
                .frame(width: 50, height: 50).background(subject.color.opacity(0.13), in: RoundedRectangle(cornerRadius: 14))
            Text(subject.rawValue).font(.headline).foregroundStyle(.primary)
            Text("\(count) questions").font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding()
            .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }
}
struct PracticeView: View {
    var body: some View {
        NavigationStack {
            List(Subject.allCases) { s in
                NavigationLink { QuestionBrowser(subject: s) } label: { Label(s.rawValue, systemImage: s.symbol) }
            }.navigationTitle("Practice")
        }
    }
}
struct QuestionBrowser: View {
    let subject: Subject
    @State private var topic = "All topics"
    @State private var level = "All levels"
    private var source: [Question] { Bank.all.filter { $0.subject == subject.rawValue } }
    private var topics: [String] { ["All topics"] + Array(Set(source.map(\.topic))).sorted() }
    private var filtered: [Question] {
        source.filter { (topic == "All topics" || $0.topic == topic) && (level == "All levels" || $0.difficulty == level) }
    }
    var body: some View {
        VStack(spacing: 10) {
            Picker("Topic", selection: $topic) { ForEach(topics, id: \.self) { Text($0).tag($0) } }.pickerStyle(.menu)
            Picker("Level", selection: $level) {
                ForEach(["All levels","Easy","Medium","Hard"], id: \.self) { Text($0).tag($0) }
            }.pickerStyle(.segmented).padding(.horizontal)
            Text("\(filtered.count) questions").font(.caption).foregroundStyle(.secondary)
            NavigationLink { QuizView(title: subject.rawValue, questions: filtered.shuffled()) } label: {
                Label("Start practice", systemImage: "play.fill").font(.headline).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding().background(.indigo, in: RoundedRectangle(cornerRadius: 14)).padding(.horizontal)
            }.disabled(filtered.isEmpty)
            List(filtered.prefix(40)) { q in
                VStack(alignment: .leading, spacing: 4) {
                    Text(q.question).font(.subheadline.weight(.medium))
                    Text("\(q.topic) • \(q.difficulty) • \(q.sourceType)").font(.caption).foregroundStyle(.secondary)
                }.padding(.vertical, 3)
            }
        }.navigationTitle(subject.rawValue).navigationBarTitleDisplayMode(.inline)
    }
}
struct MockView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "trophy.circle.fill").font(.system(size: 76)).foregroundStyle(.orange)
                Text("Mixed Mock Test").font(.title.bold())
                Text("25 questions across all five subjects. Review answers and explanations as you go.")
                    .multilineTextAlignment(.center).foregroundStyle(.secondary)
                NavigationLink { QuizView(title: "Mixed Mock Test", questions: Array(Bank.all.shuffled().prefix(25))) } label: {
                    Text("Start Test").font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity).padding()
                        .background(.indigo, in: RoundedRectangle(cornerRadius: 15))
                }
                Spacer()
            }.padding(24).padding(.top, 28).navigationTitle("Mock Test")
        }
    }
}
struct QuizView: View {
    let title: String
    let questions: [Question]
    @AppStorage("answeredCount") private var answeredCount = 0
    @AppStorage("correctCount") private var correctCount = 0
    @AppStorage("bestScore") private var bestScore = 0
    @State private var index = 0
    @State private var selected: Int?
    @State private var score = 0
    @State private var finished = false
    var body: some View {
        Group {
            if questions.isEmpty { ContentUnavailableView("No questions found", systemImage: "questionmark.circle") }
            else if finished { results }
            else { quiz }
        }.navigationTitle(title).navigationBarTitleDisplayMode(.inline)
    }
    private var quiz: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 17) {
                HStack {
                    Text("Question \(index+1) of \(questions.count)").font(.subheadline.weight(.semibold))
                    Spacer()
                    Text("⭐ \(score)").foregroundStyle(.orange).font(.headline)
                }
                ProgressView(value: Double(index+1), total: Double(questions.count)).tint(.indigo)
                HStack {
                    Text(questions[index].topic).font(.caption.weight(.semibold))
                    Spacer()
                    Text(questions[index].difficulty).font(.caption)
                }.foregroundStyle(.secondary)
                Text(questions[index].question).font(.title2.bold()).fixedSize(horizontal: false, vertical: true)
                ForEach(questions[index].options.indices, id: \.self) { i in
                    Button {
                        guard selected == nil else { return }
                        selected = i; answeredCount += 1
                        if i == questions[index].correctAnswer { score += 1; correctCount += 1 }
                    } label: {
                        HStack(spacing: 12) {
                            Text(["A","B","C","D"][i]).font(.headline).frame(width: 32, height: 32).background(.quaternary, in: Circle())
                            Text(questions[index].options[i]).multilineTextAlignment(.leading)
                            Spacer()
                            if selected != nil && i == questions[index].correctAnswer { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green) }
                            else if selected == i { Image(systemName: "xmark.circle.fill").foregroundStyle(.red) }
                        }.foregroundStyle(.primary).padding()
                            .background(fill(i), in: RoundedRectangle(cornerRadius: 15))
                            .overlay(RoundedRectangle(cornerRadius: 15).stroke(stroke(i), lineWidth: 1.5))
                    }.buttonStyle(.plain).disabled(selected != nil)
                }
                if selected != nil {
                    VStack(alignment: .leading, spacing: 9) {
                        Text(selected == questions[index].correctAnswer ? "🎉 Correct!" : "💡 Keep learning!")
                            .font(.headline).foregroundStyle(selected == questions[index].correctAnswer ? .green : .orange)
                        Text(questions[index].explanation).font(.subheadline).foregroundStyle(.secondary)
                        Text("Answer: \(questions[index].options[questions[index].correctAnswer])").font(.subheadline.weight(.semibold))
                        Button(index == questions.count-1 ? "See Results" : "Next Question") {
                            if index == questions.count-1 { bestScore = max(bestScore, score); finished = true }
                            else { index += 1; selected = nil }
                        }.font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity).padding()
                            .background(.indigo, in: RoundedRectangle(cornerRadius: 14))
                    }.padding().background(.background, in: RoundedRectangle(cornerRadius: 16))
                }
            }.padding()
        }.background(Color(.systemGroupedBackground))
    }
    private func fill(_ i: Int) -> Color {
        guard selected != nil else { return Color(.secondarySystemGroupedBackground) }
        if i == questions[index].correctAnswer { return .green.opacity(0.10) }
        if i == selected { return .red.opacity(0.08) }
        return Color(.secondarySystemGroupedBackground)
    }
    private func stroke(_ i: Int) -> Color {
        guard selected != nil else { return Color(.separator).opacity(0.35) }
        if i == questions[index].correctAnswer { return .green }
        if i == selected { return .red }
        return Color(.separator).opacity(0.35)
    }
    private var results: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "trophy.circle.fill").font(.system(size: 80)).foregroundStyle(.orange)
            Text(score == questions.count ? "Perfect Score!" : "Well Done!").font(.largeTitle.bold())
            Text("\(score) / \(questions.count)").font(.title.bold())
            Text("Accuracy: \(Int(Double(score)/Double(questions.count)*100))%").foregroundStyle(.secondary)
            Spacer()
            Button("Try Again") { index = 0; selected = nil; score = 0; finished = false }
                .font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity).padding()
                .background(.indigo, in: RoundedRectangle(cornerRadius: 15))
            Spacer()
        }.padding(24).frame(maxWidth: .infinity, maxHeight: .infinity).background(Color(.systemGroupedBackground))
    }
}
struct ProgressScreen: View {
    @AppStorage("answeredCount") private var answeredCount = 0
    @AppStorage("correctCount") private var correctCount = 0
    @AppStorage("bestScore") private var bestScore = 0
    private var accuracy: Int { answeredCount == 0 ? 0 : Int(Double(correctCount)/Double(answeredCount)*100) }
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack {
                    StatCard(title: "Answered", value: "\(answeredCount)", symbol: "checkmark.circle.fill", color: .blue)
                    StatCard(title: "Correct", value: "\(correctCount)", symbol: "star.fill", color: .orange)
                }
                HStack {
                    StatCard(title: "Accuracy", value: "\(accuracy)%", symbol: "target", color: .green)
                    StatCard(title: "Best score", value: "\(bestScore)", symbol: "trophy.fill", color: .purple)
                }
                Text("Practise a little every day to earn more stars!").font(.headline).multilineTextAlignment(.center).padding()
                Spacer()
            }.padding().navigationTitle("My Progress").background(Color(.systemGroupedBackground))
        }
    }
}
struct StatCard: View {
    let title: String; let value: String; let symbol: String; let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol).font(.title2).foregroundStyle(color)
            Text(value).font(.largeTitle.bold())
            Text(title).font(.subheadline).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding().background(.background, in: RoundedRectangle(cornerRadius: 18))
    }
}
