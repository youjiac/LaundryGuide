import SwiftUI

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
