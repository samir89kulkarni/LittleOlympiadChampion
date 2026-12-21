import SwiftUI

struct MockView: View {
    @Environment(\.appDependencies) private var dependencies

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "trophy.circle.fill")
                    .font(.system(size: 76))
                    .foregroundStyle(.orange)
                Text("Mixed Mock Test").font(.title.bold())
                Text("25 questions across all five subjects, sampled from the topic-wise bank. Review answers and explanations as you go.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                NavigationLink {
                    QuizView(title: "Mixed Mock Test", questions: dependencies.questions.mixedTest(count: 25))
                } label: {
                    Text("Start Test")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.indigo, in: RoundedRectangle(cornerRadius: 15))
                }
                Spacer()
            }
            .padding(24)
            .padding(.top, 28)
            .navigationTitle("Mock Test")
        }
    }
}
