import Foundation
import SwiftData
import AppKit
import Combine

/// 명령 팔레트 표시 모드.
enum PaletteMode {
    case normal
    case clipboard
    case send
}

/// ConfigStore 영역 분할 (R-10) — 동일 클래스 extension, public API 동결.
extension ConfigStore {
    static let defaultToggleHotkey = HotKeyCombo(
        keyCode: 0, // A
        modifiers: KeyboardUtil.optionMask,
        displayString: "⌥A"
    )

    static let defaultRepeatHotkey = HotKeyCombo(
        keyCode: 36, // Return
        modifiers: KeyboardUtil.cmdMask | KeyboardUtil.shiftMask,
        displayString: "⌘⇧↩"
    )

    /// 명령 팔레트 기본값 — ⌥' (전역 등록이므로 타 앱의 동일 조합을 가로챔. 설정에서 변경 가능).
    static let defaultPaletteHotkey = HotKeyCombo(
        keyCode: 39, // '
        modifiers: KeyboardUtil.optionMask,
        displayString: "⌥'"
    )

    static let defaultMenuHUDHotkey = HotKeyCombo(
        keyCode: 1, // S
        modifiers: KeyboardUtil.optionMask,
        displayString: "⌥S"
    )

    /// 클립보드 팔레트 기본값 — ⌥;.
    static let defaultClipboardHotkey = HotKeyCombo(
        keyCode: 41, // ;
        modifiers: KeyboardUtil.optionMask,
        displayString: "⌥;"
    )

    /// Instant Send 기본값 — ⌃⌥D (선택을 워크플로우 입력으로 전달).
    static let defaultSendHotkey = HotKeyCombo(
        keyCode: 2, // D
        modifiers: KeyboardUtil.controlMask | KeyboardUtil.optionMask,
        displayString: "⌃⌥D"
    )

    /// 메뉴바 아이콘 그리드 기본값 — ⌥] (MenuDart와 같은 손 위치)
    static let defaultMenuBarIconsHotkey = HotKeyCombo(
        keyCode: 30, // ]
        modifiers: KeyboardUtil.optionMask,
        displayString: "⌥]"
    )

    /// 독립 런처 기본값 — ⌥L (Launcher). 기존 예약 조합과 겹치지 않는 손 위치.
    static let defaultLauncherHotkey = HotKeyCombo(
        keyCode: 37, // L
        modifiers: KeyboardUtil.optionMask,
        displayString: "⌥L"
    )
}
