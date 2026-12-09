import Foundation
import SwiftData
import AppKit
import Combine

/// ConfigStore 영역 분할 (R-10) — 동일 클래스 extension, public API 동결.
extension ConfigStore {
    /// Menu HUD 표시 방식
    enum MenuHUDStyle: String, CaseIterable, Identifiable {
        case floatingWindow = "floatingWindow"
        case fullscreen = "fullscreen"
        var id: String { rawValue }
        var displayName: String {
            switch self {
            case .floatingWindow: return "settings.menu_hud.style.floating".localized
            case .fullscreen: return "settings.menu_hud.style.fullscreen".localized
            }
        }
    }

    enum PrefKeys {
        static let alwaysOnTop = "pref.alwaysOnTop"
        // ThemeManager 등 기존 하드코드 키 rawValue 유지 (E-MAC-UX-9009)
        static let fontScale = "ApexKeyFontScale"
        static let activeThemeId = "ApexKeyActiveThemeId"
        static let appearanceMode = "ApexKeyAppearanceMode"
        static let showInMenuBar = "pref.showInMenuBar"
        static let showInDock = "pref.showInDock"
        static let menuHUDStyle = "pref.menuHUDStyle"
        static let keycapStyle = "pref.keycapStyle"
        static let showNoShortcutItems = "pref.showNoShortcutItems"
        static let showSystemApps = "pref.showSystemApps"
        /// 숨김 앱 표시 (E-MAC-STORE-5008 — 이전엔 didSet/PrefKeys/복원이 모두 없어 리셋됨)
        static let showHiddenApps = "pref.showHiddenApps"
        static let appLanguage = "pref.appLanguage"
        static let showSuccessToast = "pref.showSuccessToast"
        static let didSeedSamples = "pref.didSeedSamples"
        static let didCleanupLegacyAndroid = "pref.didCleanupLegacyAndroid"
        static let panelToggleHotkey = "pref.panelToggleHotkey"
        static let paletteHotkey = "pref.paletteHotkey"
        static let menuHUDHotkey = "pref.menuHUDHotkey"
        static let clipboardHotkey = "pref.clipboardHotkey"
        static let sendHotkey = "pref.sendHotkey"
        static let menuBarIconsHotkey = "pref.menuBarIconsHotkey"
        static let launcherHotkey = "pref.launcherHotkey"
        static let menuBarIconsPerRow = "pref.menuBarIconsPerRow"
        static let menuBarIconsSwapClicks = "pref.menuBarIconsSwapClicks"
        static let showSystemMenuBarIcons = "pref.showSystemMenuBarIcons"
        static let updateFrequency = "pref.updateFrequency"
        static let updateLastChecked = "pref.updateLastChecked"
        static let didMigrateLegacyStore = "pref.didMigrateLegacyStore"
        /// 워크플로우 목록 순서 (UUID 문자열 배열, T-192)
        static let shortcutOrder = "pref.shortcutOrder"
        // 트랙패드 (v0.33) — SwiftData 스키마를 건드리지 않도록 UserDefaults JSON으로 격리
        static let trackpadEnabled = "pref.trackpad.enabled"
        static let trackpadSliders = "pref.trackpad.sliders"
        static let trackpadGestures = "pref.trackpad.gestures"
        static let trackpadDidSeed = "pref.trackpad.didSeed"
        /// 기본값 보정 버전 — 실기 피드백으로 권장값이 바뀔 때 한 번만 적용한다.
        static let trackpadTuningVersion = "pref.trackpad.tuningVersion"
        /// 최상위 트리거 규칙 (UserDefaults JSON, v1) — 기존 워크플로우 내장 트리거와 분리
        static let triggerRules = "pref.trigger.rules.v1"
    }

    /// HotKeyCombo UserDefaults 영속화 ("keyCode:modifiers:displayString")
    ///
    /// **저장 키가 없을 때만** fallback(공장 기본값)을 쓴다. 저장된 조합이 비어 있으면
    /// (`0:0`) 사용자가 **명시적으로 해제한 것**이므로 fallback으로 되살리지 않는다.
    /// 이 구분이 없으면 "단축키 해제"가 재시작마다 기본값으로 부활한다.
    /// - Parameter defaults: 테스트에서 전용 suite를 주입한다 (E-MAC-STORE-5009)
    static func loadHotkey(forKey key: String, fallback: HotKeyCombo, defaults: UserDefaults) -> HotKeyCombo {
        guard let raw = defaults.string(forKey: key) else { return fallback }
        let parts = raw.components(separatedBy: ":")
        guard parts.count >= 2, let kc = UInt32(parts[0]), let mod = UInt32(parts[1]) else { return fallback }
        let display = parts.count >= 3 ? parts[2...].joined(separator: ":") : ""
        return HotKeyCombo(keyCode: kc, modifiers: mod, displayString: display)
    }

    static func saveHotkey(_ combo: HotKeyCombo, forKey key: String, defaults: UserDefaults) {
        defaults.set("\(combo.keyCode):\(combo.modifiers):\(combo.displayString)", forKey: key)
    }

    /// Menu HUD 표시 방식 전환
    func setMenuHUDStyle(_ style: MenuHUDStyle) {
        menuHUDStyle = style
        Logger.info("ConfigStore", "[HUD] 표시 방식 변경: \(style.rawValue)")
    }

    /// 키캡 표시 방법 전환 (E-MAC-UX keycap)
    func setKeycapStyle(_ style: KeycapStyle) {
        keycapStyle = style
        Logger.info("ConfigStore", "[KEYCAP] 표시 방법 변경: \(style.rawValue)")
    }

    /// 메뉴바 표시를 전환. 둘 다 꺼도 `.app` 재실행으로 설정 창에 도달할 수 있다
    /// (`AppDelegate+Reopen.swift` — 무아이콘 모드).
    func setMenuBarVisible(_ visible: Bool) {
        showInMenuBar = visible
    }

    /// Dock 표시 전환. 메뉴바와 독립적으로 끌 수 있다 (무아이콘 모드 허용).
    func setDockVisible(_ visible: Bool) {
        showInDock = visible
    }
}
