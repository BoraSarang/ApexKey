import Foundation
import SwiftData
import AppKit
import Combine

/// ConfigStore 영역 분할 (R-10) — 동일 클래스 extension, public API 동결.
extension ConfigStore {
    /// 모든 트리거 규칙 수 (사이드바 배지) — 꺼진 규칙도 사용자가 관리 중인 규칙이므로 포함.
    var automationTriggerCount: Int {
        triggerRules.count
    }

    /// 감시자가 없어 실제 발동하지 않는 규칙 수 (UI에서 "준비 중" 안내용)
    var unimplementedTriggerCount: Int {
        triggerRules.filter { !$0.event.isWatcherSupported }.count
    }

    // MARK: - 개인 자동화 연동

    /// "지금 테스트" — 사건 입력을 흉내 내 대상 워크플로우를 즉시 실행한다.
    ///
    /// 꺼진 규칙도 테스트할 수 있다(자동 발동만 끈 것). 실제 발동과 달리 감시자 등록
    /// 상태에 의존하지 않는다. 마지막 발동 시각도 함께 기록한다.
    func testAutomationTrigger(ruleID: UUID) {
        guard let rule = triggerRule(id: ruleID) else { return }
        guard rule.event.isWatcherSupported else { return }
        markTriggerRuleFired(id: ruleID)
        guard let shortcutID = rule.targetShortcutID else {
            Logger.error("E-MAC-AUTO-8002", "테스트 실패 — 대상 워크플로우 없음: \(rule.event.displayName)")
            return
        }
        let event = TriggerEventData(
            triggerID: rule.event.id,
            triggerType: "manual",
            timestamp: Date(),
            data: ["manual": .boolean(true)]
        )
        runAutomation(shortcutID: shortcutID, trigger: rule.event, input: event.toVariableValue())
    }

    /// AutomationManager에 트리거 규칙 등록 + 콜백 연결 + RunShortcut 조회 주입
    func configureAutomationManager() {
        let automationManager = AutomationManager.shared
        automationManager.onTriggerFired = { [weak self] ruleID, event in
            guard let self else { return }
            guard let rule = self.triggerRule(id: ruleID) else { return }
            self.markTriggerRuleFired(id: ruleID)
            guard let shortcutID = rule.targetShortcutID else {
                Logger.error("E-MAC-AUTO-8002", "발동 실패 — 대상 워크플로우 없음: \(rule.event.displayName)")
                return
            }
            self.runAutomation(shortcutID: shortcutID, trigger: rule.event, input: event.toVariableValue())
        }
        ExecutionEngine.shared.shortcutProvider = { [weak self] shortcutID in
            // E-MAC-ACT-3006: 실행이 백그라운드로 옮겨져 이 클로저가 **오프메인에서** 불린다
            // (Run Shortcut 단계가 하위 단축어를 조회할 때). `shortcuts`는 MainActor 상태라
            // 직접 읽으면 데이터 경쟁이므로 메인으로 한 번 홉한다.
            //
            // main.sync 영구 대기 금지: 메인런루프가 실행큐를 기다리는 역방향 대기와 만나면
            // 교착한다. async+세마포어 5초 상한으로 조회 실패는 nil(단계 실패)로 처리한다.
            guard let self else { return nil }
            if Thread.isMainThread {
                return self.shortcuts.first(where: { $0.id == shortcutID })
            }
            var resolved: ShortcutItem?
            let sem = DispatchSemaphore(value: 0)
            DispatchQueue.main.async {
                resolved = self.shortcuts.first(where: { $0.id == shortcutID })
                sem.signal()
            }
            if sem.wait(timeout: .now() + 5) == .timedOut {
                Logger.error("E-MAC-FLOW-7007", "Run Shortcut 조회 타임아웃 (메인 응답 없음)")
                return nil
            }
            return resolved
        }
        // T-222: 자동화 카탈로그가 전체 목록을 조회한다 — shortcutProvider와 같은 이유로
        // MainActor 상태를 오프메인에서 직접 읽지 않는다.
        ExecutionEngine.shared.shortcutListProvider = { [weak self] in
            guard let self else { return [] }
            if Thread.isMainThread { return self.shortcuts }
            var resolved: [ShortcutItem] = []
            let sem = DispatchSemaphore(value: 0)
            DispatchQueue.main.async {
                resolved = self.shortcuts
                sem.signal()
            }
            if sem.wait(timeout: .now() + 5) == .timedOut {
                Logger.error("E-MAC-AUTO-6901", "자동화 카탈로그 조회 타임아웃 (메인 응답 없음)")
                return []
            }
            return resolved
        }
        // 트리거 카탈로그도 규칙 목록을 조회한다 — 같은 이유로 MainActor 상태를 오프메인에서 읽지 않는다.
        ExecutionEngine.shared.triggerRuleListProvider = { [weak self] in
            guard let self else { return [] }
            if Thread.isMainThread { return self.triggerRules }
            var resolved: [TriggerRule] = []
            let sem = DispatchSemaphore(value: 0)
            DispatchQueue.main.async {
                resolved = self.triggerRules
                sem.signal()
            }
            if sem.wait(timeout: .now() + 5) == .timedOut {
                Logger.error("E-MAC-AUTO-6902", "트리거 카탈로그 조회 타임아웃 (메인 응답 없음)")
                return []
            }
            return resolved
        }
        automationManager.unregisterAll()
        for rule in triggerRules where rule.isRunnable {
            guard let shortcutID = rule.targetShortcutID,
                  let shortcut = shortcuts.first(where: { $0.id == shortcutID }) else { continue }
            automationManager.register(rule: rule, shortcutName: shortcut.name)
        }
        Logger.info("ConfigStore", "트리거 규칙 등록: \(automationManager.registeredCount)개 / 전체 \(triggerRules.count)개")
    }

