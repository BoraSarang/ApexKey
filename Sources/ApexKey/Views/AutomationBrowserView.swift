import SwiftUI

/// 트리거 허브 — 사건 1개 + 옵션 + 대상 워크플로우를 묶은 규칙 목록.
///
/// 워크플로우(`ShortcutItem`)와 독립된 목록이다. 같은 종류의 사건을 여러 규칙으로
/// 만들 수 있고, 규칙마다 켬/끔·대상·마지막 발동 시각을 가진다.
/// 새 규칙은 `사건 선택 → 옵션 → 워크플로우 선택` 3단계로 만든다.
struct AutomationBrowserView: View {
    @EnvironmentObject var store: ConfigStore
    @Environment(\.theme) private var theme

    @State private var showingNewRule = false
    @State private var editingRule: TriggerRule?
    @State private var pendingDeletion: TriggerRule?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            if store.shortcuts.isEmpty {
                emptyWorkflows
            } else if store.triggerRules.isEmpty {
                emptyRules
            } else {
                contentList
            }
        }
        .frame(minWidth: 440, minHeight: 480)
        .background(theme.primaryBackground)
        .sheet(isPresented: $showingNewRule) {
            AutomationSettingsView()
                .environmentObject(store)
        }
        .sheet(item: $editingRule) { rule in
            AutomationSettingsView(rule: rule)
                .environmentObject(store)
        }
        .confirmationDialog(
            "ui.trigger.delete_alert_title".localizedFormat(pendingDeletion?.event.displayName ?? ""),
            isPresented: Binding(
                get: { pendingDeletion != nil },
                set: { if !$0 { pendingDeletion = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("ui.delete".localized, role: .destructive) {
                if let rule = pendingDeletion {
                    store.removeTriggerRule(id: rule.id)
                }
                pendingDeletion = nil
            }
            Button("ui.cancel".localized, role: .cancel) { pendingDeletion = nil }
        } message: {
            Text("ui.trigger.delete_alert_message".localized)
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "bolt.badge.clock")
                .frame(width: 36, height: 36)
                .font(.title3)
                .foregroundColor(theme.accentColor)
            VStack(alignment: .leading, spacing: 2) {
                Text("ui.automation.title".localized)
                    .font(.title3)
                    .fontWeight(.semibold)
                Text("ui.automation.subtitle".localized)
                    .font(.caption)
                    .foregroundColor(theme.secondaryText)
            }
            Spacer()
            Button {
                showingNewRule = true
            } label: {
                Label("ui.automation.new".localized, systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
            .disabled(store.shortcuts.isEmpty)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    // MARK: - 목록

    private var contentList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if store.orphanedTriggerRuleCount > 0 {
                    orphanNotice
                }
                VStack(spacing: 8) {
                    ForEach(store.triggerRules) { rule in
                        ruleCard(rule)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .padding(16)
        }
    }

    private var orphanNotice: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            Text("ui.trigger.orphan_notice".localizedFormat(store.orphanedTriggerRuleCount))
                .font(.caption)
                .foregroundColor(theme.secondaryText)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func ruleCard(_ rule: TriggerRule) -> some View {
        // 저장소 기준 최신값 — 토글·발동 시각 변경을 카드에 즉시 반영.
        let live = store.triggerRule(id: rule.id) ?? rule
        let targetName = store.triggerRuleTargetName(live)
        let lastFired = live.lastFiredAt ?? store.automationLastFired[live.id]
        let canTest = live.event.isWatcherSupported && targetName != nil

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color(for: live.event).opacity(0.15))
                        .frame(width: 32, height: 32)
                    Image(systemName: live.event.systemImage)
                        .font(.system(size: 14))
                        .foregroundColor(color(for: live.event))
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(live.event.displayName)
                        .font(.callout)
                        .fontWeight(.medium)
                        .foregroundColor(live.isEnabled ? theme.primaryText : theme.secondaryText)
                    HStack(spacing: 6) {
                        Image(systemName: "square.stack.3d.up")
                            .font(.caption2)
                            .foregroundColor(theme.secondaryText)
                        Text(targetName ?? "ui.trigger.no_target".localized)
                            .font(.caption2)
                            .foregroundColor(targetName == nil ? .orange : theme.secondaryText)
                        Text("·")
                            .font(.caption2)
                            .foregroundColor(theme.secondaryText)
                        Text(live.event.category.displayName)
                            .font(.caption2)
                            .foregroundColor(theme.secondaryText)
                    }
                }

                Spacer()

                Button {
                    store.testAutomationTrigger(ruleID: live.id)
                } label: {
                    Image(systemName: "play.circle")
                }
                .buttonStyle(.borderless)
                .disabled(!canTest)
                .help("ui.automation.test_now".localized)
                .accessibilityLabel("ui.automation.test_now".localized)

                Toggle("", isOn: Binding(
                    get: { store.triggerRule(id: live.id)?.isEnabled ?? live.isEnabled },
                    set: { store.setTriggerRuleEnabled(live.id, isEnabled: $0) }
                ))
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.mini)
                .help("ui.trigger.enable_help".localized)

                Menu {
                    Button("ui.edit".localized) {
                        editingRule = live
                    }
                    Button("ui.delete".localized, role: .destructive) {
                        pendingDeletion = live
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .help("ui.trigger.more".localized)
            }

            if !live.event.isWatcherSupported {
                Label("ui.trigger.unsupported".localized, systemImage: "exclamationmark.triangle")
                    .font(.caption2)
                    .foregroundColor(.orange)
            }

            HStack(spacing: 12) {
                if let lastFired {
                    Label(
                        "ui.automation.last_fired_fmt".localizedFormat(
                            lastFired.formatted(date: .abbreviated, time: .shortened)
                        ),
                        systemImage: "clock.arrow.circlepath"
                    )
                    .font(.caption2)
                    .foregroundColor(theme.secondaryText)
                } else {
                    Text("ui.trigger.never_fired".localized)
                        .font(.caption2)
                        .foregroundColor(theme.secondaryText)
                }
                if !live.isEnabled {
                    Text("ui.trigger.disabled_badge".localized)
                        .font(.caption2)
                        .foregroundColor(theme.secondaryText)
                }
            }
        }
        .padding(10)
        .background(theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .opacity(live.isEnabled ? 1 : 0.75)
    }

    // MARK: - 빈 상태

    private var emptyWorkflows: some View {
        VStack(spacing: 12) {
            Image(systemName: "bolt.badge.clock")
                .font(.system(size: 40))
                .foregroundColor(theme.secondaryText)
            Text("ui.automation.no_workflows".localized)
                .font(.callout)
                .foregroundColor(theme.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyRules: some View {
        VStack(spacing: 12) {
            Image(systemName: "bolt.badge.clock")
                .font(.system(size: 40))
                .foregroundColor(theme.secondaryText)
            Text("ui.automation.no_automations".localized)
                .font(.callout)
                .foregroundColor(theme.secondaryText)
            Text("ui.trigger.empty_hint".localized)
                .font(.caption)
                .foregroundColor(theme.secondaryText)
                .multilineTextAlignment(.center)
            Button {
                showingNewRule = true
            } label: {
                Label("ui.automation.new".localized, systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }

    // MARK: - 색상

    private func color(for trigger: AutomationTrigger) -> Color {
        switch trigger.category {
        case .time: return .blue
        case .filesystem: return .green
        case .hardware: return .gray
        case .network: return .teal
        case .power: return .yellow
        case .system: return .indigo
        }
    }
}
