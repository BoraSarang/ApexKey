import XCTest
@testable import ApexKey

/// 독립 런처 표시 규칙 (LauncherFilter) 단위 테스트
final class LauncherFilterTests: XCTestCase {

    private func shortcut(
        name: String,
        combo: HotKeyCombo = .empty,
        description: String = "",
        steps: [ShortcutStep] = [],
        lastRunAt: Date? = nil
    ) -> ShortcutItem {
        ShortcutItem(name: name, steps: steps, combo: combo, description: description, lastRunAt: lastRunAt)
    }

    private func app(
        name: String,
        bundleID: String,
        category: AppCategory = .uncategorized
    ) -> AppItem {
        AppItem(name: name, bundleID: bundleID, path: "/Applications/\(name).app", category: category)
    }

    // MARK: - 워크플로우 검색

    func testWorkflowSearchByName() {
        let items = [shortcut(name: "새 채팅"), shortcut(name: "볼륨 정리")]
        let result = LauncherFilter.workflows(items, query: "채팅", unassignedOnly: false)
        XCTAssertEqual(result.map(\.name), ["새 채팅"])
    }

    func testWorkflowSearchByDescription() {
        let items = [
            shortcut(name: "A", description: "회의실 예약 자동화"),
            shortcut(name: "B", description: "그냥 실행")
        ]
        let result = LauncherFilter.workflows(items, query: "예약", unassignedOnly: false)
        XCTAssertEqual(result.map(\.name), ["A"])
    }

    func testWorkflowSearchByStepTitle() {
        let step = ShortcutStep(type: .launchApp, target: "com.example.App", title: "Xcode 열기")
        let items = [
            shortcut(name: "A", steps: [step]),
            shortcut(name: "B")
        ]
        let result = LauncherFilter.workflows(items, query: "Xcode", unassignedOnly: false)
        XCTAssertEqual(result.map(\.name), ["A"])
    }

    func testWorkflowSearchEmptyQueryKeepsAll() {
        let items = [shortcut(name: "A"), shortcut(name: "B")]
        XCTAssertEqual(
            LauncherFilter.workflows(items, query: "   ", unassignedOnly: false).count,
            2
        )
    }

    // MARK: - 미지정 필터

    func testUnassignedOnlyFilterAndCount() {
        let items = [
            shortcut(name: "지정됨", combo: HotKeyCombo(keyCode: 0, modifiers: 256)),
            shortcut(name: "미지정 1"),
            shortcut(name: "미지정 2")
        ]
        let filtered = LauncherFilter.workflows(items, query: "", unassignedOnly: true)
        XCTAssertEqual(filtered.map(\.name), ["미지정 1", "미지정 2"])
        XCTAssertEqual(LauncherFilter.unassignedCount(items), 2)
        XCTAssertEqual(LauncherFilter.unassignedCount([]), 0)
    }

    func testUnassignedOnlyCombinesWithQuery() {
        let items = [shortcut(name: "알파"), shortcut(name: "베타")]
        let result = LauncherFilter.workflows(items, query: "알파", unassignedOnly: true)
        XCTAssertEqual(result.map(\.name), ["알파"])
    }

    // MARK: - 워크플로우 정렬

    func testWorkflowsSortedByLastRunThenName() {
        let now = Date()
        let old = shortcut(name: "Old", lastRunAt: now.addingTimeInterval(-100))
        let new = shortcut(name: "New", lastRunAt: now)
        let neverB = shortcut(name: "Beta")
        let neverA = shortcut(name: "Alpha")
        let result = LauncherFilter.workflows([neverB, old, neverA, new], query: "", unassignedOnly: false)
        XCTAssertEqual(result.map(\.name), ["New", "Old", "Alpha", "Beta"])
    }

    // MARK: - 앱 검색

    func testAppSearchByNameAndBundleID() {
        let apps = [
            app(name: "Safari", bundleID: "com.apple.Safari"),
            app(name: "Xcode", bundleID: "com.apple.dt.Xcode"),
            app(name: "메모", bundleID: "com.apple.Notes")
        ]
        XCTAssertEqual(LauncherFilter.apps(apps, query: "saf").map(\.name), ["Safari"])
        XCTAssertEqual(LauncherFilter.apps(apps, query: "dt.Xcode").map(\.name), ["Xcode"])
        XCTAssertEqual(LauncherFilter.apps(apps, query: "ㅁㅁ").map(\.name), ["메모"])
        XCTAssertEqual(LauncherFilter.apps(apps, query: "없는앱").map(\.name), [])
    }

