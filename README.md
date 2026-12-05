# LaundryGuide

洗標圖鑑：把衣服內側那排看不懂的洗標符號做成一本會動的圖鑑，有圖鑑、一覽、測驗、延伸閱讀四個分頁。

![demo](media/demo.gif)

<p align="center">
  <img src="media/01_guide_featured.png" width="240">
  <img src="media/03_grid_detail_sheet.png" width="240">
  <img src="media/04_quiz_answered.png" width="240">
  <img src="media/05_learn_web_video.png" width="240">
</p>

深色模式：

<p align="center">
  <img src="media/dark_guide.png" width="240">
  <img src="media/dark_quiz.png" width="240">
  <img src="media/dark_learn.png" width="240">
</p>

## 功能

- 25 個洗標符號，分水洗、漂白、烘乾、自然乾燥、熨燙、專業清洗六類
- 符號不用圖檔，用 `Canvas` 和 `Path` 畫，可任意縮放
- 詳細頁的符號會彈出來，文字從底部滑上來
- 一覽頁用 `LazyVGrid` 排 4 欄，點一下開 sheet
- 測驗從四個答案選符號意思，答對綠色、答錯紅色，分數旁的圖示會用 SF Symbol 動畫回饋
- 「最常看錯」一次翻一頁，下面有頁碼點
- 「延伸閱讀」頁：App 內嵌 GINETEX 洗標說明網頁，並播放 App 操作示範影片
- iPad 上 tab 在上方，可收合成側邊欄；深色、淺色模式都能看

## 作業需求對照

海大 SwiftUI iOS 課，作業 #88（酷炫動畫電子書）。

| 需求 | 做法 | 檔案 |
|---|---|---|
| transition 動畫 | 詳細頁文字用 `.move(edge: .bottom)` 加 `.opacity`，測驗換題用 `.scale` 加 `.opacity` | `Sources/Views/SymbolDetailView.swift`、`Sources/Views/QuizView.swift` |
| Identifiable 的 struct 陣列 | `CareSymbol` 遵守 `Identifiable`，25 筆放在 `static let all` | `Sources/Models/CareSymbol.swift` |
| List、Link | 圖鑑頁依分類分 Section；底部 `Link` 連到 GINETEX 洗標說明 | `Sources/Views/GuideView.swift` |
| LazyVGrid | 「一覽」頁 4 欄符號格子 | `Sources/Views/GridView.swift` |
| List 內的水平 ScrollView | 「最常看錯」區的橫向卡片 | `Sources/Views/GuideView.swift` |
| App Icon | Asset Catalog 的 AppIcon | `Resources/Assets.xcassets` |
| 多頁面 | 資料、圖示、每個頁面各一個檔案，App 進入點留在 `LaundryGuideApp.swift` | `Sources/Models/`、`Sources/Views/` |
| WebView 顯示網頁 | SwiftUI `WebView` 顯示 GINETEX 洗標說明；WebView 是 iOS 26 才有的 API，iOS 18–25 退回開 Safari 的 `Link` | `Sources/Views/LearnView.swift` |
| VideoPlayer 播影片 | AVKit `VideoPlayer` 播 Bundle 內的 `demo.mp4`（由 `media/demo.gif` 用 ffmpeg 轉成 H.264） | `Sources/Views/LearnView.swift`、`Resources/demo.mp4` |
| iPad 上方 tab bar 加側邊欄 | `TabView` 加 `.tabViewStyle(.sidebarAdaptable)`，`TARGETED_DEVICE_FAMILY` 為 `1,2` | `Sources/Views/ContentView.swift`、`project.yml` |
| SF Symbol 動畫 | 詳細頁小提醒的燈泡用 `.symbolEffect(.bounce)`；測驗分數旁的圖示答對 `.bounce`、答錯 `.wiggle`，換圖示用 `.symbolEffect(.replace)` | `Sources/Views/SymbolDetailView.swift`、`Sources/Views/QuizView.swift` |
| 水平滑動分頁 | 「最常看錯」用 `ScrollView` 加 `.scrollTargetBehavior(.paging)`，一頁一張卡片 | `Sources/Views/GuideView.swift` |
| dark / light mode | 顏色都用語意色（`.primary`、系統色加透明度），兩種模式都截圖確認過 | `media/dark_*.png` |
| 加分：Canvas、ViewModifier、測驗、TabView | `Glyph`／`CareIcon`、`CardStyle`、`QuizView`、四個分頁 | `Sources/Views/CareIcon.swift`、`Sources/Views/QuizView.swift`、`Sources/Views/ContentView.swift` |

## 建置方式

需要 Xcode 26 以上，iOS 最低支援 18.0（WebView 要 iOS 26 以上才會顯示，舊版本退回 Safari 連結）。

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
