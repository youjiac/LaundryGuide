import SwiftUI

@main
struct LaundryGuideApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

// MARK: - 資料（依 ISO 3758 / GINETEX 洗標）

enum Category: String, CaseIterable, Identifiable {
    case wash = "水洗", bleach = "漂白", tumble = "烘乾", natural = "自然乾燥", iron = "熨燙", pro = "專業清洗"
    var id: Self { self }

    var color: Color {
        switch self {
        case .wash: .blue
        case .bleach: .teal
        case .tumble: .orange
        case .natural: .green
        case .iron: .red
        case .pro: .purple
        }
    }
}

/// 洗標圖形的畫法
enum Glyph: Hashable {
    case tub(temp: Int?, bars: Int, hand: Bool)
    case triangle(oxygenOnly: Bool)
    case tumble(dots: Int)
    case line, drip, flat, shade
    case iron(dots: Int)
    case circle(letter: String, bars: Int)
}

struct CareSymbol: Identifiable, Hashable {
    let id = UUID()
    let category: Category
    let glyph: Glyph
    let crossed: Bool
    let name: String
    let meaning: String
    let tip: String

    init(_ category: Category, _ glyph: Glyph, crossed: Bool = false, _ name: String, _ meaning: String, tip: String = "") {
        self.category = category
        self.glyph = glyph
        self.crossed = crossed
        self.name = name
        self.meaning = meaning
        self.tip = tip
    }

    static let all: [CareSymbol] = [
        .init(.wash, .tub(temp: 30, bars: 0, hand: false), "30°C 水洗", "水溫最高 30°C，一般洗程。", tip: "深色衣物用冷水洗較不易褪色"),
        .init(.wash, .tub(temp: 40, bars: 0, hand: false), "40°C 水洗", "水溫最高 40°C，一般洗程。"),
        .init(.wash, .tub(temp: 60, bars: 0, hand: false), "60°C 水洗", "水溫最高 60°C，適合毛巾、床單。"),
        .init(.wash, .tub(temp: 40, bars: 1, hand: false), "40°C 溫和洗", "下方一條線：減弱攪動與脫水。", tip: "選洗衣機的「化纖」或「免燙」行程"),
        .init(.wash, .tub(temp: 30, bars: 2, hand: false), "30°C 極溫和洗", "下方兩條線：非常輕柔，羊毛、絲常見。", tip: "放洗衣袋，選「羊毛」或「精緻衣物」"),
        .init(.wash, .tub(temp: nil, bars: 0, hand: true), "手洗", "只能手洗，水溫最高 40°C。", tip: "不要搓揉，按壓後捲毛巾吸水"),
        .init(.wash, .tub(temp: nil, bars: 0, hand: false), crossed: true, "不可水洗", "不能用水洗，通常要乾洗。"),
        .init(.bleach, .triangle(oxygenOnly: false), "可漂白", "任何漂白劑都可以。"),
        .init(.bleach, .triangle(oxygenOnly: true), "限氧系漂白", "三角形內兩條斜線：只能用氧系，不能用含氯漂白水。", tip: "彩色衣物用的漂白粉多半是氧系"),
        .init(.bleach, .triangle(oxygenOnly: false), crossed: true, "不可漂白", "任何漂白劑都不行。"),
        .init(.tumble, .tumble(dots: 2), "一般烘乾", "兩點：正常溫度烘乾。"),
        .init(.tumble, .tumble(dots: 1), "低溫烘乾", "一點：低溫烘乾。", tip: "自助洗衣店選「低溫」"),
        .init(.tumble, .tumble(dots: 0), crossed: true, "不可烘乾", "不能用烘衣機，會縮水或變形。"),
        .init(.natural, .line, "吊掛晾乾", "方框上方弧線：可以吊起來晾。"),
        .init(.natural, .drip, "滴乾", "三條直線：不脫水，直接吊著滴乾。", tip: "襯衫常見，晾乾後比較不皺"),
        .init(.natural, .flat, "平放晾乾", "一條橫線：平放晾，避免拉長變形。", tip: "毛衣用晾網平鋪"),
        .init(.natural, .shade, "陰乾", "左上角斜線：避免陽光直射。", tip: "深色和彈性纖維容易被曬白、變脆"),
        .init(.iron, .iron(dots: 1), "低溫熨燙", "一點：最高約 110°C，不要用蒸氣。"),
        .init(.iron, .iron(dots: 2), "中溫熨燙", "兩點：最高約 150°C。"),
        .init(.iron, .iron(dots: 3), "高溫熨燙", "三點：最高約 200°C，棉、麻常見。"),
        .init(.iron, .iron(dots: 0), crossed: true, "不可熨燙", "不能用熨斗。"),
        .init(.pro, .circle(letter: "P", bars: 0), "可乾洗（P）", "交給洗衣店，可用一般乾洗溶劑。"),
        .init(.pro, .circle(letter: "F", bars: 0), "可乾洗（F）", "只能用碳氫溶劑乾洗。"),
        .init(.pro, .circle(letter: "W", bars: 0), "專業濕洗", "洗衣店的專業水洗。"),
        .init(.pro, .circle(letter: "", bars: 0), crossed: true, "不可乾洗", "不能送乾洗。")
    ]

