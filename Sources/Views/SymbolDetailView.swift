import SwiftUI

struct SymbolDetail: View {
    let symbol: CareSymbol
    @State private var appeared = false
    @State private var bulbBounce = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                CareIcon(symbol: symbol, size: 160)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .card(symbol.category.color)
                    .scaleEffect(appeared ? 1 : 0.6)
                    .rotationEffect(.degrees(appeared ? 0 : -12))

                if appeared {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(symbol.category.rawValue)
                            .font(.subheadline.bold())
                            .foregroundStyle(symbol.category.color)
                        Text(symbol.meaning).font(.title3)
                        if !symbol.tip.isEmpty {
                            Label(symbol.tip, systemImage: "lightbulb")
                                .symbolEffect(.bounce, value: bulbBounce)
                                .card(.yellow)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding()
        }
        .navigationTitle(symbol.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            withAnimation(.spring(duration: 0.6, bounce: 0.45)) { appeared = true }
        }
        .task {
            // symbolEffect 的 value 要在 View 已經在畫面上之後才變動才會跳，所以等文字滑進來再觸發
            try? await Task.sleep(for: .milliseconds(700))
            bulbBounce += 1
        }
    }
}
