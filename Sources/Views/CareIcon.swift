import SwiftUI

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
