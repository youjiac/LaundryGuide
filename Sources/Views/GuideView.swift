import SwiftUI

struct GuideView: View {
    @State private var featuredID: UUID?

    var body: some View {
        NavigationStack {
            List {
                Section("最常看錯") {
                    VStack(spacing: 8) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 0) {
                                ForEach(CareSymbol.featured) { symbol in
                                    NavigationLink(value: symbol) {
                                        VStack(spacing: 8) {
                                            CareIcon(symbol: symbol, size: 64)
                                            Text(symbol.name).font(.caption.bold())
                                        }
                                        .frame(maxWidth: .infinity, minHeight: 120)
                                        .card(symbol.category.color)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityIdentifier("featured_\(symbol.name)")
                                    // 分頁是以整個 ScrollView 寬度為一頁，間距要放在卡片內，不然每翻一頁會多偏移一個間距
                                    .padding(.horizontal, 6)
                                    .containerRelativeFrame(.horizontal)
                                    .id(symbol.id)
                                }
                            }
                            .scrollTargetLayout()
                            .padding(.vertical, 6)
                        }
                        .scrollTargetBehavior(.paging)
                        .scrollPosition(id: $featuredID)
                        .accessibilityIdentifier("featuredScroll")

                        HStack(spacing: 6) {
                            ForEach(CareSymbol.featured) { symbol in
                                Circle()
                                    .fill(symbol.id == (featuredID ?? CareSymbol.featured.first?.id) ? Color.primary : Color.secondary.opacity(0.3))
                                    .frame(width: 6, height: 6)
                            }
                        }
                        .accessibilityHidden(true)
                    }
                    .listRowInsets(EdgeInsets(top: 0, leading: 10, bottom: 8, trailing: 10))
                }

                ForEach(Category.allCases) { category in
                    Section(category.rawValue) {
                        ForEach(CareSymbol.all.filter { $0.category == category }) { symbol in
                            NavigationLink(value: symbol) {
                                HStack(spacing: 14) {
                                    CareIcon(symbol: symbol, size: 40)
                                    Text(symbol.name)
                                }
                            }
                        }
                    }
                }

                Section {
                    Link("GINETEX 國際洗標說明", destination: LearnView.ginetexURL)
                }
            }
            .navigationTitle("洗標圖鑑")
            .navigationDestination(for: CareSymbol.self) { SymbolDetail(symbol: $0) }
        }
    }
}
