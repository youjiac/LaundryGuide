# LaundryGuide

洗標圖鑑：把衣服內側那排看不懂的洗標符號做成一本會動的圖鑑，有圖鑑、一覽、測驗三個分頁。

![demo](media/demo.gif)

<p align="center">
  <img src="media/01_guide_featured.png" width="240">
  <img src="media/03_grid_detail_sheet.png" width="240">
  <img src="media/04_quiz_answered.png" width="240">
</p>

## 功能

- 25 個洗標符號，分水洗、漂白、烘乾、自然乾燥、熨燙、專業清洗六類
- 符號不用圖檔，用 `Canvas` 和 `Path` 畫，可任意縮放
- 詳細頁的符號會彈出來，文字從底部滑上來
- 一覽頁用 `LazyVGrid` 排 4 欄，點一下開 sheet
- 測驗從四個答案選符號意思，答對綠色、答錯紅色

## 作業需求對照

海大 SwiftUI iOS 課，作業 #88（酷炫動畫電子書）。

| 需求 | 做法 | 檔案 |
|---|---|---|
| transition 動畫 | 詳細頁文字用 `.move(edge: .bottom)` 加 `.opacity`，測驗換題用 `.scale` 加 `.opacity` | `Sources/LaundryGuideApp.swift` |
| Identifiable 的 struct 陣列 | `CareSymbol` 遵守 `Identifiable`，25 筆放在 `static let all` | `Sources/LaundryGuideApp.swift` |
| List、Link | 圖鑑頁依分類分 Section；底部 `Link` 連到 GINETEX 洗標說明 | `Sources/LaundryGuideApp.swift` |
| LazyVGrid | 「一覽」頁 4 欄符號格子 | `Sources/LaundryGuideApp.swift` |
| List 內的水平 ScrollView | 「最常看錯」區的橫向卡片 | `Sources/LaundryGuideApp.swift` |
| App Icon | Asset Catalog 的 AppIcon | `Resources/Assets.xcassets` |
| 加分：Canvas、ViewModifier、測驗、TabView | `Glyph`／`CareIcon`、`CardStyle`、`QuizView`、三個分頁 | `Sources/LaundryGuideApp.swift` |

## 建置方式

需要 Xcode 26 以上，iOS 最低支援 18.0。

直接開 `LaundryGuide.xcodeproj`，選 iPhone 模擬器執行即可。

專案由 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 的 `project.yml` 產生。想重新產生的話：

```bash
brew install xcodegen
xcodegen generate
```

UI 測試（`testDemoFlow` 會把主要操作流程走一遍）：在 Xcode 選 `LaundryGuide` scheme 後按 ⌘U，或用指令列。模擬器名稱換成你機器上有的，可用 `xcrun simctl list devices` 查。

```bash
xcodebuild test -project LaundryGuide.xcodeproj -scheme LaundryGuide \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

本專案由作者與 AI（Claude）協作開發。