    /// 자동화 트리거로 단축어 실행
    ///
    /// E-MAC-ACT-3006: 실행은 백그라운드로, 통계 갱신은 메인으로.
    ///
    /// 컨텍스트 구성도 백그라운드 안에서 한다. `shortcut`는 값 타입이라 캡처 시점에
    /// 스냅샷이 결정되고, `shortcut.variables`는 그 값의 일부이므로 오프메인에서 읽어도
    /// MainActor 상태가 아니다. 메인에서 컨텍스트를 만들어 `&context`(var 캡처)를
    /// `@Sendable` 클로저로 넘기면 "concurrently-executing code에서 var 변형"이 되고
    /// Swift 6에서 오류가 된다 — 컴파일러가 증명할 수 없으므로 아예 그렇게 만들지 않는다.
    func runAutomation(shortcutID: UUID, trigger: AutomationTrigger, input: VariableValue) {
        guard let shortcut = shortcuts.first(where: { $0.id == shortcutID }) else {
            Logger.error("E-MAC-AUTO-8001", "자동화 대상 단축어 없음: \(shortcutID.uuidString.prefix(8))")
            return
        }
        Logger.info("ConfigStore", "개인 자동화 실행: \(shortcut.name) (트리거: \(trigger.displayName))")

        runOffMainThread(
            {
                var context = UseModelExecutor.ExecutionContext()
                context.shortcutInput = input
                // 트리거 입력을 단축어 입력 변수로 연결
                let inputID = UUID(uuidString: "00000000-0000-0000-0000-000000000000") ?? UUID()
                context.setOutput(input, for: inputID)
                context.variables[inputID] = input
                // 사용자 정의 변수 기본값 주입
                for variable in shortcut.variables where variable.type == .manual {
                    if let defaultValue = variable.defaultValue {
                        context.variables[variable.id] = defaultValue
                    }
                }
                return ExecutionEngine.shared.execute(shortcut, context: &context)
            },
            onFinish: { [weak self] result in
                guard let self else { return }
                if result.success, let idx = self.shortcuts.firstIndex(where: { $0.id == shortcutID }) {
                    self.shortcuts[idx].lastRunAt = Date()
                    self.shortcuts[idx].runCount += 1
                    self.syncShortcut(self.shortcuts[idx])
                    // Hub 최신행·repeat 대상 일치 (수동 실행과 동일 규칙)
                    self.lastExecutedBindingID = shortcutID
                }
                Logger.info("ConfigStore", "자동화 실행 결과: success=\(result.success)")
            }
        )
    }
}