    static let featured: [CareSymbol] = all.filter { ["手洗", "限氧系漂白", "不可烘乾", "平放晾乾", "不可水洗"].contains($0.name) }
}

// MARK: - 用 Shape 畫洗標

struct CareIcon: View {
    let symbol: CareSymbol
    var size: CGFloat = 56

    var body: some View {
        Canvas { ctx, s in
            let w = s.width, h = s.height
            let stroke = StrokeStyle(lineWidth: w * 0.055, lineCap: .round, lineJoin: .round)
            let ink = GraphicsContext.Shading.color(.primary)

            func dots(_ n: Int, at y: CGFloat) {
                guard n > 0 else { return }
                let gap = w * 0.14
                let start = w / 2 - gap * CGFloat(n - 1) / 2
                for i in 0..<n {
                    let r = w * 0.04
                    ctx.fill(Path(ellipseIn: CGRect(x: start + gap * CGFloat(i) - r, y: y - r, width: r * 2, height: r * 2)), with: ink)
                }
            }

            switch symbol.glyph {
            case let .tub(temp, bars, hand):
                var p = Path()
                p.move(to: CGPoint(x: w * 0.08, y: h * 0.3))
                p.addLine(to: CGPoint(x: w * 0.2, y: h * 0.72))
                p.addLine(to: CGPoint(x: w * 0.8, y: h * 0.72))
                p.addLine(to: CGPoint(x: w * 0.92, y: h * 0.3))
                p.move(to: CGPoint(x: w * 0.12, y: h * 0.38))
                p.addCurve(to: CGPoint(x: w * 0.88, y: h * 0.38),
                           control1: CGPoint(x: w * 0.35, y: h * 0.28), control2: CGPoint(x: w * 0.65, y: h * 0.48))
                ctx.stroke(p, with: ink, style: stroke)
                for i in 0..<bars {
                    let y = h * (0.82 + 0.09 * CGFloat(i))
                    ctx.stroke(Path { $0.move(to: CGPoint(x: w * 0.2, y: y)); $0.addLine(to: CGPoint(x: w * 0.8, y: y)) }, with: ink, style: stroke)
                }
                if let temp {
                    ctx.draw(Text("\(temp)").font(.system(size: w * 0.22, weight: .bold)), at: CGPoint(x: w / 2, y: h * 0.55))
                }
                if hand {
                    ctx.draw(Text(Image(systemName: "hand.raised.fill")).font(.system(size: w * 0.24)), at: CGPoint(x: w / 2, y: h * 0.25))
                }
            case let .triangle(oxygenOnly):
                var p = Path()
                p.move(to: CGPoint(x: w / 2, y: h * 0.12))
                p.addLine(to: CGPoint(x: w * 0.92, y: h * 0.85))
                p.addLine(to: CGPoint(x: w * 0.08, y: h * 0.85))
                p.closeSubpath()
                ctx.stroke(p, with: ink, style: stroke)
                if oxygenOnly {
                    for dx in [-0.08, 0.08] {
                        ctx.stroke(Path {
                            $0.move(to: CGPoint(x: w * (0.36 + dx), y: h * 0.78))
                            $0.addLine(to: CGPoint(x: w * (0.56 + dx), y: h * 0.42))
                        }, with: ink, style: stroke)
                    }
                }
            case let .tumble(n):
                let rect = CGRect(x: w * 0.12, y: h * 0.12, width: w * 0.76, height: h * 0.76)
                ctx.stroke(Path(rect), with: ink, style: stroke)
                ctx.stroke(Path(ellipseIn: rect.insetBy(dx: w * 0.1, dy: h * 0.1)), with: ink, style: stroke)
                dots(n, at: h / 2)
            case .line, .drip, .flat, .shade:
                let rect = CGRect(x: w * 0.12, y: h * 0.12, width: w * 0.76, height: h * 0.76)
                ctx.stroke(Path(rect), with: ink, style: stroke)
                var p = Path()
                switch symbol.glyph {
                case .line:
                    p.move(to: CGPoint(x: w * 0.12, y: h * 0.22))
                    p.addQuadCurve(to: CGPoint(x: w * 0.88, y: h * 0.22), control: CGPoint(x: w / 2, y: h * 0.55))
                case .drip:
                    for x in [0.36, 0.5, 0.64] {
                        p.move(to: CGPoint(x: w * x, y: h * 0.25)); p.addLine(to: CGPoint(x: w * x, y: h * 0.75))
                    }
                case .flat:
                    p.move(to: CGPoint(x: w * 0.25, y: h / 2)); p.addLine(to: CGPoint(x: w * 0.75, y: h / 2))
                default:
                    p.move(to: CGPoint(x: w * 0.12, y: h * 0.32)); p.addLine(to: CGPoint(x: w * 0.32, y: h * 0.12))
                    p.move(to: CGPoint(x: w * 0.12, y: h * 0.44)); p.addLine(to: CGPoint(x: w * 0.44, y: h * 0.12))
                }
                ctx.stroke(p, with: ink, style: stroke)
            case let .iron(n):
                var p = Path()
                p.move(to: CGPoint(x: w * 0.1, y: h * 0.75))
                p.addLine(to: CGPoint(x: w * 0.9, y: h * 0.75))
                p.addLine(to: CGPoint(x: w * 0.85, y: h * 0.35))
                p.addLine(to: CGPoint(x: w * 0.35, y: h * 0.35))
                p.addQuadCurve(to: CGPoint(x: w * 0.1, y: h * 0.75), control: CGPoint(x: w * 0.14, y: h * 0.42))
                p.move(to: CGPoint(x: w * 0.45, y: h * 0.35))
                p.addLine(to: CGPoint(x: w * 0.45, y: h * 0.22))
                p.addLine(to: CGPoint(x: w * 0.8, y: h * 0.22))
                ctx.stroke(p, with: ink, style: stroke)
                dots(n, at: h * 0.57)
            case let .circle(letter, _):
                ctx.stroke(Path(ellipseIn: CGRect(x: w * 0.12, y: h * 0.12, width: w * 0.76, height: h * 0.76)), with: ink, style: stroke)
                if !letter.isEmpty {
                    ctx.draw(Text(letter).font(.system(size: w * 0.4, weight: .bold)), at: CGPoint(x: w / 2, y: h / 2))
                }
            }

            if symbol.crossed {
                var x = Path()
                x.move(to: CGPoint(x: w * 0.12, y: h * 0.12)); x.addLine(to: CGPoint(x: w * 0.88, y: h * 0.88))
                x.move(to: CGPoint(x: w * 0.88, y: h * 0.12)); x.addLine(to: CGPoint(x: w * 0.12, y: h * 0.88))
                ctx.stroke(x, with: .color(.red), style: stroke)
            }
        }
        .frame(width: size, height: size)
    }
}

