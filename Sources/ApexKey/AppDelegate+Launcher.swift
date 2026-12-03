//
//  AppDelegate+Launcher.swift
//  ApexKey
//
//  독립 런처 (⌥L) — 워크플로우 + 앱 그리드 오버레이
//

import AppKit
import SwiftUI

extension AppDelegate {
    /// 런처 크기 — 팔레트보다 넓게: 앱 타일 그리드 2~3열 + 워크플로우 목록 공존.
    private static let launcherSize = NSSize(width: 720, height: 520)

    // MARK: - 토글/표시/숨김

    /// key인 경우에만 닫고, 가려진 창이면 앞으로 가져온다 (팔레트와 동일 규칙).
    func toggleLauncher() {
        if Self.shouldCloseFrontWindow(launcherWindow) {
            hideLauncher()
            return
        }
        showLauncher()
    }

    func showLauncher() {
        if launcherWindow == nil {
            // KeyCapablePanel 필수: borderless NSPanel은 canBecomeKey=false라
            // 검색 필드에 포커스가 잡히지 않는다 (팔레트와 동일 패턴).
            let win = KeyCapablePanel(
                contentRect: NSRect(origin: .zero, size: Self.launcherSize),
                styleMask: [.borderless],
                backing: .buffered,
                defer: false
            )
            win.title = "Launcher"
            win.isFloatingPanel = true
            win.level = NSWindow.Level(rawValue: 25)
            win.isMovableByWindowBackground = false
            win.hidesOnDeactivate = false
            win.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
            win.hasShadow = true
            win.backgroundColor = .clear
            win.isOpaque = false

            guard let store else { return }
            let hosting = NSHostingController(
                rootView: ThemedRoot { LauncherView() }.environmentObject(store)
            )
            launcherHosting = hosting
            win.contentViewController = hosting
            win.setContentSize(Self.launcherSize)

            // 검색 필드가 포커스를 받고 있어도 창 레벨 Esc 후킹이 동작하도록.
            win.onEscape = { [weak self] in self?.hideLauncher() }

            win.delegate = self
            launcherWindow = win
        }
        guard let win = launcherWindow else { return }
        win.setContentSize(Self.launcherSize)
        centerLauncherWindow(win)
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        win.level = NSWindow.Level(rawValue: 25)
        // 매번 새로 연 것처럼: 검색어·범위·선택 초기화 + 검색 필드 포커스.
        NotificationCenter.default.post(name: .launcherDidShow, object: nil)
    }

    func hideLauncher() {
        launcherWindow?.orderOut(nil)
    }

    /// 런처 중앙 배치 — 열 때마다 화면 중앙 (visibleFrame 기준이라 메뉴바/Dock 회피).
    private func centerLauncherWindow(_ win: NSPanel) {
        let screen = win.screen ?? Self.screen(for: nil) ?? NSScreen.main
        guard let screen else { return }
        let r = screen.visibleFrame
        win.setFrameOrigin(NSPoint(
            x: r.origin.x + (r.width - win.frame.width) / 2,
            y: r.origin.y + (r.height - win.frame.height) / 2
        ))
    }
}
