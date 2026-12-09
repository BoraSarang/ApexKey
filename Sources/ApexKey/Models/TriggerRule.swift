import Foundation

/// 최상위 트리거 규칙 — "사건 1개 + 조건 + 대상 워크플로우".
///
/// 워크플로우(`ShortcutItem`)와 독립된 목록으로 저장한다. 같은 종류의 사건을 여러 규칙으로
/// 만들 수 있고, 규칙마다 켬/끔·대상 워크플로우·마지막 발동 시각을 가진다.
///
/// v1 범위: 사건(트리거 종류)을 고르고, 그 사건의 옵션을 정한 뒤, 실행할 워크플로우를
/// 고른다. 동작을 직접 추가하지는 않는다 — 동작은 워크플로우가 소유한다.
struct TriggerRule: Identifiable, Codable, Hashable {
    var id: UUID
    /// 꺼진 규칙은 감시자에 등록하지 않는다. 사용자가 "안 쓰는 규칙"을 지우지 않고
    /// 끌 수 있어야 한다.
    var isEnabled: Bool
    /// 사건 1개. 사건 내부의 eventTypes·경로·시간·반복 규칙 등이 조건(필터) 역할을 한다.
    var event: AutomationTrigger
    /// 발동 시 실행할 워크플로우. 워크플로우가 삭제되면 nil이 될 수 있다.
    var targetShortcutID: UUID?
    /// 마지막 발동 시각 — 재실행 후에도 표시할 수 있도록 규칙에 영속한다.
    var lastFiredAt: Date?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        isEnabled: Bool = true,
        event: AutomationTrigger,
        targetShortcutID: UUID? = nil,
        lastFiredAt: Date? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.isEnabled = isEnabled
        self.event = event
        self.targetShortcutID = targetShortcutID
        self.lastFiredAt = lastFiredAt
        self.createdAt = createdAt
    }

    /// 실제로 감시자가 붙을 수 있는 상태인지 — 켜져 있고, 지원되는 사건이며, 대상이 있다.
    var isRunnable: Bool {
        isEnabled && event.isWatcherSupported && targetShortcutID != nil
    }
}
