import AppKit
import SwiftUI
import Combine

/// 메뉴바 상태 아이템 + 독립 플로팅 창 관리
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    /// 창이 놓일 화면 — NSScreen.main(key 기준)이 아니라 창 소속→마우스→main→첫 화면 순
    static func screen(for window: NSWindow?) -> NSScreen? {
        if let win = window, let s = win.screen { return s }
        let mouse = NSEvent.mouseLocation
        if let s = NSScreen.screens.first(where: { $0.frame.contains(mouse) }) { return s }
        return NSScreen.main ?? NSScreen.screens.first
    }

    var statusItem: NSStatusItem?
    var panel: NSPanel?
    var settingsWindow: NSWindow?
    var onboardingWindow: NSWindow?
    var onboardingHosting: NSViewController?
    var aboutWindow: NSWindow?
    var debugWindow: NSWindow?
    var paletteWindow: NSPanel?
    var conflictWindow: NSPanel?
    var menuHUDWindow: NSPanel?
    var menuHUDOverlayWindow: NSPanel?
    var menuBarIconsWindow: NSPanel?
    var launcherWindow: KeyCapablePanel?
    var editorWindow: NSWindow?
    var stepSettingsWindow: NSWindow?
    var stepTestResultWindow: NSWindow?
    var updateWindow: NSWindow?
    var hubPopover: NSPopover?
    var hubHosting: NSViewController?
    /// 메뉴바 아이콘 그리드 비동기 열거 세대 — 닫힘/재토글 시 낡은 결과 무시용
    var menuBarIconsGeneration = 0
    // NSWindow.contentViewController는 strong(직접 참조 유지)이지만, NSHostingController가
    // 창 dealloc보다 먼저 해제되는 것을 막기 위해 슈퍼타입으로 안전하게 보관해 둔다.
    var panelHosting: NSViewController?
    var settingsHosting: NSViewController?
    var aboutHosting: NSViewController?
    var debugHosting: NSViewController?
    var paletteHosting: NSViewController?
    var conflictHosting: NSViewController?
    var menuHUDHosting: NSViewController?
    var menuHUDOverlayHosting: NSViewController?
    var menuBarIconsHosting: NSViewController?
    var launcherHosting: NSViewController?
    var editorHosting: NSViewController?
    var stepSettingsHosting: NSViewController?
    var stepTestResultHosting: NSViewController?
    var updateHosting: NSViewController?
    var toastHosting: NSViewController?
    var toastWindow: NSPanel?
    var toastTimer: Timer?
    var store: ConfigStore?
    var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        Logger.info("AppDelegate", "[APP] ApexKey 시작 (macOS \(ProcessInfo.processInfo.operatingSystemVersionString))")
        // 설정 창은 AppKit showSettingsPanel(⌘,)가 전담한다. SwiftUI scene 없이
        // AppKit @main으로 기동하므로 시작 시 빈 창이 생성되지 않는다.
        let store = ConfigStore()
        self.store = store

        applyActivationPolicy(store)
        setupSystemMenu()
        if store.showInMenuBar {
            setupStatusItem()
        }
        setupPanel(with: store)
        observe(store)

        // 첫 실행 가이드 — 미완료 설치에서만 1회 (M-06)
        if !OnboardingState.isCompleted() {
            showOnboardingGuide()
        } else {
            // 아이콘을 모두 끈 사용자가 .app을 직접 열면 설정 창으로 복구한다.
            showSettingsOnLaunchIfNeeded()
        }

        // 메뉴바 아이콘 캐시 예열 — 첫 ⌥]가 즉시 뜨게 (M-03). 실패해도 조용.
        MenuBarIconEnumerator.shared.prewarm()
        // 앱 실행/종료 시 아이콘 캐시 무효화 — 다음 열기에 새로고침 (조회는 그때)
        let center = NSWorkspace.shared.notificationCenter
        center.addObserver(forName: NSWorkspace.didLaunchApplicationNotification, object: nil, queue: .main) { _ in
            MenuBarIconEnumerator.shared.invalidateCache()
        }
        center.addObserver(forName: NSWorkspace.didTerminateApplicationNotification, object: nil, queue: .main) { _ in
            MenuBarIconEnumerator.shared.invalidateCache()
        }

        // 툴바 설정 버튼 → 설정 창 (Combine으로 MainActor 격리 보장)
        NotificationCenter.default.publisher(for: .openSettings)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.showSettingsPanel(nil)
            }
            .store(in: &cancellables)

        // ⌥A → 메인 패널, ⌥'/⌥; → 팔레트, ⌥S → 메뉴 단축키표, ⌥] → 아이콘 토글
        onToggle(.togglePanel) { $0.togglePanel() }
        onToggle(.togglePalette) { $0.togglePalette() }
        onToggle(.toggleMenuHUD) { $0.toggleMenuHUD() }
        onToggle(.toggleMenuBarIcons) { $0.toggleMenuBarIcons() }
        onToggle(.toggleLauncher) { $0.toggleLauncher() }

        // 런처 앱 타일 ⓘ → 메인 패널 열기 (앱 선택은 MainWindowView가 담당)
        NotificationCenter.default.publisher(for: .openAppInMainPanel)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.openPanelOnly()
            }
            .store(in: &cancellables)

        // 업데이트 안내 창 요청 (정보 창·메뉴바에서 발신, AppDelegate가 창 소유)
        NotificationCenter.default.publisher(for: .showUpdateSheet)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.showUpdateWindow()
            }
            .store(in: &cancellables)

        // 앱 실행 시 자동 확인 (주기 due일 때만 조용히 조회, 자동 팝업 없음)
        Task {
            await store.maybeAutoCheckForUpdate()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        Logger.info("AppDelegate", "[APP] ApexKey 종료")
        // 커서 고정·스크롤 억제는 어떤 경우에도 되돌린다 (P5 — 실패해도 원상복구)
        TrackpadEngine.shared.forceCleanup()
        // debounce로 예약된 저장을 먼저 실제 기록한다 (E-MAC-STORE-5011).
        // 이게 빠지면 창을 닫은 직후(0.4초 이내)에 편집한 내용이 유실된다.
        store?.flushPendingSaves()
        // FSEventStream·타이머를 명시적으로 정리한다 (E-MAC-AUTO-8004).
        // 이전에는 로그 한 줄뿐이라 FSEventStream이 종료까지 유지되었고,
        // `AutomationManager.stopAll()`이 어디서도 호출되지 않는 문제로 이어졌다
        // (이제 unregisterAll이 정리 경로로 배선되었으므로 stopAll 별칭은 제거).
        AutomationManager.shared.unregisterAll()
        HotKeyService.shared.unregisterAll()
        toastTimer?.invalidate()
        toastTimer = nil
    }

    // Dock/파인더 등에서 재실행(open) 시의 창 라우팅은 `AppDelegate+Reopen.swift`가 담당한다.

    // MARK: - 상태 관찰 (alwaysOnTop / menuBar / dock)

    /// 토글 알림 → 액션 배선 (Combine으로 MainActor 격리 보장)
    private func onToggle(_ name: Notification.Name, _ action: @escaping (AppDelegate) -> Void) {
        NotificationCenter.default.publisher(for: name)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                guard let self else { return }
                action(self)
            }
            .store(in: &cancellables)
    }

    private func observe(_ store: ConfigStore) {
        store.$alwaysOnTop
            .sink { [weak self] alwaysOnTop in
                guard let panel = self?.panel else { return }
                panel.level = alwaysOnTop ? .floating : .normal
            }
            .store(in: &cancellables)

        store.$showInMenuBar
            .sink { [weak self] showInMenuBar in
                guard let self else { return }
                if showInMenuBar {
                    if self.statusItem == nil { self.setupStatusItem() }
                } else {
                    self.removeStatusItem()
                }
            }
            .store(in: &cancellables)

        store.$showInDock
            .dropFirst()
            .sink { [weak self] _ in
                guard let self, let store = self.store else { return }
                self.applyActivationPolicy(store)
            }
            .store(in: &cancellables)

        store.$showPalette
            .sink { [weak self] show in
                guard let self else { return }
                if show {
                    self.showPalettePanel()
                } else {
                    self.hidePalettePanel()
                }
            }
            .store(in: &cancellables)

        // 트랙패드 (v0.33) — 기본 꺼짐. 켜져 있을 때만 엔진을 올린다.
        store.$trackpadEnabled
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] enabled in
                guard let store = self?.store else { return }
                TrackpadEngine.shared.apply(enabled: enabled, store: store)
            }
            .store(in: &cancellables)
        store.$trackpadSliders
            .dropFirst()
            .receive(on: RunLoop.main)
            .sink { _ in
                TrackpadEngine.shared.refreshRules()
            }
            .store(in: &cancellables)
        // 시작 시점 상태 반영 (위 sink는 이후 변경만 받는다)
        TrackpadEngine.shared.apply(enabled: store.trackpadEnabled, store: store)
    }

    // MARK: - 실행 취소/다시 실행 (Edit 메뉴 — 텍스트 필드 미처리 시 위임)

    @objc func undo(_ sender: Any?) {
        if let mgr = NSApp.keyWindow?.undoManager, mgr.canUndo {
            mgr.undo()
            return
        }
        Logger.info("AppDelegate", "[UNDO] 실행 취소 가능한 컨텍스트 없음")
    }

    @objc func redo(_ sender: Any?) {
        if let mgr = NSApp.keyWindow?.undoManager, mgr.canRedo {
            mgr.redo()
            return
        }
        Logger.info("AppDelegate", "[REDO] 다시 실행 가능한 컨텍스트 없음")
    }
}

extension AppDelegate: NSWindowDelegate {
    func windowWillClose(_ notification: Notification) {
        // 설정/정보 창은 닫혀도 참조를 유지(숨김) → 다음 열람 시 재사용(makeKeyAndOrderFront).
        // 이렇게 하면 창 dealloc이 발생하지 않아 닫기 애니메이션(_NSWindowTransformAnimation) 크래시와 dangling 참조를 모두 방지.
        // 온보딩도 동일: 빨간 X로 닫아도 완료만 기록하고 참조는 유지한다 (M-06 수정 — nil 해제가 좀비 크래시를 냈다).
        if let win = notification.object as? NSWindow, win === onboardingWindow {
            OnboardingState.markCompleted()
        }
    }
}
