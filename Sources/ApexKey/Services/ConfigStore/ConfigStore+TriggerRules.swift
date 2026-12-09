import Foundation

/// 트리거 규칙 저장 — SwiftData 스키마를 건드리지 않고 UserDefaults(JSON)로 격리한다.
///
/// 기존 `ShortcutItem.automations`는 이전하지 않는다(사용자 결정: 전부 지우고 새 구성).
/// `AutomationTrigger`는 associated-value enum이라 케이스가 바뀌면 구버전 해독이 깨질 수
/// 있으므로, 새 형식은 별도 키(`triggerRules.v1`)에만 기록한다.
extension ConfigStore {
    /// 앱 시작 시 1회 호출. 저장된 규칙이 없으면 빈 목록.
    func loadTriggerRules() {
        isLoadingTriggerRules = true
        defer { isLoadingTriggerRules = false }

        guard let data = defaults.data(forKey: PrefKeys.triggerRules),
              let rules = try? JSONDecoder().decode([TriggerRule].self, from: data) else {
            triggerRules = []
            return
        }
        triggerRules = rules.sorted { $0.createdAt < $1.createdAt }
    }

    /// 규칙 목록 저장. 로드 중에는 읽은 값을 그대로 되쓰지 않는다.
    func saveTriggerRules() {
        guard !isLoadingTriggerRules else { return }
        guard let data = try? JSONEncoder().encode(triggerRules) else { return }
        defaults.set(data, forKey: PrefKeys.triggerRules)
    }

    // MARK: - 규칙 CRUD

    func triggerRule(id: UUID) -> TriggerRule? {
        triggerRules.first { $0.id == id }
    }

    func addTriggerRule(_ rule: TriggerRule) {
        triggerRules.append(rule)
        configureAutomationManager()
    }

    func updateTriggerRule(_ rule: TriggerRule) {
        guard let index = triggerRules.firstIndex(where: { $0.id == rule.id }) else { return }
        triggerRules[index] = rule
        configureAutomationManager()
    }

    func removeTriggerRule(id: UUID) {
        triggerRules.removeAll { $0.id == id }
        configureAutomationManager()
    }

    func setTriggerRuleEnabled(_ id: UUID, isEnabled: Bool) {
        guard let index = triggerRules.firstIndex(where: { $0.id == id }) else { return }
        triggerRules[index].isEnabled = isEnabled
        configureAutomationManager()
    }

    /// 발동 시각 기록 — 규칙의 `lastFiredAt`과 화면 표시용 사전을 함께 갱신한다.
    func markTriggerRuleFired(id: UUID, at date: Date = Date()) {
        automationLastFired[id] = date
        guard let index = triggerRules.firstIndex(where: { $0.id == id }) else { return }
        triggerRules[index].lastFiredAt = date
    }

    /// 대상 워크플로우 이름 — 삭제된 워크플로우는 nil.
    func triggerRuleTargetName(_ rule: TriggerRule) -> String? {
        guard let targetID = rule.targetShortcutID else { return nil }
        return shortcuts.first { $0.id == targetID }?.name
    }

    /// 대상 워크플로우가 사라진 규칙 수 (목록 안내용)
    var orphanedTriggerRuleCount: Int {
        triggerRules.filter { rule in
            guard let targetID = rule.targetShortcutID else { return true }
            return !shortcuts.contains { $0.id == targetID }
        }.count
    }
}
