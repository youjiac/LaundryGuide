import SwiftUI

// MARK: - 畫面

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("圖鑑", systemImage: "book.closed") { GuideView() }
            Tab("一覽", systemImage: "square.grid.3x3") { GridPage() }
            Tab("測驗", systemImage: "questionmark.circle") { QuizView() }
            Tab("延伸閱讀", systemImage: "globe") { LearnView() }
        }
        .tabViewStyle(.sidebarAdaptable)
    }
}

#Preview { ContentView() }