    func testAppSearchKeyboardLayoutMistype() {
        let apps = [
            app(name: "연락처", bundleID: "com.apple.AddressBook"),
            app(name: "Safari", bundleID: "com.apple.Safari"),
            app(name: "메모", bundleID: "com.apple.Notes")
        ]
        // 영문 자판으로 `dus`(ㅇㅕㄴ = 연)를 입력해도 연락처를 찾는다.
        XCTAssertEqual(LauncherFilter.apps(apps, query: "dus").map(\.name), ["연락처"])
        // 영문 키 시퀀스 전체 입력도 동일하게 매칭된다.
        XCTAssertEqual(LauncherFilter.apps(apps, query: "dusfkrcj").map(\.name), ["연락처"])
        // 반대 방향: 한글 자판으로 `safari`를 치면 ㄴㅁㄹㅁㄱㅑ가 되어 영문 앱명과 매칭된다.
        XCTAssertEqual(LauncherFilter.apps(apps, query: "ㄴㅁㄹㅁㄱㅑ").map(\.name), ["Safari"])
    }

    func testWorkflowSearchKeyboardLayoutMistype() {
        let items = [shortcut(name: "연락처 열기"), shortcut(name: "메모 열기")]
        let result = LauncherFilter.workflows(items, query: "dus", unassignedOnly: false)
        XCTAssertEqual(result.map(\.name), ["연락처 열기"])
    }

    func testAppSearchEmptyQuerySortedByName() {
        let apps = [app(name: "Zed", bundleID: "a"), app(name: "Alfred", bundleID: "b")]
        XCTAssertEqual(LauncherFilter.apps(apps, query: "").map(\.name), ["Alfred", "Zed"])
    }

    // MARK: - 앱 섹션

    func testAppGroupsRecentFirstAndNotDuplicated() {
        let safari = app(name: "Safari", bundleID: "com.apple.Safari", category: .utilities)
        let xcode = app(name: "Xcode", bundleID: "com.apple.dt.Xcode", category: .productivity)
        let apps = [safari, xcode]

        let groups = LauncherFilter.appGroups(apps: apps, recentBundleIDs: ["com.apple.Safari"])
        XCTAssertEqual(groups.count, 2)
        XCTAssertEqual(groups[0].section, .recent)
        XCTAssertEqual(groups[0].apps.map(\.bundleID), ["com.apple.Safari"])
        // 최근 섹션에 나온 앱은 카테고리 섹션에 다시 나오지 않는다.
        let categorizedIDs = groups.dropFirst().flatMap { $0.apps.map(\.bundleID) }
        XCTAssertFalse(categorizedIDs.contains("com.apple.Safari"))
        XCTAssertTrue(categorizedIDs.contains("com.apple.dt.Xcode"))
    }

    func testAppGroupsIgnoresUnknownAndDuplicateRecentIDs() {
        let safari = app(name: "Safari", bundleID: "com.apple.Safari", category: .utilities)
        let groups = LauncherFilter.appGroups(
            apps: [safari],
            recentBundleIDs: ["com.unknown.App", "com.apple.Safari", "com.apple.Safari"]
        )
        // 미등록 번들은 무시하고 중복은 한 번만. 최근 섹션에 나온 앱은 카테고리에 다시 나오지 않으므로
        // 이 입력에서는 최근 섹션 하나만 남는다.
        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(groups[0].section, .recent)
        XCTAssertEqual(groups[0].apps.map(\.bundleID), ["com.apple.Safari"])
    }

    func testAppGroupsNoRecentSectionWhenEmpty() {
        let apps = [app(name: "Safari", bundleID: "com.apple.Safari", category: .utilities)]
        let groups = LauncherFilter.appGroups(apps: apps, recentBundleIDs: [])
        XCTAssertEqual(groups.map(\.section), [.category(.utilities)])
    }

    func testAppGroupsFollowsCategoryOrderAndSortsWithinSection() {
        let apps = [
            app(name: "Zeta", bundleID: "z", category: .utilities),
            app(name: "Alpha", bundleID: "a", category: .productivity),
            app(name: "Beta", bundleID: "b", category: .productivity)
        ]
        let groups = LauncherFilter.appGroups(apps: apps, recentBundleIDs: [])
        XCTAssertEqual(groups.map(\.section), [.category(.productivity), .category(.utilities)])
        XCTAssertEqual(groups[0].apps.map(\.name), ["Alpha", "Beta"])
        XCTAssertEqual(groups[1].apps.map(\.name), ["Zeta"])
    }

    // MARK: - 공통

    func testScopeTitleKeysAreDistinct() {
        let keys = LauncherScope.allCases.map(\.titleKey)
        XCTAssertEqual(Set(keys).count, LauncherScope.allCases.count)
    }
}