/// 加分：ViewModifier 統一卡片樣式
struct CardStyle: ViewModifier {
    let tint: Color
    func body(content: Content) -> some View {
        content
            .padding()
            .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
    }
}

extension View {
    func card(_ tint: Color) -> some View { modifier(CardStyle(tint: tint)) }
}

// MARK: - 畫面

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("圖鑑", systemImage: "book.closed") { GuideView() }
            Tab("一覽", systemImage: "square.grid.3x3") { GridPage() }
            Tab("測驗", systemImage: "questionmark.circle") { QuizView() }
        }
    }
}

struct GuideView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("最常看錯") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(CareSymbol.featured) { symbol in
                                NavigationLink(value: symbol) {
                                    VStack(spacing: 8) {
                                        CareIcon(symbol: symbol, size: 64)
                                        Text(symbol.name).font(.caption.bold())
                                    }
                                    .frame(width: 110, height: 120)
                                    .card(symbol.category.color)
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("featured_\(symbol.name)")
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    .accessibilityIdentifier("featuredScroll")
                    .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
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
                    Link("GINETEX 國際洗標說明", destination: URL(string: "https://www.ginetex.net/gb/care-labelling/care-symbols")!)
                }
            }
            .navigationTitle("洗標圖鑑")
            .navigationDestination(for: CareSymbol.self) { SymbolDetail(symbol: $0) }
        }
    }
}

struct SymbolDetail: View {
    let symbol: CareSymbol
    @State private var appeared = false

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
    }
}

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
                Text("\(correct) / \(total)")
                    .font(.headline.monospacedDigit())
                    .contentTransition(.numericText())
                    .accessibilityIdentifier("quizScore")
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

#Preview { ContentView() }
