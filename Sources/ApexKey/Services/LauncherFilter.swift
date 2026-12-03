import Foundation

/// 런처 상단 세그먼트 — 전체 / 워크플로우 / 앱
enum LauncherScope: String, CaseIterable, Identifiable {
    case all
    case workflows
    case apps

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .all:       return "ui.launcher.scope.all"
        case .workflows: return "ui.launcher.scope.workflows"
        case .apps:      return "ui.launcher.scope.apps"
        }
    }
}

/// 앱 그리드 섹션 — 최근/자주 1개 + 카테고리 섹션들
enum LauncherAppSection: Equatable {
    case recent
    case category(AppCategory)
}

struct LauncherAppGroup: Equatable {
    let section: LauncherAppSection
    let apps: [AppItem]
}

/// 독립 런처의 표시 목록을 만드는 순수 함수 모음.
/// 뷰와 분리해 정렬·검색·섹션 규칙을 단위테스트한다.
enum LauncherFilter {
    // MARK: - 워크플로우

    /// 이름·설명·단계 제목까지 검색한다. 단축키가 없는 워크플로우도
    /// 검색으로 찾을 수 있어야 한다는 요구의 구현부.
    static func workflows(_ shortcuts: [ShortcutItem], query: String, unassignedOnly: Bool) -> [ShortcutItem] {
        var list = shortcuts
        if unassignedOnly {
            list = list.filter { $0.combo.isEmpty }
        }
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if !q.isEmpty {
            let queries = HangulKeyboard.queryVariants(q)
            list = list.filter { workflowMatches($0, queries: queries) }
        }
        return list.sorted { lhs, rhs in
            let lDate = lhs.lastRunAt ?? .distantPast
            let rDate = rhs.lastRunAt ?? .distantPast
            if lDate != rDate { return lDate > rDate }
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
    }

    static func workflowMatches(_ shortcut: ShortcutItem, query: String) -> Bool {
        workflowMatches(shortcut, queries: HangulKeyboard.queryVariants(query))
    }

    private static func workflowMatches(_ shortcut: ShortcutItem, queries: [String]) -> Bool {
        guard !queries.isEmpty else { return false }
        let texts = [shortcut.name, shortcut.description] + shortcut.steps.map(\.title)
        return texts.contains { text in
            queries.contains { PaletteMatch.matchesRanges(text: text, query: $0) }
        }
    }

    /// `미지정` 칩에 표시할 개수.
    static func unassignedCount(_ shortcuts: [ShortcutItem]) -> Int {
        shortcuts.filter { $0.combo.isEmpty }.count
    }

    // MARK: - 앱

    /// 앱 이름·번들ID 검색. 결과는 이름순 고정.
    static func apps(_ apps: [AppItem], query: String) -> [AppItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        var list = apps
        if !q.isEmpty {
            let queries = HangulKeyboard.queryVariants(q)
            list = list.filter { appMatches($0, queries: queries) }
        }
        return sortedByName(list)
    }

    static func appMatches(_ app: AppItem, query: String) -> Bool {
        appMatches(app, queries: HangulKeyboard.queryVariants(query))
    }

    private static func appMatches(_ app: AppItem, queries: [String]) -> Bool {
        guard !queries.isEmpty else { return false }
        if queries.contains(where: { PaletteMatch.matchesRanges(text: app.name, query: $0) }) {
            return true
        }
        let lowerBundle = app.bundleID.lowercased()
        return queries.contains { lowerBundle.contains($0.lowercased()) }
    }

    /// 최근/자주 섹션을 먼저, 나머지를 카테고리 순서로 묶는다.
    /// - recentBundleIDs: 최근 사용 순서. 중복·미등록 번들은 무시한다.
    /// - 최근 섹션에 나온 앱은 카테고리 섹션에서 제외해 같은 타일이 두 번 보이지 않게 한다.
    static func appGroups(
        apps: [AppItem],
        recentBundleIDs: [String],
        order: [AppCategory] = AppCategory.allCases
    ) -> [LauncherAppGroup] {
        var byBundle: [String: AppItem] = [:]
        for app in apps where byBundle[app.bundleID] == nil {
            byBundle[app.bundleID] = app
        }

        var recent: [AppItem] = []
        var recentIDs: Set<UUID> = []
        for bundleID in recentBundleIDs {
            guard let app = byBundle[bundleID], !recentIDs.contains(app.id) else { continue }
            recent.append(app)
            recentIDs.insert(app.id)
        }

        var groups: [LauncherAppGroup] = []
        if !recent.isEmpty {
            groups.append(LauncherAppGroup(section: .recent, apps: recent))
        }

        let remaining = apps.filter { !recentIDs.contains($0.id) }
        for category in order {
            let list = sortedByName(remaining.filter { $0.category == category })
            guard !list.isEmpty else { continue }
            groups.append(LauncherAppGroup(section: .category(category), apps: list))
        }
        return groups
    }

    static func sortedByName(_ apps: [AppItem]) -> [AppItem] {
        apps.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
