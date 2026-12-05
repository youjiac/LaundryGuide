import XCTest

final class LaundryGuideUITests: XCTestCase {
    private func pause(_ seconds: Double = 1.0) {
        Thread.sleep(forTimeInterval: seconds)
    }

    @MainActor private func snap(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    @MainActor func testDemoFlow() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()

        // 圖鑑：List 內的水平 ScrollView 左右滑
        let featured = app.scrollViews["featuredScroll"]
        XCTAssertTrue(featured.waitForExistence(timeout: 5))
        pause(1.5)
        snap("guide_featured")
        featured.swipeLeft()
        pause(1.0)
        featured.swipeRight()
        pause(1.0)

        // 點進詳情（push transition＋spring 進場動畫）
        let hand = app.descendants(matching: .any).matching(identifier: "featured_手洗").firstMatch
        XCTAssertTrue(hand.waitForExistence(timeout: 5))
        hand.tap()
        XCTAssertTrue(app.navigationBars["手洗"].waitForExistence(timeout: 5))
        pause(1.8)
        snap("symbol_detail")
        app.navigationBars["手洗"].buttons.firstMatch.tap()
        pause(1.0)

        // 一覽：LazyVGrid 點開詳情 sheet
        app.tabBars.buttons["一覽"].tap()
        let cell = app.buttons["gridCell_40°C 溫和洗"]
        XCTAssertTrue(cell.waitForExistence(timeout: 5))
        pause(1.2)
        cell.tap()
        XCTAssertTrue(app.staticTexts["下方一條線：減弱攪動與脫水。"].waitForExistence(timeout: 5))
        pause(1.8)
        snap("grid_detail_sheet")
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08)).tap()  // 點 sheet 外的暗區收起
        pause(1.0)

        // 測驗：選兩題
        app.tabBars.buttons["測驗"].tap()
        let score = app.descendants(matching: .any).matching(identifier: "quizScore").firstMatch
        XCTAssertTrue(score.waitForExistence(timeout: 5))
        pause(1.2)
        let options = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "quizOption_"))
        XCTAssertEqual(options.count, 4)
        options.element(boundBy: 0).tap()
        pause(0.6)
        snap("quiz_answered")
        pause(1.5)
        options.element(boundBy: 1).tap()
        pause(1.5)
        XCTAssertTrue(score.label.hasSuffix("/ 2"))

        // 延伸閱讀：影片＋WebView（不檢查網頁內容，避免網路不穩讓測試不穩定）
        app.tabBars.buttons["延伸閱讀"].tap()
        XCTAssertTrue(app.staticTexts["App 操作示範"].waitForExistence(timeout: 5))
        _ = app.webViews.staticTexts.firstMatch.waitForExistence(timeout: 25)  // 等網頁載入；逾時也不算失敗
        pause(2.0)
        snap("learn_web_video")
    }
}
