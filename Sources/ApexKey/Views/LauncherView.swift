//
//  LauncherView.swift
//  ApexKey
//
//  독립 런처 (⌥L) — 워크플로우 단일 열 + 앱 타일 그리드
//

import AppKit
import SwiftUI

/// 앱 타일 그리드와 워크플로우 목록을 한 화면에 보여주는 런처.
/// 표시 규칙(검색·정렬·섹션)은 `LauncherFilter`가 담당하고 이 뷰는 렌더링과
/// 선택 이동/실행만 담당한다.
struct LauncherView: View {
    @EnvironmentObject private var store: ConfigStore
    @Environment(\.theme) private var theme

    @State private var scope: LauncherScope = .all
    @State private var searchText = ""
    @State private var unassignedOnly = false
    @State private var selectedIndex = 0
    @FocusState private var isSearchFocused: Bool

    /// 키보드 선택 단위 — 워크플로우/앱을 하나의 목록으로 취급한다.
    private enum LauncherEntry: Hashable {
        case workflow(UUID)
        case app(UUID)
    }

    // MARK: - 표시 데이터

    private var workflows: [ShortcutItem] {
        LauncherFilter.workflows(store.shortcuts, query: searchText, unassignedOnly: unassignedOnly)
    }

    private var apps: [AppItem] {
        LauncherFilter.apps(store.visibleApps(), query: searchText)
    }

    private var appGroups: [LauncherAppGroup] {
        LauncherFilter.appGroups(
            apps: apps,
            recentBundleIDs: PaletteAppRecents.recents().map(\.bundleID)
        )
    }

    private var entries: [LauncherEntry] {
        let workflowEntries = workflows.map { LauncherEntry.workflow($0.id) }
        let appEntries = appGroups.flatMap { group in
            group.apps.map { LauncherEntry.app($0.id) }
        }
        switch scope {
        case .all:       return workflowEntries + appEntries
        case .workflows: return workflowEntries
        case .apps:      return appEntries
        }
    }

    private var selectedEntry: LauncherEntry? {
        guard entries.indices.contains(selectedIndex) else { return nil }
        return entries[selectedIndex]
    }

