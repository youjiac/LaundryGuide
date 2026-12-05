import SwiftUI

struct GridPage: View {
    @State private var selected: CareSymbol?
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(CareSymbol.all) { symbol in
                        Button { selected = symbol } label: {
                            CareIcon(symbol: symbol, size: 52)
                                .frame(maxWidth: .infinity)
                                .aspectRatio(1, contentMode: .fit)
                                .background(symbol.category.color.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("gridCell_\(symbol.name)")
                    }
                }
                .padding()
            }
            .navigationTitle("一覽")
            .sheet(item: $selected) { symbol in
                NavigationStack { SymbolDetail(symbol: symbol) }
                    .presentationDetents([.medium, .large])
            }
        }
    }
}
