import SwiftUI
import AVKit
import WebKit

struct LearnView: View {
    static let ginetexURL = URL(string: "https://www.ginetex.net/gb/care-labelling/care-symbols")!

    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var player: AVPlayer?

    var body: some View {
        NavigationStack {
            let layout = sizeClass == .regular ? AnyLayout(HStackLayout(spacing: 16)) : AnyLayout(VStackLayout(spacing: 16))
            layout {
                VStack(alignment: .leading, spacing: 8) {
                    Text("App 操作示範").font(.headline)
                    VideoPlayer(player: player)
                        .frame(maxWidth: .infinity)
                        .frame(height: sizeClass == .regular ? nil : 220)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .accessibilityIdentifier("demoVideo")
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("GINETEX 國際洗標說明").font(.headline)
                    webContent
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .frame(maxHeight: .infinity)
                }
            }
            .padding()
            .navigationTitle("延伸閱讀")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            if player == nil, let url = Bundle.main.url(forResource: "demo", withExtension: "mp4") {
                player = AVPlayer(url: url)
            }
        }
        .onDisappear { player?.pause() }
    }

    @ViewBuilder private var webContent: some View {
        // SwiftUI 的 WebView 從 iOS 26 才有，最低支援維持 18，所以舊系統退回開 Safari 的 Link
        if #available(iOS 26.0, *) {
            WebView(url: Self.ginetexURL)
        } else {
            VStack {
                Link("在 Safari 開啟 GINETEX 洗標說明", destination: Self.ginetexURL)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .card(.blue)
        }
    }
}