    private var showsWorkflows: Bool { scope == .all || scope == .workflows }
    private var showsApps: Bool { scope == .all || scope == .apps }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            content
            Divider()
            footer
        }
        .frame(width: 720, height: 520)
        .background(theme.primaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(theme.secondaryBorder)
        }
        .onAppear {
            isSearchFocused = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .launcherDidShow)) { _ in
            searchText = ""
            scope = .all
            unassignedOnly = false
            selectedIndex = 0
            DispatchQueue.main.async { isSearchFocused = true }
        }
        .onChange(of: searchText) { _, _ in selectedIndex = 0 }
        .onChange(of: scope) { _, _ in selectedIndex = 0 }
        .onChange(of: unassignedOnly) { _, _ in selectedIndex = 0 }
        .onKeyPress(.upArrow) { moveSelection(by: -1) }
        .onKeyPress(.downArrow) { moveSelection(by: 1) }
        .onKeyPress(.escape) {
            close()
            return .handled
        }
    }

    // MARK: - 헤더 (검색 + 범위)

    private var header: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(theme.secondaryText)
                TextField("ui.launcher.search.placeholder".localized, text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 15))
                    .foregroundColor(theme.primaryText)
                    .focused($isSearchFocused)
                    .onSubmit { runSelected() }
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(theme.tertiaryText)
                    }
                    .buttonStyle(.plain)
                }
                Text("ui.launcher.esc_key".localized)
                    .font(.caption)
                    .foregroundColor(theme.secondaryText.opacity(0.6))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(theme.inputBackground)
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(theme.inputBorder)
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))

            HStack(spacing: 8) {
                scopePicker
                if scope != .apps {
                    unassignedChip
                }
                Spacer()
                Text("ui.launcher.result_count".localizedFormat(entries.count))
                    .font(.caption)
                    .foregroundColor(theme.tertiaryText)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    private var scopePicker: some View {
        HStack(spacing: 2) {
            ForEach(LauncherScope.allCases) { item in
                Button {
                    scope = item
                } label: {
                    Text(item.titleKey.localized)
                        .font(.system(size: 12, weight: scope == item ? .semibold : .regular))
                        .foregroundColor(scope == item ? theme.primaryText : theme.secondaryText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background {
                            if scope == item {
                                Capsule().fill(theme.sidebarSelectedBackground)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .background(theme.tertiaryBackground)
        .clipShape(Capsule())
    }

    private var unassignedChip: some View {
        Button {
            unassignedOnly.toggle()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: unassignedOnly ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 10))
                Text("ui.launcher.unassigned".localized)
                    .font(.system(size: 11))
            }
            .foregroundColor(unassignedOnly ? theme.accentColor : theme.secondaryText)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background {
                Capsule()
                    .fill(unassignedOnly
                          ? theme.accentColor.opacity(0.16)
                          : theme.tertiaryBackground)
            }
            .overlay {
                Capsule()
                    .stroke(unassignedOnly ? theme.accentColor.opacity(0.4) : theme.secondaryBorder)
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .help("ui.launcher.unassigned_help".localized)
    }

    // MARK: - 목록

    private var content: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    if showsWorkflows, !workflows.isEmpty {
                        sectionLabel("ui.launcher.section.workflows".localized)
                        ForEach(workflows) { shortcut in
                            workflowRow(shortcut)
                        }
                    }
                    if showsApps {
                        ForEach(Array(appGroups.enumerated()), id: \.offset) { _, group in
                            appSection(group)
                        }
                    }
                    if entries.isEmpty {
                        emptyState
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .onChange(of: selectedEntry) { _, entry in
                guard let entry else { return }
                withAnimation(.easeOut(duration: 0.12)) {
                    proxy.scrollTo(entry, anchor: .center)
                }
            }
        }
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(theme.secondaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
            .padding(.top, 6)
            .padding(.bottom, 2)
    }

    private func workflowRow(_ shortcut: ShortcutItem) -> some View {
        let isSelected = selectedEntry == .workflow(shortcut.id)
        return Button {
            runWorkflow(id: shortcut.id)
        } label: {
            HStack(spacing: 10) {
                workflowIcon(shortcut)
                VStack(alignment: .leading, spacing: 1) {
                    highlighted(shortcut.name)
                        .font(.system(size: 13, weight: .medium))
                        .lineLimit(1)
                    Text(workflowSubtitle(shortcut))
                        .font(.system(size: 11))
                        .foregroundColor(theme.secondaryText)
                        .lineLimit(1)
                }
                Spacer(minLength: 8)
                if shortcut.combo.isEmpty {
                    Text("ui.launcher.no_hotkey".localized)
                        .font(.system(size: 10))
                        .foregroundColor(theme.tertiaryText)
                } else {
                    KeycapView(combo: shortcut.combo, style: store.keycapStyle)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(theme.accentColor.opacity(0.16))
                }
            }
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(theme.accentColor.opacity(0.4))
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .id(LauncherEntry.workflow(shortcut.id))
    }

    private func workflowIcon(_ shortcut: ShortcutItem) -> some View {
        let color = shortcutColor(shortcut.color)
        return ZStack {
            RoundedRectangle(cornerRadius: 7)
                .fill(color.opacity(0.18))
            if let symbol = shortcut.icon.systemImage {
                Image(systemName: symbol)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(color)
            } else if let emoji = shortcut.icon.emojiCharacter {
                Text(String(emoji))
                    .font(.system(size: 14))
            } else {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 12))
                    .foregroundColor(color)
            }
        }
        .frame(width: 28, height: 28)
    }

    private func workflowSubtitle(_ shortcut: ShortcutItem) -> String {
        let desc = shortcut.description.trimmingCharacters(in: .whitespacesAndNewlines)
        if !desc.isEmpty { return desc }
        return "palette.steps_fmt".localizedFormat(shortcut.steps.count)
    }

    @ViewBuilder
    private func appSection(_ group: LauncherAppGroup) -> some View {
        sectionLabel(appSectionTitle(group.section))
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 8)], spacing: 8) {
            ForEach(group.apps) { app in
                appTile(app)
            }
        }
        .padding(.bottom, 4)
    }

    private func appSectionTitle(_ section: LauncherAppSection) -> String {
        switch section {
        case .recent:
            return "ui.launcher.section.recent".localized
        case .category(let category):
            return category.displayName
        }
    }

    private func appTile(_ app: AppItem) -> some View {
        LauncherAppTile(
            app: app,
            isSelected: selectedEntry == .app(app.id),
            onRun: { runApp(app) },
            onInfo: { revealInMainPanel(app) }
        )
        .id(LauncherEntry.app(app.id))
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 22))
                .foregroundColor(theme.tertiaryText)
            Text(emptyMessage)
                .font(.system(size: 12))
                .foregroundColor(theme.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }

    private var emptyMessage: String {
        switch scope {
        case .workflows: return "ui.launcher.no_workflows".localized
        case .apps:      return "ui.launcher.no_apps".localized
        case .all:       return "ui.launcher.empty".localized
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            Text("ui.launcher.footer.navigate".localized)
            Text("ui.launcher.footer.run".localized)
            Text("ui.launcher.footer.close".localized)
            Spacer()
            Text("ui.launcher.footer.info".localized)
        }
        .font(.caption)
        .foregroundColor(theme.secondaryText.opacity(0.7))
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
    }

    // MARK: - 선택·실행

    private func moveSelection(by delta: Int) -> KeyPress.Result {
        guard !entries.isEmpty else { return .handled }
        selectedIndex = (selectedIndex + delta + entries.count) % entries.count
        return .handled
    }

    private func runSelected() {
        guard let entry = selectedEntry else { return }
        switch entry {
        case .workflow(let id):
            runWorkflow(id: id)
        case .app(let id):
            guard let app = store.visibleApps().first(where: { $0.id == id }) else { return }
            runApp(app)
        }
    }

    private func runWorkflow(id: UUID) {
        guard let current = store.shortcuts.first(where: { $0.id == id }) else { return }
        close()
        store.executeShortcutStats(current)
    }

    private func runApp(_ app: AppItem) {
        close()
        PaletteAppRecents.record(bundleID: app.bundleID, name: app.name, path: app.path)
        AppSwitcher.activate(bundleID: app.bundleID, path: app.path)
    }

    /// 앱 타일 ⓘ — 메인 패널에서 상세를 연다 (앱 선택은 MainWindowView가 담당).
    private func revealInMainPanel(_ app: AppItem) {
        close()
        NotificationCenter.default.post(
            name: .openAppInMainPanel,
            object: nil,
            userInfo: ["bundleID": app.bundleID]
        )
    }

    private func close() {
        (NSApp.delegate as? AppDelegate)?.hideLauncher()
    }

    // MARK: - 강조·색상

    /// 매칭 구간 강조 (CommandPaletteView와 동일 규칙 — 초성 매칭 포함).
    /// 한글↔영문 자판 변환 질의도 순서대로 시도해 `dus` → `연` 구간을 강조한다.
    private func highlighted(_ title: String) -> Text {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return Text(title) }
        let ranges = HangulKeyboard.queryVariants(q).lazy
            .compactMap { PaletteMatch.matchRanges(in: title, query: $0) }
            .first { !$0.isEmpty }
        guard let ranges else { return Text(title) }
        var parts: [Text] = []
        var cur = title.startIndex
        for r in ranges {
            if cur < r.lowerBound {
                parts.append(Text(title[cur ..< r.lowerBound]))
            }
            parts.append(Text(title[r]).bold().foregroundColor(theme.accentColor))
            cur = r.upperBound
        }
        if cur < title.endIndex {
            parts.append(Text(title[cur...]))
        }
        guard let first = parts.first else { return Text(title) }
        return parts.dropFirst().reduce(first, +)
    }

    private func shortcutColor(_ color: ShortcutColor) -> Color {
        switch color {
        case .red: return .red
        case .orange: return .orange
        case .yellow: return .yellow
        case .green: return .green
        case .mint: return .mint
        case .teal: return .teal
        case .cyan: return .cyan
        case .blue: return .blue
        case .indigo: return .indigo
        case .purple: return .purple
        case .pink: return .pink
        case .brown: return .brown
        case .gray: return .gray
        }
    }
}

