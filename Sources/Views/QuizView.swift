import SwiftUI

/// 看圖選意思
struct QuizView: View {
    @State private var question = CareSymbol.all.randomElement()!
    @State private var options: [CareSymbol] = []
    @State private var picked: CareSymbol?
    @State private var correct = 0
    @State private var total = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                HStack(spacing: 8) {
                    Text("\(correct) / \(total)")
                        .font(.headline.monospacedDigit())
                        .contentTransition(.numericText())
                        .accessibilityIdentifier("quizScore")
                    Image(systemName: resultSymbol)
                        .foregroundStyle(resultColor)
                        .contentTransition(.symbolEffect(.replace))
                        .symbolEffect(.bounce, value: correct)
                        .symbolEffect(.wiggle, value: total - correct)
                        .accessibilityIdentifier("quizResult")
                }
                CareIcon(symbol: question, size: 150)
                    .id(question.id)
                    .transition(.scale.combined(with: .opacity))
                VStack(spacing: 10) {
                    ForEach(options) { option in
                        Button { answer(option) } label: {
                            Text(option.name)
                                .frame(maxWidth: .infinity, minHeight: 48)
                        }
                        .buttonStyle(.bordered)
                        .tint(color(for: option))
                        .accessibilityIdentifier("quizOption_\(option.name)")
                    }
                }
                Spacer()
            }
            .padding()
            .navigationTitle("測驗")
            .onAppear { if options.isEmpty { nextQuestion() } }
            .sensoryFeedback(.success, trigger: correct)
        }
    }

    private var resultSymbol: String {
        guard let picked else { return "questionmark.circle" }
        return picked == question ? "checkmark.circle.fill" : "xmark.circle.fill"
    }

    private var resultColor: Color {
        guard let picked else { return .secondary }
        return picked == question ? .green : .red
    }

    private func color(for option: CareSymbol) -> Color {
        guard let picked else { return .primary }
        if option == question { return .green }
        return option == picked ? .red : .secondary
    }

    private func answer(_ option: CareSymbol) {
        guard picked == nil else { return }
        picked = option
        total += 1
        if option == question { correct += 1 }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1))
            nextQuestion()
        }
    }

    private func nextQuestion() {
        withAnimation(.spring) {
            picked = nil
            question = CareSymbol.all.randomElement()!
            let others = CareSymbol.all.filter { $0 != question }.shuffled().prefix(3)
            options = (Array(others) + [question]).shuffled()
        }
    }
}