// MARK: - 앱 타일

/// 앱 타일 — 클릭 실행, 호버 시 ⓘ로 메인 패널 상세 이동.
private struct LauncherAppTile: View {
    @Environment(\.theme) private var theme
    let app: AppItem
    let isSelected: Bool
    let onRun: () -> Void
    let onInfo: () -> Void

    @State private var hovering = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: onRun) {
                HStack(spacing: 8) {
                    icon
                    VStack(alignment: .leading, spacing: 1) {
                        Text(app.name)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(theme.primaryText)
                            .lineLimit(1)
                        Text(app.category.displayName)
                            .font(.system(size: 10))
                            .foregroundColor(theme.tertiaryText)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected
                              ? theme.accentColor.opacity(0.16)
                              : theme.cardBackground)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isSelected ? theme.accentColor.opacity(0.4) : theme.cardBorder)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if hovering || isSelected {
                Button(action: onInfo) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 11))
                        .foregroundColor(theme.secondaryText)
                }
                .buttonStyle(.plain)
                .help("ui.launcher.show_in_panel".localized)
                .padding(5)
            }
        }
        .onHover { hovering = $0 }
    }

    @ViewBuilder
    private var icon: some View {
        if let image = AppIconCache.icon(for: app) {
            Image(nsImage: image)
                .resizable()
                .interpolation(.high)
                .frame(width: 32, height: 32)
        } else {
            RoundedRectangle(cornerRadius: 7)
                .fill(theme.tertiaryBackground)
                .frame(width: 32, height: 32)
                .overlay {
                    Image(systemName: "app.dashed")
                        .font(.system(size: 14))
                        .foregroundColor(theme.tertiaryText)
                }
        }
    }
}
