# ApexKey — TODO

> `T-번호` 기반 작업 추적. 완료 시 [x] 체크.
> 작성일: 2026-09-01 · 마지막 갱신: 2026-11-19

## 이 문서 읽는 법

- **[x] 는 여기서 끝난 기록**이다. 읽지 말고 넘어가도 된다
- **[ ] 가 실제로 남은 일**이다. 현재 **7건** — 목록은 아래
- **[~] 는 무효화**다. 실행할 작업이 아니라 **폐기된 요구사항**이다. 구현하지 않는 것이
  의도이며, 누군가 "왜 안 하지?" 하고 되살리면 안 된다
- **에이전트가 대신할 수 없는 것**(사용자 실동작 146건·PR·서명)은
  [`OPEN_ITEMS.md`](OPEN_ITEMS.md)에 있다. 이 문서(TODO)에는 없다
- 진행 현황 전체는 [`STATUS.md`](STATUS.md), 문서 색인은 [`README.md`](README.md)

## 현재 미해결 7건 (2026-10-17)

| # | 분류 | 항목 | 상태 |
|:-:|---|---|:-:|
| 1 | **배포** | T-166 후속 — Developer ID 서명 + notarization | 🔴 **Program 가입이 선행.** 코드만으로 불가 |
| 2 | **저장** | `saveContext` → `Bool` 반환 | 🟡 **검증 수단 없음** (`PLAN_v0.24`에 근거) |
| 3 | **기능** | T-036 — 동작의 메뉴 명령 단계 실행 불가 + 앱/메뉴 선택 UI | 🟡 규모 큼 → **T-187로 실구현 착수 (`PLAN_v0.31`)** |
| 3-1 | **기능** | T-187 — 메뉴 명령 단계 피커 (T-036 실구현) | ✅ 완료 (`PLAN_v0.31`) |
| 3-2 | **기능** | T-188 — 특정 앱으로 파일 열기 (`FileOpenConfig`) | ✅ 완료 (`PLAN_v0.31`) |
| 3-3 | **기능** | T-189 — 전면 창 최소화 (`SystemActionType.minimizeFrontWindow`) | ✅ 완료 (`PLAN_v0.31`) |
| 3-4 | **버그** | T-190 — 단계 드래그 순서 변경 + 아래 화살표 무효 수정 | ✅ 완료 (2026-10-15) |
| 3-5 | **UI** | T-191 — 새 워크플로우 버튼 헤더 우측으로 이동 | ✅ 완료 (2026-10-15) |
| 3-6 | **UI** | T-192 — 워크플로우 목록 드래그 순서 변경 (순서 영속) | ✅ 완료 (2026-10-15) |
| 3-7 | **UI** | T-193 — 새 자동화 버튼 헤더 우측으로 이동 (빈 상태 버튼 유지) | ✅ 완료 (2026-10-15) |
| 3-8 | **기능** | T-194 — 윈도우 타일링 프리셋 6종 (좌/우 40·50·60) | ✅ 완료 (2026-10-15) |
| 3-9 | **기능** | T-195 — 터미널에서 열기 (iTerm2/터미널, 선택→현재 폴더) | ✅ 완료 (2026-10-17) |
| 3-10 | **UI** | T-226 — 무아이콘 모드 (메뉴바·Dock 없이 실행, 재실행→설정) | ✅ 완료 (2026-11-19, 실동작 확인·PR #25) |
| 3-11 | **기능** | T-227 — 자동화 표기 정정 + 세션 트리거 3종 (화면 잠금/잠자기/로그인, 동결 예외) | ✅ 완료 (2026-12-09, unit 926·PR #36) |
| 4 | **기능** | 단축키 프로필 / 빠른 전환 | 🟢 착수 가능 |
| 5 | **기능** | Choose from Menu 단계 설정값 UI 다듬기 (Use Model 제외 — AI 미연동 확정) | 🟢 착수 가능 |
| 6 | **검증** | macOS 14 런타임 실기 검증 (macOS 26에서만 확인됨) | 🟡 환경 부족 |

| 9 | **조사** | `StoreBlobRecoveryTests` 격리 기전 특정 | 🟢 픽스처 격리로 우회함 — 원인은 미특정 |

> 2026-11-19 변경: **트랙패드 v2 + 밝기 완료(v1.9.0, PR #26)** — §8-14(v0.33)를 §8-21(v2)로 대체해 사용자 실동작 집계가 **165건(확인 19 / 미확인 146)**이 됐다. 미해결 7건 집계는 그대로다.
>
> 2026-11-09 문서 수치 정합: **§8 사용자 실동작 96건(전체 99·확인 3)**, OPEN_ITEMS 표(8-13·8-14 포함), STATUS 미배포 배치(T-187~T-209)·브랜치 표기 갱신. 코드 변경 없음.
>
> 2026-11-08 변경: **v0.33 트랙패드 제스처 완료(T-196~T-208) + 실기 피드백 반영(T-209)** — 미해결 집계(7건)에는 포함하지 않는다.
> 실기 감도 확인 11항목이 `FUNCTIONAL_CHECKLIST.md` §8-14에 추가됐다(현재 사용자 실동작 154건).
>
> 2026-10-17 변경: **T-195 완료(3-9)** — 미해결 10→7건. §8-13 신설로 사용자 실동작 항목이 **88건**이 됐고,
> 그중 3항목(자동화 승인·선택 폴더·현재 창)은 사용자 확인을 받아 `[x] ✅`로 표시했다.
>
> 2026-10-06 변경: 기존 6번(AI 3종 FoundationModels 연동)은 미해결이 아니라
> **[~] 무효화**로 이관 (아래 무효화 목록 참조). 당시 "사용자 실동작 52건" 표기는 72건이 맞았다(§8-9·8-10·8-11·8-12 누락).

**에이전트가 대신할 수 없는 것**(사용자 실동작 146건·PR·macOS 14 실기)은
[`OPEN_ITEMS.md`](OPEN_ITEMS.md)에 있다. 이 문서에는 없다 — 두 목록의 경계를
섞지 않는 것이 이 구조의 목적이다.

### 미착수(2026-10-02 확인, 회귀 위험으로 보류)

`ActionExecutor`/`ExecutionEngine` 분기 완전 통합(`StepRunner`), 거대 파일 분리
(`ExecutionEngine`/`Shortcut`/`ShortcutEditorView`), `ActionDetailView` 통합,
`planned 90종` 정리. 상세는 `docs/CHANGELOG.md` 2026-10-02 항목.

### 무효화된 항목 `[~]` 6건 (2026-09-29 정리 + 2026-10-06 AI 추가)

`[x]`도 `[ ]`도 아니다. **구현하지 않는 게 의도**이며 되살리면 안 된다.
- **T-132** `ADB Wi-Fi` 샘플 동작 자동 생성 → Android 미러가 `SystemActionType`으로
  이관돼 `ensureADBWifiSample()`는 삭제만 한다 (`ConfigStore.swift:384-385`)
- **T-135** 동작 고정 프리셋 → `BuiltInShortcutPresets.all = []`이 "호환용 스텁"으로
  남아 있다 (`ConfigStore.swift:509-511`)
- **L-09** "키 N 전수 존재" 주장 → **`check-localizable.py`에 키 존재 검사 로직이 없다.**
  2026-09-29에 재확인했다. 누락 키는 게이트를 통과하고 UI에 원문 키로 노출된다.
  키 수는 계속 늘므로 문서에 고정하지 않고 결함으로만 기록한다
- **AI-3종 FoundationModels 연동** (2026-10-06 무효화 — 기존 6번 미해결 항목 폐기).
  `useModel`/`writingTool`/`imagePlayground`는 정직한 실패 스텁으로 유지하고 연동하지 않는다.
  이유: Apple Intelligence 가용성·리서치 부담이 제품 방향("신규 기능 동결") 밖이다.
  스텁 거짓 성공 금지는 `AIStubHonestyTests`로 고정돼 있으므로 회귀 걱정 없이 방치한다

### 미구현 액션 100종의 성격

Apple 앱 연동이 대부분이라 순수 로직으로 처리할 수 없다.
`Photos`·`Music`·`Mail`·`Calendar`·`Reminders`·`Podcasts`는 ScriptingBridge 또는
앱별 URL scheme이 필요하다 — **각 앱의 API를 먼저 조사해야** 착수 가능하다.

남은 것 중 그래도 순수 로직으로 가능한 후보:
`detectLanguage`(휴리스틱) · `recognizeText`(Vision — 프레임워크 내장이라 조사 부담 낮음) ·
`measurement`/`listActions`/`getDictionary`(Apple framework API)

---

## v0.1 — 초기 개발

- [x] T-001: 프로젝트 구조 생성 (project.yml + xcodegen + build_and_run.sh + .gitignore + AGENTS.local.md)
- [x] T-002: HotKeyService 구현 (Carbon RegisterEventHotKey) — **버그 수정: signature 저장/조회 키 불일치**
- [x] T-003: AppSwitcher 구현 (실행/포커스/토글)
- [x] T-004: MenuEnumerator 구현 (AXUIElement 메뉴 열거)
- [x] T-005: ActionExecutor 구현 (메뉴 실행/앱 실행) + 시스템 액션 실행 추가
- [x] T-006: ConfigStore 구현 (SwiftData) + scripts 영속
- [x] T-007: Models 정의 (AppItem/HotKeyBinding/MenuItem/ActionType) + ScriptItem/PersistedScript
- [x] T-008: MainPanel + Sidebar + AppList UI → MainWindowView + Sidebar + AppsContent 리디자인
- [x] T-009: AppDetail + MenuCommandList UI → AppDetailView + **메뉴 명령 검색**
- [x] T-010: HotKeyRecorder UI → 제네릭 리팩터(앱메뉴/시스템/스크립트 공용)
- [x] T-011: SettingsView (로그인 시 시작 포함)
- [x] T-012: 아이콘 자산 + 한글/영문 현지화
- [x] T-013: 빌드 검증 + unit 테스트

## v0.2 — 백로그 (2026-09-01 완료분)

- [x] 시스템 액션 (잠금/음소거/다크모드) — SystemActionExecutor + 시스템 탭 UI
- [x] 스크립트 실행 탭 — ScriptsStationView (추가/목록/삭제/단축키 할당)
- [x] 로그인 시 시작 — SettingsView (SMAppService)
- [x] 메뉴 명령 검색 — AppDetailView 검색 필터

## v0.2.1 — 사용자 불만 수리 (2026-09-01)

- [x] T-014: Cmd+, 빈 설정 창 — `Settings { EmptyView() }` scene 제거(근본 원인), AppKit 메뉴(⌘,)가 처리
- [x] T-015: 우클릭 메뉴 위치 — 버튼 로컬 좌표 → 화면 좌표 변환 `popUp`
- [x] T-016: 패널 토글 핫키 미등록 — `panelToggleID` 등록 + `.togglePanel` 알림
- [x] T-017: 글로벌 단축키 설정 UI — AppDetailView '앱 실행/토글' 섹션 + 설정 창 패널 단축키 변경/복원
- [x] T-018: 메뉴 단축키 미획득 — NSNumber 캐스팅 + Carbon flags 일치 + title fallback 파싱
- [x] T-019: 디버그 패널 — Logger 링버퍼 + DebugLogView + 우클릭 '디버그 로그' 항목
- [x] T-020: 진입점 로그 대대적 추가 (핫키/패널/실행/열거/스위처/시스템/스크립트)
- [x] T-021: 빌드/테스트/재설치 + `docs/FUNCTIONAL_CHECKLIST.md` (PLAN 목표 11개 대조)

## v0.2.2 — 단축키 저장 검증 (2026-09-02)

- [x] T-022: HotKeyRecorderView 저장 플로 — 중복/사용불가 검사 + 적용 메시지(3초 후 자동 닫힘) + 테스트 버튼
- [x] T-023: HotKeyService — `isComboAvailable`(OS 임시 등록 probe) + `beginTest`/`endTest`(테스트 등록)

## v0.2.3 — "단축키가 안 먹는" 근본 원인 + 테스트 실동작 (2026-09-02)

- [x] T-024: SwiftData **전용 저장소 경로** — 기본 `~/Library/Application Support/default.store`가 다른 SwiftData 앱(채팅 앱)과 공유되어 컨테이너 생성 실패 → 단축키 저장·등록 자체가 안 됐던 근본 원인 수정 (`com.borasarang.ApexKey/default.store`) + 저장소 회귀 테스트 2건
- [x] T-025: 테스트 버튼 실제 액션 실행 — `onTest` 프리뷰로 키 감지 시 `ActionExecutor`/앱·시스템·스크립트 액션 실제 수행, 실패 시 안내 (호출부 5곳: 앱메뉴/실행·토글/시스템/스크립트/새액션/패널토글)
- [x] T-026: 메뉴 명령이 전면 여부와 무관하게 동작 — `onlyWhenAppActive=false` + 실행 전 대상 앱 활성화 + AX leaf(최하위 `AXMenuItemRole`) 우선 매칭 (상단 메뉴 이름 충돌 방지)
- [x] T-027: 실행/토글 단축키가 미실행 앱도 실행 — `AppSwitcher.activate`가 경로 없으면 `urlForApplication(withBundleIdentifier:)`로 LaunchServices에서 앱 URL 해석 (기존: 미실행 앱은 경로가 없어 실행 불가 → 테스트·단축키 모두 실패)
- [x] T-028: 메뉴 명령 실행 경로화 — 열지 않은 채 하위 항목을 직접 press하면 실패하는 문제 해결. 메뉴 경로(`menuPath`)를 저장·영속하고, 실행 시 최상위 메뉴를 `kAXShowMenuAction`으로 순차 펼친 뒤 최종 항목 `kAXPressAction`. 실행 결과를 `MenuActionResult` enum으로 분리해 실패 원인(앱 없음/권한/미발견/press 실패) 식별. (`MenuItem.menuPath`, `HotKeyBinding.menuPath`, `PersistedBinding.menuPathRaw` 스키마 추가 — 자동 마이그레이션)
- [x] T-029: 접근성 권한이 리빌드마다 초기화되던 문제 — ad-hoc 서명(`CODE_SIGN_IDENTITY=-`)이 리빌드마다 다른 코드 identity를 만들어 TCC 권한이 유지 안 됨. 무료 Apple 개발자 인증서의 `DEVELOPMENT_TEAM`(6GPJQ7BQC9) 고정 자동 서명으로 전환 → 리빌드 후에도 동일 CDHash 유지 → 접근성 권한 1회 허용 후 유지. (`project.yml` 앱+테스트 타깃, `build_and_run.sh` ad-hoc 제거)
- [x] T-031: 앱 상세 "메뉴 단축키" 목록을 전체 메뉴 트리(펼침/접기)로 표시 — 검색어 없으면 `MenuTreeView`가 최상위 메뉴바 그룹을 기본 펼침으로 계층 표시, 하위 서브메뉴는 개별 DisclosureGroup. 검색어 입력 시 단축키 항목 평면 검색 결과로 전환. (AppDetailView + 재귀 MenuTreeNode 뷰) — 수식: 그룹 label 전체를 Button으로 감싸 **이름이 있는 열(레이블) 클릭 시 토글**되도록 개선, 우측 펼침/접힘 화살표(chevron.up/down) 표시
- [x] T-030: "메뉴 단축키를 찾을 수 없습니다" — 메뉴 구조가 `MenuBarBarItem > AXMenu(제목없음) > 메뉴항목` 3단계인 앱(AIModelTalk, IINA 등)에서 `AXMenu` 컨테이너(title="")가 `makeMenuItem`에서 separator로 오인되어 **자식 전체(단축키 항목)가 유실**. separator 판정에 `children.isEmpty` 조건 추가 → 제목 없어도 자식 있는 요소는 submenu로 유지. AIModelTalk 30개/IINA 81개 단축키 항목 추출 검증 (임시 AX 재현 스크립트)
- [x] T-032: 메뉴 단축키 **테스트(및 실행)가 항상 실패** — `MenuEnumerator.performAction`이 `menuPath.filter { !$0.isEmpty }`로 **빈 문자열(AXMenu 컨테이너, title="") 단계를 제거**해 실제 AX 계층(메뉴바 > 파일 > AXMenu("") > 항목)과 경로 레벨이 어긋나 `.menuNotFound` 실패. 실제 menuPath는 `["파일", "", "새 대화"]`로 확인 — filter 제거로 빈 컨테이너 단계 보존 → 정상 탐색. (MenuEnumerator.swift)
- [x] T-033: **앱 간 빈 AXMenu 구조 차이로 인한 메뉴 실행 실패** — T-032의 "빈 단계 무조건 보존"이 빈 AXMenu 레벨이 **없는** 앱(MovistPro 등)에서는 경로의 `""` 단계를 못 찾아 실패 (`메뉴 실행 경로: 파일 >  > 파일 열기…` → `E-MAC-MENU-3002`). 수정: ① `makeMenuItem`이 빈 title 컨테이너를 menuPath에서 제거(자식 경로로 흡수)해 menuPath를 앱 무관하게 `["파일", "항목"]`로 정규화 ② `child(named:of:)`가 빈 title+submenu AXMenu를 재귀로 파고들어 찾도록 개선 → 빈 레벨 유/무 어느 구조에서도 동일 경로로 동작. 메모리 트리 시뮬레이션 검증 (MenuEnumerator.swift)
- [x] T-033-2: **IINA 등 메뉴 트리에 "(하위 메뉴)" 노드로 항목이 숨던 문제** — 열거 시 빈 title인 `AXMenu("")` 컨테이너가 MenuItem 노드로 만들어져 실질 항목들을 한 단계 더 감쌌다. `menuItems(from:parentPath:)` 리팩터로 빈 title 서브메뉴 컨테이너는 **노드 없이 자식만 상위로 평탄화(flatten)** → 각 최상위 메뉴에 실질 항목이 직접 표시. menuPath는 `["파일","열기…"]` 유지, 실행 `child(named:)` 우회와 호환. 라이브 IINA 확인(파일 14개 등) (MenuEnumerator.swift)

## v0.2.6 — 동작 메뉴 명령 단계 (2026-09-03)

> ⚠️ **2026-09-27 감사에서 [x] → [ ] 정정.** 아래 T-036은 **미구현**이다.
> 근거: `menuCommandPicker` 소스 0건 · `MenuChoiceNode`(`ShortcutStationView.swift:377`)는 자기 자신 재귀만 참조하는 dead code · `ShortcutEditorView.swift:357`은 여전히 `target: ""`로 생성 → `performAction(in: "")` 구조적 실패.
> 상세: `docs/plans/ACTION_AUDIT_v3_macos.md` §5 / 착수 계획: PLAN_v0.21 D-05

- [ ] T-036: **동작(단축어)의 메뉴 명령 단계 실행 불가 해결 + 앱/메뉴 선택 UI** — 기존 `buildStep`의 `.menuCommand`가 `target=""`·`menuPath=[]`로 만들어 실행(`performAction(in: "")`)이 구조적으로 실패. 단계 편집에서 메뉴 명령 선택 시 ① 앱 피커 → ② 선택 앱의 메뉴 트리에서 실행 항목 선택하도록 개선. `ShortcutStep.target=앱번들ID`, `menuPath=항목경로` 저장 → `execute`의 `.menuCommand`가 정상 호출. (`ShortcutStationView.swift` `menuCommandPicker`/`MenuChoiceNode` 재귀 선택 트리) — **[ ] 미구현](plans/PLAN_v0.21_audit-fix_macos.md) (2026-09-27 감사에서 [x]→[ ] 정정, 코드 부재 확인)**

## 다음 백로그


## v0.2.4 — 메뉴 실행 AppleScript 전환 (2026-09-03)

- [x] T-034: **IINA 등 메뉴 단축키 실행이 프로세스 내에서만 실패** — 독립 스크립트(메인/백그라운드 스레드, activation 포함)로 정확히 재현됐지만 앱 프로세스에서만 `경로 단계 미발견: URL 열기… (단계 2/2)` (E-MAC-MENU-3002). 앱 활성화 직후 닫힌 트리에서 AX `child(named:)` 쿼리가 일시적으로 nil 반환하는 transient 실패로 판정. 접근 로직·스레드·권한·샌드박스는 이상 없음. **해결: `performAction`의 AX 직접 press를 AppleScript(`System Events` 메뉴 클릭) 기반으로 교체** — AppleScript 계층(`menu item of menu 1 of menu bar item of menu bar 1 of process`)은 빈 AXMenu 레벨을 수동 우회할 필요 없어 구조 차이·transient nil이 구조적으로 소멸. 라이브 IINA에서 `exists menu item "URL 열기…"` true 검증. (MenuEnumerator.swift `performAction`)

## v0.2.5 — Menu HUD (전면 앱 단축키 표시) (2026-09-03)

- [x] T-035: **현재 전면 앱의 모든 메뉴 단축키를 플로팅 HUD로 표시** — KeyCue 스타일. 호출 `⌃⌥S`(Control+Option+S, 표준 비충돌) 글로벌 핫키. 전면 앱 감지(`NSWorkspace.frontmostApplication`) → `MenuEnumerator.enumerateMenuItems` → 메뉴별 그룹 배치. 닫힘: ESC/토글/외부 클릭. 설정에서 HUD 표시 방식(플로팅/전체 보기)+핫키 변경. (ConfigStore 예약ID, AppDelegate NSPanel, MenuCheatSheetView/MenuHUDOverlayView, SettingsView 섹션) — 후속: 4열 고정 그리드(`i % 4`) + 단축키 없는 메뉴 포함(`allItems` 잎 평탄화) + 모디파이어/제목 폴백 수정 + HUD 헤더 범례/토글 (아래 T-035-2/-3/-4 반영)

## v0.2.6 — 시트 상단 정렬 + 동작 메뉴 명령 단계 (2026-09-03)

- [x] 시트 내용 상단 정렬 — '새 동작' 이름 입력 시트와 단계 편집 시트가 수직 중앙 정렬 → `.frame`에 `alignment: .topLeading` 추가 (`ShortcutStationView.swift`)
- [x] T-036 (원본 기록, 2026-09-03): **동작(단축어) 메뉴 명령 단계 실행 불가 해결 + 앱/메뉴 선택 UI** — ~~기존 `buildStep`의 `.menuCommand`가 `target=""`로 만들어 실행이 구조적으로 실패. 단계 편집에서 앱 피커 → 메뉴 트리 선택~~ → **구현 안 됨. 위 v0.2.6의 [ ] 항목 참조 (2026-09-27 감사)**

## v0.3 — 동작을 iPhone 단축어(Shortcuts) 방식으로 전환 (2026-09-03, 8 Phase)

- [x] T-101: 도메인 모델 확장 — `ActionType` 12카테고리(앱/문서/웹/메시지/스크립트/파일/시스템/효율/개발/AI/흐름제어/기타) + `Variable`/`FlowControl`/`AutomationTrigger`/`ShortcutPermissions` + `ShortcutItem.combo/automations/variables` + `PersistedShortcut` JSON 데이터 컬럼(steps/triggers/variables/permissions)
- [x] T-102: 편집 UI — `ActionCatalogView`(액션 카탈로그)+`VariablePanelView`(변수 패널)+`StepRowView`/`BlockStepRow`/`StepListView`(계층 단계)+`ShortcutEditorView` 3열 편집기(카탈로그 | 단계 | 순서), `ShortcutStationView` 갱신
- [x] T-103: AI 통합 — `AIAvailabilityManager`(macOS 26 Gate)+`UseModelExecutor`/`WritingToolExecutor`/`ImagePlaygroundExecutor` (FoundationModels `#if canImport`+`#available` 폴백), 커스텀 Logger 전환, 배터리(IOKit)/Wi-Fi(CoreWLAN) 조회
- [x] T-104: 흐름 제어 엔진 — `ExecutionEngine` (If/Otherwise, Repeat/Repeat Each, Choose from Menu, Stop Shortcut, Set/Output Variable, Run Shortcut stub)
- [x] T-105: 자동화 트리거 — `AutomationManager` (시간/폴더(파일 변경 FSEvents+3s debounce)/배터리/충전기), 등록/해제/재등록, `runAutomation` 콜백
- [x] T-106: 변수 해석기 — `VariableResolver` (`{매직변수}`, `{특수변수:name}` 치환, 배터리/Wi-Fi, 변수 사전/단계 출력/마지막 출력 컨텍스트)
- [x] T-107: 단계/자동화/변수 설정 UI — `StepSettingsView`(유형별 설정 시트: If/Repeat/Choose/UseModel/WritingTool/ImagePlayground/SetVariable/Comment 등)+`AutomationSettingsView`(트리거 추가/삭제)+`createDefaultStep`/`saveAutomations`/`saveVariables` 연동
- [x] T-108: **Phase 8 실행/영속화 통합** — ① 단축키(combo)→단축어 실행 경로 확인(`handleHotKey`/`repeatLastBinding`) + 실행 통계(`lastRunAt`/`runCount`) 갱신 ② RunShortcut 완성(`ExecutionEngine.shortcutProvider` = ConfigStore에서 주입하여 실제 단축어 조회·실행) ③ `syncShortcut`이 automations/variables/permissions 등 전 필드 영속화 + 에디터 확장 메서드(`updateShortcutSteps/_Name/_Description/_Automations/_Variables`)가 `syncShortcut` 호출 ④ `executeSetVariable`에 VariableResolver 변수 치환 + 값 타입 추론(숫자/불리언)

- [x] 이번 v0.3 작업으로 'iPhone 단축어 방식 재검토' 백로그 항목 구현 완료(아래 백로그에서 제거)

## v0.3.1 — 흐름·자동화·AI 실행 심층 감사 버그 수정 (2026-09-03, P1)

- [x] T-110: B13 반복 인덱스/항목 특수변수 해석 — `ExecutionContext.repeatIndex/repeatItem` 추가 + `executeRepeatCountEach` 설정 + `makeResolveContext` 전달
- [x] T-111: B14 `notEquals` rightOperand 없을 때 항상 true 수정 + B15 If 조건 특수변수(`ResolveContext` 기반 평가 전환)
- [x] T-112: B8 whileLoop 0회 조용한 실패→1회 폴백 + E-MAC-FLOW-7008, B9 Choose from Menu `NSAlert` 메인 스레드 강제
- [x] T-113: B16 `runPauseUntilInput` no-op→실제 블로킹, B17 `runWait` 메인 스레드 블로킹→백그라운드 분기
- [x] T-114: B10 충전기 트리거 연결/해제 독립 평가, B11 폴더 이벤트 타입 FSEvent 플래그 파생+필터
- [x] T-115: B19 실행 통계 실패 시 미증가, B18 자동화 재등록 커버 확인
- [x] T-116: `VariableResolver.stringValue` 정수 포맷("2.0"→"2") + `build_and_run.sh test` 서브커맨드 추가
- [x] T-117: 단위 테스트 19건 추가(`ApexKeyFlowTests`) + 전체 통과 검증

## v0.3.2 — 빈 창 제거 + 패널 토글 + 전체화면 HUD 정렬 (2026-09-03)

- [x] T-118: A — SwiftUI `WindowGroup{EmptyView()}` 빈 창 근본 제거 — `ApexKeyApp.swift` 삭제 + `main.swift`(AppKit `@main`) 전환 + `applicationShouldHandleReopen` 재실행 시 빈 창 방지
- [x] T-119: B — `togglePanel` '뒤로 숨은 패널'을 앞으로 가져오기(`isKeyWindow` 기반 분기 + `orderFrontRegardless`)
- [x] T-120: C — 전체화면 HUD 단일 메뉴 그리드 좌측 정렬(4열 틀 유지, `.frame(maxWidth:.infinity, alignment:.leading)`)
- [x] T-121: D — 전체화면 HUD 단축키 없는 항목 keycap 자리 유지(`shortcutSlot` 빈 자리 추가)
- [x] T-122: 검증 — 빌드 SUCCEEDED + `open` 첫 실행/재실행 창 0 + `[PANEL] 열기/닫기` 분기 + 전체화면 HUD 표시/닫기 + unit 테스트 36/37(기존 1건 환경 의존 무관)
- [x] T-123: E — 전 앱에서 시스템 '서비스' 메뉴(Services/submenu, 제목 '서비스') 통째 제외 — 전 앱 일관 제거
- [x] T-124: F — HUD macOS 표준 레이아웃 '메뉴명 … 단축키(오른쪽)' 전환 + 서브메뉴 indent(부모 ▸ + 자식 depth 들여쓰기) — 전체화면+플로팅, `MenuItem.depth`+`flattenedWithDepth`
- [x] T-125: G — HUD 서브메뉴 부모 클릭 크래시(SIGTRAP, `path[1..<0]`) 수정 — 최상위 depth 0 노드 생략 + `path.count>1` 가드 + `!isSubmenu` 실행 차단
- [x] T-126: 검증 — 빌드 SUCCEEDED + HUD macOS 표준 배치·indent·서비스 제거 정상 + 크래시 없음 + unit 테스트 36/37(기존 1건 환경 의존 무관)

## v0.3.3 — 스크립트 동작 쉽게 만들기 (2026-09-16)

- [x] T-130: 셸 실행 강화 — `ActionExecutor.runShellScript`가 Homebrew/Android SDK PATH 자동 포함 + 출력/종료코드 로그 + 성공 여부 반환. `.runScriptInShell` 미구현(E-MAC-ACT-3005) 해소. `ExecutionEngine`에 `.script`/`.runScriptInShell` 명시 분기(변수 토큰 치환 후 실행)
- [x] T-131: 스크립트 전용 설정 UI — `ScriptSettingsView`(제목+여러 줄 명령+테스트 실행 버튼). `ShortcutEditorView.selectStep`이 스크립트 단계도 설정 창 열도록 연결 (기존엔 설정 창이 안 열려 target 비어있는 채로 방치됨)
- [~] T-132 **(무효화 — 2026-09-29 확인)**: `ADB Wi-Fi 연결` 샘플 동작 자동 제공 — ~~첫 실행이 아닌 기존 사용자도 이름 기준 1회 생성~~ → **실제 코드는 생성이 아니라 삭제** (`ConfigStore.swift:301-304` `ensureADBWifiSample()` → `removeLegacyAndroidShortcutsIfNeeded()`). v0.8 S-05가 무효화했으나 `[x]` 잔존 → **[~] 무효화](plans/ACTION_AUDIT_v3_macos.md)**. 2026-09-29에 코드 재확인: `ConfigStore.swift:384-385`에서 `ensureADBWifiSample()`가 `removeLegacyAndroidShortcutsIfNeeded()`만 부른다. Android 미러는 `SystemActionType.androidMirror`로 이관됐으므로 **샘플 동작을 만들지 않는 게 의도된 설계**다
- [x] T-133: 스크립트 테스트 결과 표시 — `runShellScriptResult`가 출력/종료코드 반환, `ScriptSettingsView`에 성공·실패 배지 + 결과 텍스트 표시. `ApexKeyScriptTests` 7건(ADB 실기 end-to-end 포함)
- [x] T-134: Cmd+C/V/X/A/Z 미동작 — 메인 메뉴에 앱 메뉴만 있고 편집 메뉴가 없어 first responder로 전달 불가. `AppDelegate.makeMainMenu`에 편집 메뉴(실행 취소/다시 실행/잘라내기/복사/붙여넣기/지우기/모두 선택, target nil=responder chain) 추가. `ApexKeyMenuTests` 회귀 테스트
- [~] T-135 **(무효화 — 2026-09-29 확인)**: 동작 고정 프리셋 — ~~시스템 탭(SystemActionType)과 동급 취급. `BuiltInShortcutPresets`(Android Untether/Mirror 2개…)에 코드 고정 + `ensureBuiltInShortcuts`가 이름 기준 자동 보충~~ → **실제 코드는 빈 배열 + 삭제** (`ConfigStore.swift:428-430` `BuiltInShortcutPresets.all = []` "호환용 스텁", `ensureBuiltInShortcuts()`는 `removeLegacyAndroidShortcutsIfNeeded()` 호출). v0.8 S-05가 무효화 → **[~] 무효화](plans/ACTION_AUDIT_v3_macos.md)**. 2026-09-29에 코드 재확인: `ConfigStore.swift:384-385`에서 `ensureADBWifiSample()`가 `removeLegacyAndroidShortcutsIfNeeded()`만 부른다. Android 미러는 `SystemActionType.androidMirror`로 이관됐으므로 **샘플 동작을 만들지 않는 게 의도된 설계**다. 미러 scrcpy 옵션(`--show-touches --stay-awake --legacy-paste --max-size=1024 --video-bit-rate=2M --max-fps=30`) 반영은 유효
- [x] T-136: 편집기 빨간 X 저장 유실 — 단계 설정 수정 후 윈도우 닫기(빨간 X)로 닫으면 저장 없이 유실 (헤더 X만 저장). `ShortcutEditorView`에 `.onDisappear` 저장(단계/이름/설명/자동화/변수) 추가. `build_and_run.sh debug`에 기존 앱 종료+재시작(5/5) 추가

## v0.4 — 깊은 리팩터 R1 (2026-09-16, PLAN_v0.4_refactor)

- [x] R-01: 엔진 default 실패 전파 + 변수 치환 (단계 실패가 전체 success에 반영되도록 루프에 ok 추적 추가)
- [x] R-02: wait 순서 버그 (호출 스레드 동기 sleep + 메인 경고 E-MAC-ACT-3006)
- [x] R-03: pauseUntilInput 메인 교착 가드 (메인 호출 시 백그라운드 전환)
- [x] R-04: MenuEnumerator 타입ID 비교 + unsafeDowncast (as! 제거, E-MAC-MENU-3004)
- [x] R-05: saveContext/fetchContext/StoreCoding 헬퍼 (try? 저장·조회·JSON 30여 곳 묵살 해소, E-MAC-STORE-5001/5002/5003/5004)
- [x] R-06: 죽은 코드 삭제 (runScript 래퍼, debugInfo, toModelContext, value(forName:)) — executeFollowUp는 Follow-Up 토글 UI용이라 유지
- [x] R-07: PATH 상수 단일화 (ShellEnvironment)
- [x] R-08: 카테고리 매핑 정합 (5종 .variables 귀속 + automationRun/trigger 목록 완성)
- [x] R-09: ActionType 메타데이터 테이블화 (ActionMetadata.swift 152항목) + 정합성 테스트
- [x] R-10: ConfigStore 영역별 분할 (동일 클래스 extension 9파일, API 동결, private→internal)
- [x] R-11: summary 반복 nil "0회"→"반복"

## v0.5 — 다국어 지원 (i18n, PLAN_v0.5_i18n)

- [x] T-140: Localizable.strings(ko/en) 생성 + LanguageManager 싱글턴 + ConfigStore appLanguage 저장
- [x] T-141: SettingsView 언어 선택 섹션(Picker: 시스템/한국어/영어) + 재시작 필요 안내 — **파이프 교착 제거 (4곳 → ProcessRunner, 동시 드레인 + 타임아웃) — 9건 테스트**
- [x] T-142: 전체 UI 문자열 키 추출·ko/en 번역 + Text(LocalizedStringKey) 치환 + ActionMetadata 연계 — **`String(Int(v))` 크래시 가드 (2^53 미만 + 유한) — 8건 테스트**

## v0.6 — 잔여 문자열 다국어화 (PLAN_v0.6_l10n)

- [x] L-01: 키 "variable.*" 추가 + VariableModels displayName 로컬라이즈
- [x] L-02: 키 "condition.op.*"·"flow.*" 추가 + FlowControlModels 로컬라이즈
- [x] L-03: 키 "category.app.*" 추가 + AppItem AppCategory 로컬라이즈
- [x] L-04: 키 "system.action.*"·"color.name.*" 추가 + SystemActionType/ShortcutColor 로컬라이즈
- [x] L-05: 키 "step.*" 추가 + Shortcut.summary/runCount/lastRun 로컬라이즈
- [x] L-06: 키 "error.user.*" 추가 + ExecutionEngine/ActionExecutor/AIAvailability 사용자 에러 로컬라이즈
- [x] L-07: ConfigStore(+Preferences/+Macro/+Bindings) + Views(ThemeSettings/SidebarNavigation/StepSettings/MenuHUD/HotKeyRecorder) + AppDelegate 창 타이틀 로컬라이즈
- [x] L-08: ApexKeyModelTests를 키 기반 비교로 재작성 (언어 무관)
- [~] L-09 **(기록 정정 — 결함 아님)**: 검증 — ~~strings 문법(plutil OK) + 코드 참조 키 526 전수 존재~~ + build_and_run test smoke 통과(compile) + 현지화 가드 0건 통과 → **"키 526 전수 존재"는 거짓 주장**이었다. `scripts/check-localizable.py`는 한글 리터럴 검사만 하고 **키 존재 검사 로직 0건** — 2026-09-29에 `missing|exists|not in` 검색으로 재확인했다. 누락 키는 게이트를 통과하고 **UI에 원문 키로 노출된다**. 키 수는 계속 늘어나므로 문서에 고정하지 않고 `docs/README.md`에 결함으로만 기록한다
- [x] L-10: 서비스 출력 로컬라이즈 — WritingToolExecutor(8) / ImagePlaygroundExecutor(2) / VariableResolver(3) / MenuEnumerator 상태(4)
- [x] L-11: LLM 프롬프트 로컬라이즈 — UseModelExecutor FollowUp 대화 헤더·역할 (3키)
- [x] L-12: 가드 스크립트 `scripts/check-localizable.py` 추가 + `build_and_run.sh` 게이트 연결

## v0.7 — 전체 리팩토링 + 버그·동작 연결 점검 (2026-09-21, PLAN_v0.7_refactor-bugfix)

- [x] G-01: `print` → Logger (ThemeConfigurationStore)
- [x] G-02: PATH 단일화 (`ShellEnvironment.extraPaths`)
- [x] G-03: LaunchConfig 코덱 실패 로그
- [x] B-01: AI 3종 Bool 반영
- [x] B-02: RunShortcut 실패 반환 + depth 10 가드
- [x] B-03: url/file 빈값 false + `toast.reason.file_missing`
- [x] B-04: If/Repeat/Choose 설정없음 실패 반환
- [x] B-05: `removeShortcut` 자동화 unregister
- [x] B-06: 편집기 복제 새 UUID
- [x] B-07: `executeBinding` 토스트 + lastID
- [x] B-08: 예약 핫키 영속화 + 중복 검사
- [x] B-09: 편집기 실행 변수/권한 포함
- [x] 테스트 8건 + 전체 139건 0실패 + 빌드 성공

## v0.8 — 시스템 탭 → 프리셋 통합 + 워크플로우/자동화 (2026-09-22, PLAN_v0.8_system-integration)

- [x] S-01: 명칭 변경 — "동작"→"워크플로우" (ko/en: ui.shortcut·station.empty·menu.edit_shortcut·sidebar.binding_counts·recorder.test_success·palette.*)
- [x] S-02: 시스템 탭 제거 — SidebarView 행 제거, MainWindowView `.tool(.system)` 제거, SystemActionsView.swift 삭제
- [x] S-03: 프리셋 추가 UX — ShortcutStationView "프리셋 추가" 버튼 + 체크박스 시트, `ConfigStore.addPresetShortcuts`(1단계 워크플로우 생성, 동명 중복 방지)
- [x] S-04: 시스템 스크립트 편집 이관 — `SystemScriptEditorView` 공개 분리 + StepSettingsView `.system` 케이스 임베드
- [x] S-05: seedSampleShortcuts 제거 — 설치 시 워크플로우 빈 상태
- [x] S-06: 기존 `.system` 바인딩 전부 해제(load 시 정리) + `systemBindings`/`setSystemBinding` 제거
- [x] S-07: 자동화 탭 신규 — `ToolSelection.automation`, SidebarView 행(트리거 수 배지), `AutomationBrowserView`(워크플로우 카드 + 트리거 목록 + 새 자동화 워크플로우 선택)
- [x] S-08: 검증 — 테스트 139건 0실패(2 skip) + 빌드 성공 + 현지화 가드 통과

## v0.9 — 업데이트 확인 (2026-09-22)

- [x] U-01: ReleaseChecker 신규 (조회+버전비교+404 구분)
- [x] U-02: ConfigStore+Update (상태·주기 weekly·확인시각 영속)
- [x] U-03: ReleaseNotesView + UpdateAvailableSheet (DMG 단일 안내)
- [x] U-04: 3 진입점 (설정·정보·메뉴바) + 수동 확인 자동 팝업
- [x] U-05: 현지화 update.* 19키 (ko/en 778→797)
- [x] U-06: release.yml (v*.*.*·버전검증·DMG 단일·release-notes)
- [x] U-07: ReleaseCheckerTests 12건 + 실기 재실행 검증

## v0.10 — P0 크리티컬 수정 (2026-09-22, PLAN_v0.10_p0-fixes)

- [x] F-01: AutomationManager NSLock 교착 (unregister 락 해제 후 rebuild)
- [x] F-02: 반복 count 0·음수 크래시 가드 (1...count 트랩 방지)
- [x] F-03: AppDetail URL Scheme 강제 언랩 2곳 제거
- [x] F-04: Localizable 중복키 `ui.app_detail.select_system` 제거 (ko/en)
- [x] F-05: 메뉴 실행 메인 블로킹 경고 로그 (performAction 메인 경고, 전체 비동기화는 후속 과제)

## v0.11 — P1 엔진·핫키 정합화 (2026-09-22, PLAN_v0.11_p1-engine-hotkey)

- [x] G-01: breakLoop 성공 둔갑 + Break 무시 (execute가 breakLoop를 삼켜 반복이 끝까지 실행되던 문제, ok 누적·상위 전파)
- [x] G-02: RunShortcut depth off-by-one (`> 10` → `>=`, 실제 11단계 허용)
- [x] G-03: 반복 인덱스 쓰레기 출력 (repeatIndexVariable nil이면 매번 랜덤 UUID 기록)
- [x] G-04: registerAllBindings 실패 묵살 (반환값 무시 → 실패 수 로그)

## v0.12 — UI 저장·실행통합 (2026-09-22, PLAN_v0.12_ui-save-exec)

- [x] U-01: 편집기 빨간X 이름·설명 유실 (onDisappear는 자동화만 저장)
- [x] U-02: SystemScriptEditor 미저장 침묵 유실 (isDirty인데 닫으면 소실)
- [x] U-03: execute(binding) 80줄 복제 (executeWithDetail와 전 분기 중복)

## v0.13 — 코덱·PATH 단일화 (2026-09-22, PLAN_v0.13_codec-path)

- [x] C-01: PATH 폴백 리터럴 2벌식 (ShellEnvironment 단일 출처 위반 잔재)
- [x] C-02: LaunchConfig 코덱 분산 (ActionExecutor·Shortcut·StepSettingsView 3처)

## v0.14 — 대형 파일 분할 1 (2026-09-22, PLAN_v0.14_split-stepsettings)

- [x] D-01: StepSettingsView 1150줄 → StepSettings/ 6파일 (이동만, sectionCard internal 전환)

## v0.15 — 대형 파일 분할 2 (2026-09-22, PLAN_v0.15_split-theme)

- [x] D-02: Theme.swift 888줄 → Theme/ 4파일 (이동만, public 유지)

## v0.16 — 저장소 P0 데이터 소실 방어 (2026-09-22, PLAN_v0.16_store-p0)

- [x] S-01: blob 쓰기 가드 — StoreCoding.encodeKeeping + undecodableBlobColumns + syncShortcut 손상 컬럼 원본 유지 (P0-3)
- [x] S-02: 레거시 저장소 1회 이관 — Application Support/default.store → com.borasarang.ApexKey/ (store+wal+shm) (P0-1)
- [x] S-03: 컨테이너 실패 격리 — .corrupt-{stamp} 이동 후 재시도 + storeRecoveryBackupPath 게시 (P0-2)

## v0.17 — 자동화·핫키 P0/P1 (2026-09-22, PLAN_v0.17_automation-p0)

- [x] A-01: activeTimers 날짜 키(yyyy-MM-dd-HH:mm) + unregister 정리 + .none UserDefaults 1회 영속 (P0-4)
- [x] A-02: ⌘⇧↩ 사이보그 교착 — resumePauseUntilInput Carbon 경로 + 대기 중 반복 실행 금지 (P0-5)
- [x] A-03: RepeatRule weekly/monthly/custom 실구현 + TimeOfDayTrigger 기준 필드 + 설정 UI
- [x] A-04: 미구현 트리거 8종·file — isWatcherSupported 가드 + E-MAC-AUTO-6001 + UI 비활성
- [x] A-05: ignorePatterns glob 적용
- [x] A-06: FSEvent 복합 flags 전 타입 산출·교집합 발동
- [x] A-07: 핫키 프로브 일회성 signature + beginTest 선행 endTest + 죽은 코드 제거

## v0.18 — UI/UX P1 수정 (2026-09-22, PLAN_v0.18_uiux-p1)

- [x] U-01: alwaysOnTop init 강제 리셋 → 저장값 복원 (E-MAC-UX-9001)
- [x] U-02: 한글·비ASCII 변수명 regex → `[^{}:]+` 3곳 (VariableResolver/UseModelExecutor/AIModels) (E-MAC-UX-9002)
- [x] U-03: StopShortcut actionParameters decode → outputVariable 반영 + 편집기 encode (E-MAC-UX-9003)
- [x] U-04: osascript stderr 분류 — -1743 권한/-600 앱미실행/메뉴없음 (E-MAC-UX-9004)
- [x] U-05: 하드코딩 Apple/서비스 → excludedMenuBarTitles 상수 (E-MAC-UX-9005)
- [x] U-06: 빈 메뉴바 조회 실패 warn 승격 (E-MAC-MENU-7006)
- [x] U-07: ReleaseChecker 403/429 rateLimited + isNewerStrict 프리릴리스 비교 (E-MAC-UX-9007)
- [x] U-08: AppleLanguages → LanguageManager.setLanguage 단일 출처 (E-MAC-UX-9008)
- [x] U-09: ThemeManager 하드코드 pref 키 → PrefKeys 상수 (E-MAC-UX-9009)

## v0.19 — UI 고정프레임·다중모니터·undo (2026-09-22, PLAN_v0.19_ui-screen-frame)

- [x] U-10: NSScreen.main 5곳 → screen(for:) 유틸 (창 소속→마우스→main→screens.first)
- [x] U-11: Toast 340 고정폭 → minWidth 340/maxWidth 440 + fixedSize
- [x] U-12: StepSettings 시트 480×680 → min+ideal 크기
- [x] U-13: HotKeyRecorder 300×80 → min+ideal 크기
- [x] U-14: HUD 4열 고정 → 화면 폭 기반 preferredColumnCount 동적
- [x] U-15: © 2026 하드코딩 → Calendar 연도 (AboutView)
- [x] U-16: `esc` 비로컬라이즈 → palette.esc_key 키 (ko/en)
- [x] U-17: Edit 메뉴 undo/redo → responder chain 위임. **정정**: `AppDelegate+Menus.swift:53-54`는 `Selector("undo:")` + responder chain으로 등록하고 `AppDelegate.undo/redo`(`:161-171`)는 `#selector` 연결 없이 **미사용 상태**. responder chain이 처리하므로 기능 자체는 동작하나, CHANGELOG의 "위임 연결" 기술은 과장. `E-MAC-UI-9108` 코드 부재

## v0.20 — 대형 파일 분할 + CI pipefail (2026-09-22, PLAN_v0.20_refactor-split-ci)

- [x] R-01: CI `run: |` 블록 `set -euo pipefail` (ci.yml 2 + release.yml 7) — E-MAC-CI-9201
- [x] R-02: CustomTheme.swift 1600줄 → Theme/ 8파일 분할 (Metadata/Colors/Background/Glass/StyleTokens/CustomTheme/Presets/Color+ThemeHex)
- [x] R-03: AppDelegate.swift 950줄 → 본체 + extension 6 + Windowing (cross-file `private` 제거)
- [x] R-04: androidMirrorScriptPath 하드코 절대경로 — **T-161 `1d82cb6`에서 이미 수정됨**(2026-09-29 확인). `SystemActionExecutor.ensurePortableMirrorScriptPath()`는 Application Support만 사용하고 번들/소스 리소스에서 시드한다. 소스의 `/Users/lee/`는 **과거를 설명하는 주석**뿐이고 코드는 아니다 — TODO가 낡아 있었다

## v0.21 — 감사 결함 수정 (2026-09-27, PLAN_v0.21)

> 근거: 5개 계층 정밀 감사(실행 엔진 / 저장소 / AX·액션 / 핫키·자동화 / 문서 정합) + 153종 카탈로그 현실 매핑.
> 기준선: 빌드 경고 0 · 테스트 171건 0실패 · i18n ko/en 801키 일치 · `as!`/`fatalError` 0건.
> 상세: `docs/plans/PLAN_v0.21_audit-fix_macos.md` · `docs/plans/ACTION_AUDIT_v3_macos.md`

### Phase A — P0

- [x] T-141: **파이프 교착 제거 (앱 영구 정지)** — `waitUntilExit()` 후 `readDataToEndOfFile()` 4곳을 동시 드레인으로. 64KiB 초과 출력 시 메인스레드 교착 → 핫키·패널·메뉴바 전체 정지 (강제종료 외 복구 불가)
- [x] T-142: **`String(Int(v))` 크래시 가드** — `inf`/`NaN` fatalError (`VariableResolver.swift:30`)
- [x] T-143: **AI 3종 스텁 거짓 성공 제거** — `UseModel`/`WritingTool`/`ImagePlayground`가 FoundationModels 미연동 상태에서 `return true`. 실패 반환 + 카탈로그/README/웹 문구 정정 — **AI 3종 스텁 → 실패 반환 + 가용성 판정 정직화 + README/웹 문구 정정 — 10건 테스트**
- [x] T-144: **`setLaunchBinding` 파괴-후-검증 제거** — 삭제 전 중복 사전 검증, `addBinding` → `Bool` 반환. 핫키 무음 소실 — **`setLaunchBinding` 파괴-후-검증 → 사전 검증 + `HotKeyApplyResult` 반환**
- [x] T-145: **셸 인젝션 방어** — `ShellEnvironment.quoted(_:)` 도입. AppleScript 경로만 이스케이프가 있는 비대칭 — **셸 인젝션 방어 — `ShellEnvironment.literal` + `resolveText(escaping:)` — 11건 테스트**
- [x] T-146: **Info.plist 버전 단일 출처화** — `project.yml` `MARKETING_VERSION`으로 이전. 현재 1.0 고정이라 `release.yml` 태그 대조에서 **다음 릴리스가 반드시 실패** — **Info.plist 버전 단일 출처화 — project.yml `MARKETING_VERSION` + `check-version.py` 게이트**
- [x] T-147: **테스트 격리** — 싱글론 오염 테스트(`HotKeyService.shared`에 ⌘H 실제 등록·미해제) 제거 — **테스트 격리 — ⌘H 싱글론 오염 제거 + 핫키 상태 전이 테스트**

### Phase B — P1

- [x] T-148: **반복 내부 실패 전파** — `executeRepeatCount`/`Each`가 내부 `success:false`를 버리고 성공 반환 — **반복 내부 실패 전파 (`executeRepeatCount`/`Each`) — 10건 테스트**
- [x] T-149: **에러 메시지 보존** — `execute(steps:)`가 `error` 문자열을 버림 → 토스트에 실제 원인 미노출 — **에러 메시지 보존 — 최초 실패 사유를 Result로 전파**
- [x] T-150: **스크립트 출력이 소스코드로 기록** — `runShellScript`가 stdout을 버림 — **셸 단계 출력이 소스코드가 아닌 실제 stdout**
- [x] T-151: **일반 액션 `setOutput` 누락** — `default:` 분기가 출력을 남기지 않아 `{lastResult}`가 과거 잔여값 — **일반 액션 `default:` 분기의 `setOutput` 누락**
- [x] T-152: **핫키 저장 실패 전달** — `onRecord` → `Bool` 반환. 현재 "적용되었습니다"가 거짓말 — **핫키 저장 실패 전달 — `onRecord` → `String?` 반환**
- [x] T-153: **`removeApp` 연관 바인딩 정리** — `pruneRemovedApps()`가 매 실행 호출 → **외장드라이브 뽑으면 고아 핫키가 매번 재등록** — **`removeApp` 연관 바인딩 + Carbon 핫키 정리 (E-MAC-STORE-5007)**
- [x] T-154: **`showHiddenApps` 영속화** — 설정 토글이 매 실행 리셋 — **`showHiddenApps` 영속화 (E-MAC-STORE-5008)**
- [x] T-155: **테마 활성 ID 키 이중 정의 해소** — `ApexKeyActiveThemeId` vs `activeThemeId` 연결 코드 0건 — **테마 활성 ID 키 단일 출처화 (E-MAC-UX-9011) — 6건 테스트**
- [x] T-156: **FSEventStream 해제 전 콜백 큐 동기화** — use-after-free 창 — **FSEventStream 해제 전 콜백 큐 barrier 동기화 (E-MAC-AUTO-8002)**
- [x] T-157: **osascript 오류 분류 정정** — 미실행 앱·없는 메뉴가 전부 `-1728`. `-1743`은 Automation TCC (현재 "손쉬운 사용 권한"으로 오표기) — **osascript 오류 분류 정정 — `-600` 제거, `-1728` 경로 오류, `-1743` Automation (E-MAC-MENU-7007)**
- [x] T-158: **`menuPath` 단일 세그먼트 처리** — `count==1`이면 구조적으로 100% 실패. `ApexKeyStoreTests:99-103`이 이를 green 고정 중 → 테스트 갱신 필요 — **`menuPath` 단일 세그먼트 처리 — 최상위 메뉴 클릭으로 분기 (E-MAC-MENU-7008) — 12건 테스트**

### Phase C — 카탈로그 정합

- [x] T-159: **미구현 125종 카탈로그 정리 + 컴파일 타임 정합성 검사** — `ActionType` ↔ 핸들러 — **미구현 125종 카탈로그 정합 + **컴파일 타임 전수 검사** — 10건 테스트**
- [x] T-160: **자동화 트리거 8종 숨김 + 배지 정합** — `automationTriggerCount`가 실제 등록 수가 아님. README 광고 4종(display·wifi·bluetooth·app) 비작동 — **자동화 트리거 배지 정합 + README 정정 (E-MAC-AUTO-8003)**
- [x] T-161: **하드코 절대경로 제거** — `SystemActionExecutor.swift:70-71` — **하드코 절대경로 제거 (E-MAC-SYS-8006)**
- [x] T-162: **죽은 코드 정리** — `resolveToken`/`ControlFlow.breakLoop`·`continueLoop`/`RunShortcutAction`/`Variable.tokenString`/`runsInBackground`/`isUsableKeyCode`/`moveBinding` — **죽은 코드 정리 — isUsableKeyCode/moveBinding/moveStep·MoveDirection/stopAll/Result.stopped**
- [x] T-163: **죽은 자산 정리** — 미사용 스크립트 6개, 죽은 i18n 키 23개 — **죽은 자산 정리 — 미사용 스크립트 6개, ui.system.* 키 9건**
- [x] T-164: **`build_and_run.sh test` smoke/unit/full 실제 분리** — 현재 3분기 완전 동일 — **`build_and_run.sh test` smoke/unit/full 실제 분리 + **실패 exit code 전파****
- [x] T-165: **`release.yml`에 현지화 가드 추가** — `check-localizable.py`가 ci·build에만 존재 — **`release.yml`에 현지화 가드 + 버전 가드 스텝 추가**

## v0.30 — 단축키 키캡 표시 방법 (2026-10-13)

- [x] T-185: **키캡 6종 + 설정 미리보기 + 13곳 통일** (E-MAC-UX keycap).
  `KeyboardUtil` 토큰화 + `KeycapView` 공통뷰 + `KeycapStyle` 저장(`pref.keycapStyle`) +
  설정 Picker·샘플 미리보기 + 검색 정규화 5곳. `KeycapStyleTests` 10건.
  테스트 525건 0실패 · i18n 967키 일치. 상세는
  [`plans/PLAN_v0.30_keycap_macos.md`](plans/PLAN_v0.30_keycap_macos.md)
- [x] T-186: **지정됨 강조** (E-MAC-UX keycap-hl). `KeycapView.highlighted` —
  본래 단일 캡슐 붙여쓰기 + 엑센트색. 분리형 중립은 유지. 적용: 앱상세·설정·온보딩·
  워크플로우·자동화·에디터 + 목록 `⌘N` 뱃지 강화. 기능 추가 아님(마찰 개선).
  테스트 525건 0실패. 상세는 PLAN_v0.30 §5

## v0.28 — CI 실패 수정 + PR #7 머지 (2026-09-29)

- [x] T-184: **호스트 권한에 의존하던 테스트 수정** — `MenuActionPathTests.
  testMissingMenuItemProduces1728`이 PR #7의 첫 CI에서 실패했다. 로컬에서는 항상
  통과한다. **GitHub Actions 러너에는 접근성 권한이 없어** osascript가 -1728이 아니라
  권한 오류를 낸다 — 그 테스트는 분류 로직이 아니라 **러너의 권한 상태**를 측정하고 있었다.
  `AXIsProcessTrusted()` 대신 **실측 probe**로 측정 가능 여부를 먼저 확인하고,
  없으면 `XCTSkipUnless`로 실제 오류를 남기며 건너뛴다. 로컬에서는 그대로 실행된다
  - **로컬 테스트 통과가 CI 통과를 보장하지 않는다** — PR을 올리기 전 CI가
    유일하게 다른 호스트다

## v0.27 — 클린 빌드 경고 0 (2026-09-29)

- [x] T-183: **클린 빌드 경고 13건(7종) 제거** — `onChange(of:perform:)` migration ·
  `activateIgnoringOtherApps` 제거(14부터 효과 없음) · `weak` 캡처 소유권 정합 ·
  `hideToast()` main-actor 격리 · `hotKeyID` var→let · AppIcon 중복본 삭제.
  **`undo:`/`redo:`는 responder chain용이라 메서드를 선언하면 오히려 동작이 깨진다** —
  `NSSelectorFromString`으로 정적 검사만 우회했다. **같은 이름이라도 호출 API에 따라
  var/let가 다르다**(`GetEventParameter`는 inout, `RegisterEventHotKey`는 값).
  **제거한 13건 중 1건은 오늘 쓴 `HTMLToMarkdown` 코드였다** — 새로 쓴 코드는
  클린 빌드로 확인해야 한다 (점진 빌드는 경고를 숨긴다)

## v0.26 — 저장 계층 복구·debounce + 키 입력·HTML 3종 + Run Shortcut UI (2026-09-29)

> "바로 착수 가능 6건"을 전부 처리. 테스트 381 → **451건 0실패**(2 skip),
> 액션 구현 55 → 59종, i18n 891키. 상세는
> [`plans/PLAN_v0.26_store-and-input_macos.md`](plans/PLAN_v0.26_store-and-input_macos.md)

- [x] T-175: **blob 손상 컬럼 영구 쓰기 잠금에 복구 경로** (E-MAC-STORE-5010).
  `tryRecoverBlob`이 "손상 시점 fallback과 달라졌을 때만" 해제한다.
  **왕복 검증만으로는 fallback(`[]`)과 정상값을 구별할 수 없다** — fallback도 왕복에
  성공하므로 원본 보호 가드가 자기 목적을 무력화한다. 값의 **출처**를 추적해야 한다.
  컬럼은 독립적 — 안 건드린 컬럼의 잠금은 유지된다. 테스트 9건
- [x] T-177: **`JSONEncoder` 키 순서 결정성** (E-MAC-STORE-5012). ★ 가장 중요한 발견.
  기본 `outputFormatting`은 **프로세스마다 키 순서가 달라진다** (Swift `Hasher` 시드가
  무작위). 실측: 같은 `ShortcutPermissions`를 두 번 인코딩해 165바이트로 길이는 같은데
  내용이 달랐다. `StoreCoding`을 `.sortedKeys`로 고정 — 안 고쳐졌으면 T-175의 가드가
  **간헐적으로 열려 사용자 원본을 덮어썼을 것.** 5회 연속 전체 스위트로 확인
- [x] T-176: **저장 debounce** (E-MAC-STORE-5011). `updateShortcutSteps`만 합치고
  명시적 뮤테이션은 합치지 않는다("추제한 게 안 보인다"는 불안 방지). 종료 시
  `flushPendingSaves()`. `queue.sync` 데드락 회피. 테스트 12건(배선 포함)
- [x] T-179: **`typeText`·`typeNumber`·`htmlToMarkdown`** (E-MAC-TEXT-6003).
  게시와 계획을 분리해 권한 없이 테스트. 한글을 Character 경계에서만 잘라 결합음자
  보호. HTML은 자체 파서 — **태그가 없으면 원문을 돌려주지 않고 실패**시킨다.
  테스트가 실제 버그 3건 잡음(엔티티 `;` 잔존 · `Optional()` 보간 · 닫는 태그 오판)
- [x] T-181: **Run Shortcut 전용 설정 UI** (E-MAC-FLOW-7011). 엔진은 정상이고 UI가
  없었다. `ThemedRoot`가 store를 주입하지 않아 `@EnvironmentObject` 크래시가 날
  뻔한 것을 함께 막았다. 테스트 5건
- [x] T-182: **T-132/T-135/L-09 무효화 정리 + 문서 정합**. `[~]` 표기 도입.
  세 항목의 코드 주장을 2026-09-29에 재검증. 문서 수치 전부 재계산
- [x] **클린 빌드 경고 13건(7종) 정리** — **T-183으로 완료**(2026-09-29). **경고 0.**
  `onChange(of:perform:)` migration · `activateIgnoringOtherApps` 제거 ·
  `weak` 캡처 소유권 정합 · `hideToast()` main-actor 격리 · `hotKeyID` var→let ·
  AppIcon 중복본(`icon_1024.png`) 삭제. `undo:`/`redo:`는 responder chain용이라
  **메서드를 선언하면 오히려 동작이 깨진다** — `NSSelectorFromString`으로 우회
- [ ] **`StoreBlobRecoveryTests` 격리 기전 특정** — 픽스처 격리로 해결했지만
  저장소 공유 시에만 깨지는 **정확한 원인은 특정하지 못했다.** 남겨 둔다

## v0.25 — 수치·날짜·목록 액션 12종 + 문서 구조 정비 + 미완료 장부 (2026-09-29)

- [x] T-172: **수치·날짜·목록 액션 12종 구현** — `changeCase`·`sort`·`surroundText`·
  `wordCount`·`calculate`·`math`·`number`·`outputDifference`·`base64Encode`·`hash`·
  `uuid`·`dateFormatter`. `DataActions`(순수 함수) + `ExecutionEngine.executeDataAction` +
  기존 `TextActionSettingsView` 확장. 테스트 46건 + 엔진 배선 테스트.
  - **계산기는 `eval`을 쓰지 않는다.** 재귀 하강 파서를 직접 구현했다.
    우선순위·오른쪽 결합 거듭제곱·괄호·단항 마이너스 지원, 재귀 깊이 64 제한
  - **0으로 나누기는 명시적 실패.** IEEE 754의 `inf`는 오류가 아니라 조용히 이상한 값이다
  - **정렬에서 숫자가 아닌 항목은 뒤로 보낸다.** 0으로 취급하면 순서가 거짓말이 된다
  - **MD5를 넣지 않았다.** 충돌이 실제로 만들어지는 해시를 제공하지 않는다
  - **테스트가 실제 버그 2건을 잡았다** — ① 괄호 중첩 깊이 제한이 `parsePrimary`에서
    `parse()`를 depth 0으로 호출해 리셋됐다(`((((...))))` 500중첩이 통과) ② 제 테스트의
    기대값 오류
- [x] T-173: **문서 구조 정비** — `docs/README.md`(색인)와 `docs/STATUS.md`(현황 단일 출처)
  신규. `TODO.md` 최상단에 미해결 요약 인덱스 추가 (수는 고정하지 않음). `FUNCTIONAL_CHECKLIST.md` §6에
  "감사 스냅샷이라 낡아진다 — 착수 전 코드와 대조할 것" 경고 추가.
  §8-8 신설(텍스트/데이터 액션 23종 UI 확인 14항목)
- [x] T-174: **미완료 항목 장부 분리** — "안 한 것"이 `STATUS.md`·`FUNCTIONAL_CHECKLIST.md`·
  `TODO.md`에 흩어져 있어 나중에 확인하려면 어디를 봐야 하는지 알 수 없었다.
  `docs/OPEN_ITEMS.md` 신규 — 6개 항목이 **완료 기준과 함께** 체크박스로 남는다.
  세부는 옮기지 않고 링크만 걸었다(체크박스를 두 곳에 만들면 어느 쪽이 밀린
  항목이 되는지 알 수 없다 — `FUNCTIONAL_CHECKLIST.md` §6이 낡아진 것과 같은 종류의 문제).
  **집계 정정**: 이전 보고에서 실동작을 "8건 + 23종 UI"로 적었으나 실제로는
  **§8 전체 52건**이었다(새로 추가한 것만 세고 있었음)

## v0.24 — 텍스트 액션 11종 구현 (2026-09-29)

- [x] T-171: **P1 순수 로직 11종 구현** — `text`·`combineText`·`splitText`·
  `trimWhitespace`·`replaceText`·`regex`·`matchText`·`count`·`formatNumber`·
  `getClipboard`·`setClipboard`. 전부 `ActionType`에는 있었으나 구현 0이었다.
  카탈로그에는 노출되고 실행하면 "미구현" 토스트가 떴다 — T-159가 고친 상태가
  백로그에 남아 있었다.
  - `TextActions`(순수 함수) + `TextActionConfig`(`actionParameters` JSON) +
    `TextActionSettingsView`(전용 UI). **실패를 빈 문자열로 뭉개지 않는다** —
    패턴 오류·빈 입력·비숫자 입력을 구분해 돌려준다
  - **전용 설정 UI가 필수였다.** `implemented`인 액션은 카탈로그에서 선택되는데
    `DefaultSettingsView`로 두면 "정규식"을 골라도 패턴을 입력할 곳이 없다
  - `TextActionsTests` 38건(순수 로직) + 엔진 경유 배선 테스트 2건.
    변환 테스트로 `executeStep`의 case를 지우면 배선 테스트가 실패함을 실측
  - i18n 31키 추가 (ko/en 833키 일치). `check-localizable.py`는 **키 존재를
    검사하지 않는다** — 없는 키는 게이트를 통과하고 UI에 원문으로 노출된다
  - 카탈로그 가드가 정확히 작동: `testKnownUnimplementedRemainPlanned`가
    11종 때문에 실패했다. 목록에서 빼고 역방향 가드를 추가했다
  - 부수: `executeStopShortcut`의 죽은 `?? .null` 제거, `runAutomation`의
    `@Sendable` 클로저 `var` 캡처 제거(Swift 6 오류)

## v0.23 — 저장 계층 안전 + 실행 엔진 백그라운드화 (2026-09-29)

> 인계 문서 `SESSION_2026-09-27_handoff.md` §3의 2·3·4순위를 한 번에 착수.
> 테스트 247 → **294건 0실패** (2 skip). 새 테스트 38건.

- [x] T-167: **스키마 버전 관리 도입** — `ConfigSchemaV1`(`VersionedSchema`) +
  `ConfigMigrationPlan`(`SchemaMigrationPlan`) 추가, `ConfigStore`가 `currentSchema` 사용.
  마이그레이션 stage는 비어 있다 — 무버전 → v1 경량 이관만 수행한다는 뜻이지 이관이
  불필요하다는 뜻이 아니다. `ConfigSchemaMigrationTests` 8건.
  **위험 제거가 목표였다**: 무버전 store를 새 계획으로 못 열면 `quarantineStore`가 발동해
  전 사용자 설정이 격리된다. 그 경로를 테스트로 고정했다.
  함정: `Schema(ConfigMigrationPlan.schemas)`는 컴파일되지 않고(`Schema.init`은
  `[any PersistentModel.Type]`을 받음), `Schema(models)`만 쓰면 `version`이 기본값
  `1.0.0`으로 들어가 버전을 명시하지 않은 새 스키마가 과거와 구분되지 않는다 →
  둘을 `currentSchema`에 묶었다
- [x] T-168: **저장 blob의 키 누락 내성** — T-167만으로는 실제 데이터 소실 경로가
  안 막힌다. blob은 불투명한 `Data`라 SwiftData 마이그레이션이 건드리지 않고, Swift의
  합성 `Decodable`은 **프로퍼티 기본값을 무시한다**(`= false`여도 키가 없으면
  `keyNotFound`). 인계 문서가 지목한 "필드 추가 = 데이터 소실"의 실체가 이것.
  `ShortcutStep`·`ShortcutPermissions`·`Variable`에 관대 `init(from:)` 적용
  (전 필드 `decodeIfPresent ?? 기본값`, 새 필드 추가는 컴파일 에러로 감지).
  `StoreBlobToleranceTests` 9건 — "키 하나씩 제거 → 여전히 디코딩" 스윕이 필드가
  늘어날 때마다 같이 늘어 회귀를 자동 잡는다
- [x] T-169: **`ConfigStore()` 인스턴스 테스트 0건 보강** — `init()`이 `storeURL`을
  하드코딩해서 인스턴스화가 불가능했고, 그 결과 바인딩·앱·동작·스크립트의 모든
  뮤테이션 경로가 검증되지 않았다. `init`를 주입 가능하게 변경
  (storeDirectory·defaults·seedInstalledApps·registerSystemIntegrations, 기본값은 기존 동작).
  `UserDefaults.standard` 하드코딩 17곳을 주입된 `defaults`로 교체.
  `ConfigStoreMutationTests` 23건
- [x] T-170: **실행 엔진 백그라운드화** — 핫키 콜백이 메인 스레드에서 동기 실행해
  `wait 60초` 단계면 UI가 60초 정지. `ExecutionEngine.executionQueue`(직렬) +
  `ConfigStore.runOffMainThread`로 실행만 백그라운드, MainActor 상태 접근은 메인 유지.
  `ExecutionBackgroundTests` 7건 — 동기 실행으로 되돌리면 3건이 실패함을 실측 확인

### 이번 세션에서 배운 함정 (반복하지 말 것)

- **회귀 테스트는 "무엇을 측정하는지"뿐 아니라 "언제 측정하는지"를 검증해야 한다.**
  백그라운드화 테스트의 첫 판은 실행이 **끝난 뒤**에 하트비트를 셌다. 실행이 끝나면
  메인은 다시 자유로워서 동기/비동기 어느 쪽이든 통과했다. 실행 구간 *안*을 봐야 한다
- **호출부 실행 시간 임계값 테스트는 신뢰도가 높다.** 1.5초 단계를 던지고 0.4초 안에
  반환되는지 보는 게 가장 단순하고 확실히 잡는다 (실측 1.505초 vs 임계 0.4)
- **`RunLoop.main.run` 수동 펌프는 XCTest에서 위험하다.** 단독 실행에서는 됐지만 전체
  스위트에서 테스트 루프와 충돌해 불안정했다. 메인 응답성은 `await MainActor.run` 왕복
  지연으로 재는 편이 낫다 (XCTest 루프에 개입하지 않음)
- **단일 경로를 가리키는 테스트는 통과해도 무의미할 수 있다.** `setLaunchBinding`
  회귀 테스트를 "다른 앱과 겹치는 조합 추가"로 썼더니 구버그 구현에서 통과했다.
  실제 버그 조건은 "자기 바인딩을 겹치는 조합으로 교체"였다
- **테스트 픽스처가 호스트 환경에 의존하지 말 것.** `/Applications/Notes.app`을 경로로
  썼다가 이 기기에 없어 두 앱이 모두 prune되어 실패했다. `pruneRemovedApps()`는
  `fileExists`만 보므로 임시 파일이면 충분하다
- **`VersionedSchema`는 컬럼만 보호한다.** blob 스키마 변경은 손대지 못한다 →
  T-168이 별개로 필요하다

## v0.22 — 무서명 릴리스 고지 정직화 (2026-09-29)

> 인계 문서 `SESSION_2026-09-27_handoff.md` §3의 1순위. 2026-09-29 사용자 결정 **(b) 문구 정직화** —
> Developer ID 서명·공증(a)은 Apple Developer Program 가입이 선행이라 **보류**, 남는 것은
> "무서명이라는 사실을 사용자에게 정직하게 알린다"였다.

- [x] T-166: **무서명 릴리스 사실 고지** — 릴리스 노트 템플릿에 Gatekeeper 안내만 있고
  **"업데이트마다 접근성 권한 재승인"이 빠져 있었다.** 사용자가 버전업 후 메뉴가 동작하지 않는
  원인을 알 수 없는 상태였다. README(ko/en)·릴리스 노트 템플릿·랜딩(ko/en) 4곳에
  증상·대응·기술적 원인(CDHash)을 명시.
  — `README.md` / `README.ko.md` 설치 절 · `release-notes/_template.md` "알려진 제약" 신규 절
  (릴리스마다 복사하도록 명시) · `website/index.html`·`website/ko/index.html` 다운로드 절
- [ ] **T-166 후속 — Developer ID 서명 + notarization** — (b) 결정으로 **보류**.
  Apple Developer Program(연 $99) 가입이 선행 조건. T-029의 "고정 TeamID → CDHash 유지 →
  접근성 권한 유지" 수정이 **배포본에서 무효인 이유가 이것**이므로, 가입 시 착수하면
  `release.yml`의 `CODE_SIGNING_ALLOWED=NO` 해제 → `CODE_SIGN_IDENTITY=Developer ID Application` +
  `notarytool` + T-166의 고지 4곳 정리. `FUNCTIONAL_CHECKLIST.md` §6 "CI 서명 경로"도 함께 해결.

## 다음 백로그

- [x] 대형 파일 분할 (CustomTheme 1600줄·AppDelegate 950줄) — v0.20
- [x] blob 손상 덮어씀 가드 (P0-8) — **v0.16 S-01 `encodeKeeping`으로 이미 구현됨**. 잔류 백로그가 아님 (2026-09-27 감사 확인)
- [~] ~~`menuPath` 편집 UI + `system` 선택 UI (P1-5 잔류)~~ — T-036으로 이관됨. 별개 작업이 아니다.
  **`runShortcut` 선택 UI는 T-181로 완료** (2026-09-29) — 전용 동작 피커 추가
- [x] **blob 손상 컬럼 영구 쓰기 잠금 해제 경로** — **T-175로 완료**(2026-09-29).
  `tryRecoverBlob`이 "손상 시점 fallback과 달라졌을 때만" 해제한다. 왕복 검증만으로는
  fallback(`[]`)과 정상값을 구별할 수 없다는 걸 테스트가 잡아내 출처 추적을 추가했다.
  같은 조사에서 `JSONEncoder` 키 순서의 **비결정성**을 발견해 `.sortedKeys`로 고정 (E-MAC-STORE-5012)
- [ ] **`saveContext` → `Bool` 반환** — 23개 호출부. 컴파일 오류로 누락 호출부 자동 발견.
  **검증 수단 없음** — chmod는 소유자에게 통하지 않고 SQLite 배타 락은 무한 대기를 유발
- [x] **저장 debounce** — **T-176으로 완료**(2026-09-29). `CoalescingScheduler`가
  `updateShortcutSteps`만 합친다. 명시적 뮤테이션(추가·삭제·이름)은 합치지 않는다 —
  합치면 "추제한 게 안 보인다"는 불안이 생긴다. 종료 시 `flushPendingSaves()`로 유실 방지
- [x] **`ConfigStore()` 인스턴스 테스트 0건 보강** — **T-169로 완료**(2026-09-29).
  `init`에 storeDirectory·defaults 주입 + 테스트 23건
- [ ] **단축키 프로필/빠른 전환**
- [x] Run Shortcut 호출 시 … 조회 단계 연결 — **T-181로 완료**(2026-09-29).
  조사 결과 엔진은 정상이었고 **설정 UI가 없었다**(`DefaultSettingsView`로 떨어짐) —
  사용자가 UUID를 직접 입력해야 했다. 전용 피커를 추가했다. `ThemedRoot`가
  `store`를 주입하지 않아 `@EnvironmentObject` 크래시가 날 뻔한 건을 함께 막았다
- [ ] Choose from Menu 단계 저장값(actionParameters) UI 연동 세부 다듬기 (Use Model 제외 — AI 미연동 확정)
- [~] **AI 3종 실제 FoundationModels 연동** — **2026-10-06 무효화.** 정직한 실패 스텁으로 유지하고 연동하지 않는다 (제품 방향: 신규 기능 동결)
- [x] **P1 순수 로직 11종** — **T-171로 완료**(2026-09-29). `text`·`combineText`·`splitText`·`trimWhitespace`·`replaceText`·`regex`·`matchText`·`count`·`formatNumber`·`getClipboard`·`setClipboard` 11종 구현 + 전용 설정 UI + 테스트 40건
- [~] 오프라인/큐 — **비해당.** 로컬 앱이다
- [ ] macOS 14 런타임 실기 검증 (v0.3.2로 SwiftUI 빈 윈도우 근본 제거, macOS 26에서 검증 완료) — 배포 타깃 14 컴파일만 보장

## 2026-10-05 — 사용자 요청 대응 (⌘⌥L 이관·자동화 핫키·에디터 크래시)

- [x] **구 바인딩 `다운로드 ⌘⌥L` → `파인더 - 다운로드` 동작으로 이관** (2026-10-05).
  바인딩 삭제 + 콤보 `37:2304`·`file` 단계(`/Users/lee/Downloads`) 설정. 사용자 DB 직접 수정
  (앱 종료 상태·백업 후). 콤보와 자동화는 독립 필드라 트리거 삭제만으로 핫키가 안 없어진다
- [x] **자동화 카드에 실행 단축키 관리 추가** (2026-10-05, `AutomationBrowserView.swift`).
  콤보 표시 + 지정/변경(`HotKeyRecorderView`) + 해제 + 동작 삭제(콤보·자동화 함께 해제).
  자동화 화면에서 핫키 고아가 생기지 않는다
- [x] **`stepBinding` stale index 크래시 수정** (2026-10-05, `ShortcutEditorView.swift:327`).
  02:20 리포트 `EXC_BREAKPOINT` — 설정 창 열린 채 단계 삭제·이동 후 텍스트 편집 종료 시
  Array OOB trap. 인덱스 캡처 제거 → 매번 id 재조회, 소실 시 읽기 스냅샷·쓰기 무시

## v0.29 — MenuDart 확장 6종 (2026-10-06, PLAN_v0.29)

- [x] M-02 Option 대체항목 중복 제거 — AX 실측 결과 마커 없음 → "직전 형제+같은 키+Option만 추가" 휴리스틱. HUD 표시만 적용(할당 UI 원본 유지). `MenuAlternateDedupTests` 9건
- [x] M-05 클릭 무반응 토스트 — `runMenuItem` 실패 시 `MenuActionResult.description` 토스트. `MenuHUDFeedbackTests` 3건
- [x] M-04 시스템 단축키 충돌 검사 — symbolic hotkeys 읽기 + 레코더 3지선다(경고→저장 강행/다른 키/취소). `SystemHotkeyInspectorTests` 11건 + i18n 2키
- [x] M-01 포인터 옆 팝업 + breadcrumb — `placeMenuHUD` 앵커 배치(플로팅 전용) + 양쪽 HUD 드릴인/← 복귀. `MenuHUDAnchorTests` 8건
- [x] M-03 게이트 PASS + 서비스 + 그리드 UI (2026-10-06) — MenuBarAgent AXGroup 아래 시스템 아이콘 + 앱별 extras 확인. `MenuBarIconEnumerator`(열거/AXPress/포인터 워프/앱아이콘 폴백) + `MenuBarIconsGridView`(키보드 이동/Space·Return/Esc) + `⌥⌘]` 예약 핫키 + 메뉴바 메뉴 진입점 + 설정(행당 개수·클릭 뒤바꿈) + 온보딩 6행. `MenuBarIconsGridTests` 10건 + i18n 15키. 성능 수정: 동기 전수 열거가 Safari WebContent AX IPC(개당 ~1.5초)에 메인 스레드 블로킹 → `enumerateAsync`(병렬) + 캐시 + 실행 시 예열. 2차: `.prohibited` 44개 스킵 + stale-while-revalidate(낡아도 즉시 표시 후 갱신) + 앱 실행/종료 시 무효화
- [x] M-06 온보딩 (A안 변형) — 첫 실행 2단계 가이드(권한+단축키 확인/수정, Settings와 동일 저장 경로). 닫으면 완료 기록. `OnboardingStateTests` 3건 + i18n 11키

## v0.30 — 설정 탭 개편 (2026-10-06)

- [x] 기능별 8탭 (일반/패널/명령 팔레트/클립보드/Instant Send/Menu HUD/메뉴바 아이콘/테마) + 탭별 도움말 카드(뭐고·언제·이렇게). 단축키 기록 시트 6→1 통합, `showNoShortcutItems` 토글 오버레이 헤더→HUD 탭 이관, 창 700x480. 죽은 키 15개 삭제 + 신규 33키(ko/en 953 일치). `SettingsTabsTests` 3건
- [x] 설정 GroupBox 레이아웃 + 직접 실행 (2026-10-06) — 그룹별 카드(GroupBox) 구분, 토글 라벨 좌·컨트롤 우·설명 들여쓰기. 단축키 행에 ▶ 직접 실행(slot.test 재사용). 신규 4키(ko/en 957 일치)

## v1.4.0 릴리스 (2026-10-06)

- [x] 제품 방향 문서화 (`STATUS.md` §2 — 신규 기능 동결, 버그+마찰만, 가벼움=기능)
- [x] README en/ko + 랜딩 en/ko 현행화 (그리드·HUD 드릴인·가이드·안전장치, AI 과장 삭제, 162종)
- [x] `release-notes/v1.4.0.md` + MARKETING_VERSION 1.4.0 + 커밋 `0eb144e` + 태그 푸시 → `release.yml`이 DMG+Release 생성, `pages.yml`이 랜딩 배포

## v1.4.1 릴리스 (2026-10-06)

- [x] 디버그 패널 릴리스 노출 수정 — 우클릭 메뉴 + 실패 토스트 탭을 `#if DEBUG` 게이트. Debug/Release 양쪽 컴파일 확인

## v0.32 — 터미널에서 열기 (2026-10-17, PLAN_v0.32)

- [x] **T-195 터미널에서 열기** — 카탈로그에 `openInTerminal` 신규. 파인더 선택(없으면 현재 창) 폴더를
  iTerm2/터미널에서 연다. 여는 방식 새 창/새 탭. **2026-10-17 사용자 실동작 확인 완료**(단축키는 사용자가 ⌥E로 변경).
  Finder 경로는 **AppleScript(Finder 자동화)** 로 읽는다 — **AX는 폐기**: 실측 결과 이 macOS의 Finder는
  창 `AXDocument`에 `kAXErrorNoValue(-25212)`, 행/셀에 `AXURL` 속성 자체가 없어 절대 경로가 안 나온다.
  저장 스키마 변경 없음(`actionParameters`의 `TerminalOpenConfig`). 상세: `docs/plans/PLAN_v0.32_open-in-terminal_macos.md`
  - [x] 코드·테스트·i18n 완료 (unit 573건 0실패 · 커밋 `aa8b127`/`b8d805e`)
  - [x] 사용자 저장소에 워크플로우 1건 직접 등록 (이름 `터미널에서 열기`, 단축키 ⌥⌃T, DB 백업 후 삽입)
  - [x] **AX 실패 원인 규명 → 경로 읽기를 AppleScript로 교체** (2026-10-17)
  - [x] **하드닝 런타임 자동화 엔타이틀먼트 추가** — T-194에서 "권한 부족"으로 진단했던 실패의 진짜 원인.
    `com.apple.security.automation.apple-events` 누락 시 프롬프트 없이 `-1743`으로 거부된다(tccd:
    `Policy disallows prompt`). 메뉴 클릭·AppleScript/JXA 액션·새 탭도 같은 원인으로 깨져 있었다.
    라이브 실측: `folder=/Users/lee/Documents/Files/Qwen2.5-32B` ✅
  - [x] **사용자 실동작 확인 완료 (2026-10-17)** — `docs/FUNCTIONAL_CHECKLIST.md` §8-13 중 3항목 실측
    (자동화 승인 · 선택 폴더 3건 · 선택 없이 현재 창 1건). 사용자가 단축키를 **⌥E**로 변경해 사용 중.
    남은 7항목(파일 선택→상위 폴더, 터미널 앱 변경, 새 탭, 권한 거부, 특수문자 경로, iTerm2 종료 상태,
    엔타이틀먼트 영향권 회귀)은 미확인 상태로 체크리스트에 남긴다.

---

## 차기 3차 계획 (v1.6~v1.8, 2026-11-09 — 1차 승인·진행 중)

> **2026-11-09 사용자 승인: 1차(T-210~T-212)만 진행.** 2·3차는 1차 결과·실기 확인 후 재승인.
> 영구 제외 확정: `videoDownloader`·`airDrop`·`clearRecents`·`bluetooth`.
> 설계·근거·제외 목록: `docs/plans/PLAN_v1.6_next-version-3phases_macos.md`
> 전제: 제품 방향 동결의 **범위 한정 예외**. 트랙패드 §8-14는 이 계획에서 제외(2026-11-09 사용자 결정).

- [x] **T-210** 1차 — 카탈로그 정직성 (1.5d) — **완료**
  - 시스템 프리셋으로 이미 실행 가능한 7종 승격: `screenshot`·`newNote`·`newQuickNote`·`wallpaper`·`wakeDisplay`·`moveToFront`·`darkMode` → `.implemented` + `SystemActionExecutor` 위임
  - 중복 정리: `takeScreenshot`(→`screenshot`), `clipText`(→`getClipboard`/`setClipboard`) 카탈로그 숨김. `drive`/`oneDrive` 표시 키 분리
  - 실행 경로: `ActionExecutor`가 승격 7종을 시스템 동작으로 실행, 배경화면·앱 전면으로는 `step.target` 파라미터 사용
  - 단계 설정 UI: `SystemPromotedActionSettingsView`(파일/앱 피커)
  - 결과: 구현 **52→59**, planned **99→92**(중복 숨김 제외 planned 노출 90 · 스텁 3 포함 UI "준비 중" 93). unit 614건 0실패(2 skip)
- [x] **T-211** 1차 — 순수 로직 액션 14종 (7d) — **완료**
  - Vision: `recognizeText`·`scanQRCode`·`recognizeAnimal` — 파일/클립보드 이미지, 경로 지정 시 클립보드 폴백 없음
  - 언어·수치·날짜: `detectLanguage`(NLLanguageRecognizer), `measurement`(길이·질량·온도·부피), `adjustDate`, `typeDateTime`
  - UI: `dialog`·`getConfirmation`(NSAlert, 테스트용 runner 주입), `quickLook`(QLPreviewPanel)
  - 프로세스·데이터·파일: `preventSleep`(IOPMAssertion 전원 어서션), `getDictionary`(JSON/plist·점 표기 중첩), `listActions`, `saveOutput`(덮어쓰기/덧붙이기)
  - 공통: `NextActionSettingsView` 설정 UI·en/ko 57키·`NextActionsTests` 37건
  - 결과: 구현 **59→73**, planned **92→78**(중복 숨김 제외 planned 노출 76 · 스텁 3 포함 UI "준비 중" 79). unit 651건 0실패(2 skip)
- [x] **T-212** 1차 — 검증·릴리스 **v1.6.0**(v0.33 포함) (1.5d) — **검증 완료, v1.7.0에 통합** (v1.6.0 태그 생략)
  - `release-notes/v1.6.0.md` 작성(v0.33 트랙패드 포함), `MARKETING_VERSION` 1.6.0 범프
  - unit **651건 0실패**(2 skip) · i18n **1299키 일치** · `xcodebuild clean build` 신규 코드 경고 0
  - **남은 것**: §8-14 트랙패드 실기 확인 → 사용자 승인 → 태그 `v1.6.0`
- [x] **T-213** 2차 — 파일 액션 7종(가져오기·이동·이름 변경·압축 해제·외부 저장소·파일 동작·첨부) + 확인/취소 안전장치 (3d) — **완료**
  - `getFiles`(재귀·숨김·확장자 필터) · `moveFiles` · `renameFiles`(`{name}`·`{index}`·`{date}`·`{ext}`, 확장자 보존, 배치 충돌 감지) · `extractArchive`(zip=`ditto`, tar 계열=`tar`)
  - `externalStorage`(외부 볼륨 목록/복사) · `fileActions`(copy/move/duplicate/trash/reveal) · `getAttachment`(Mail 선택 메시지 첨부 저장)
  - 데이터 변경은 `confirmBeforeChange` 기본 켜짐 — 확인/취소 경로를 주입 클로저로 테스트. 실패 사유 14종 구분(경로 없음·폴더 아님·충돌·권한·압축 형식 등)
  - 결과: 구현 **73→80**, planned **78→71**(스텁 3 포함 UI "준비 중" 79→74). unit **676건 0실패**(2 skip) · i18n **1360키 일치**
- [x] **T-214** 2차 — Apple 앱 1: Notes·Reminders·Calendar (3d) — **완료**
  - `createNote`(Notes 메모 생성) · `noteActions`(덧붙이기·열기·폴더 만들기) · `reminders`(추가·목록 이름) · `calendar`(일정 추가·캘린더 이름)
  - `osascript`에 **argv로 인자를 넘긴다** — 제목·본문의 따옴표·줄바꿈이 스크립트가 되지 않는다. Notes `body`는 HTML이므로 escape 후 `<br>`로 변환
  - 실패 사유 구분: 자동화 권한 거부(-1743)·메모/목록/캘린더 없음·잘못된 길이·스크립트 오류. 날짜는 로케일 의존 문자열 대신 **지금부터 분 오프셋**
  - 결과: 구현 **80→84**, planned **71→67**(스텁 3 포함 UI "준비 중" 74→70). unit **698건 0실패**(2 skip) · i18n **1399키 일치**
- [x] **T-215** 2차 — Apple 앱 2: Mail·Music·Podcasts·Photos (스파이크 1d + 5d) — **완료**
  - 스파이크: Mail·Music·Photos는 `sdef` 존재(Photos는 `media item`·`export`·`spotlight`·`album` 지원). **Podcasts는 `sdef` 없음(-192)** → URL scheme만 지원
  - Mail: `mail`·`setMailBody`·`setMailRecipients`·`emailData` — 기본은 **초안 열기**, `sendImmediately`일 때만 발송. 주소 검증·첨부·이전 출력 첨부
  - Music: `playMusic`(곡/아티스트 검색·재생목록). Podcasts: `podcasts`(앱 열기)·`playPodcast`(URL만, 검색어는 정직한 실패)
  - Photos: `photos`(최근 목록)·`getLastPhoto`(원본 내보내기 → 파일 경로)·`viewPhotos`·`randomPhoto`·`album`(만들기/목록)
  - 결과: 구현 **84→96**, planned **67→55**(스텁 3 포함 UI "준비 중" 70→58). unit **721건 0실패**(2 skip) · i18n **1441키 일치**
- [x] **T-216** 2차 — 문서 앱: Pages·Numbers·TextEdit (2d) — **완료**
  - `newDocument`·`viewDocument`·`editDocument`·`setParagraphStyle`
  - TextEdit은 문서 생성·열기·본문 편집(덧붙이기/바꾸기)·글꼴/크기 지정까지 지원. Pages·Numbers는 표준 `open`/`make new document`만 사용
  - 이 기기에 Pages·Numbers 미설치(`sdef` -43) → **설치 여부를 먼저 확인**하고 "앱 미설치" 사유를 표시. 열기 전에 파일 존재도 확인
  - 본문 편집·글꼴은 TextEdit 전용(`unsupportedApp`)으로 정직하게 제한. 열린 문서가 없으면 `APEX_NO_DOCUMENT` → `noOpenDocument`
  - 결과: 구현 **96→100**, planned **55→51**(스텁 3 포함 UI "준비 중" 58→54). unit **742건 0실패**(2 skip) · i18n **1467키 일치**
- [x] **T-217** 2차 — 자동화 트리거 4종: 파일·외장 드라이브·디스플레이·앱 (3d) — **완료**
  - `file`: 부모 폴더를 FSEvents로 감시하고 대상 경로와 일치하는 이벤트만 발동(경로 `~` 확장·표준화)
  - `externalDrive`: `NSWorkspace.didMount/didUnmountNotification` — 드라이브 이름 필터, 연결/분리 선택
  - `display`: `NSApplication.didChangeScreenParametersNotification` — 화면 수 변화로 연결/분리 판정(해상도 변경은 무시)
  - `app`: `NSWorkspace.didLaunch/didTerminate/didActivate/didDeactivateApplicationNotification` — 번들 ID 필터
  - `AutomationSettingsView`에 카테고리·생성 버튼·경로/드라이브/번들 ID/이벤트 편집 추가. 옵저버·스트림은 재구축 시 함께 해제
  - 결과: 지원 트리거 **4→8종**, unit **755건 0실패**(2 skip) · i18n **1477키 일치**
- [x] **T-218** 2차 — 검증·릴리스 **v1.7.0** (1.5d) — **완료 (`v1.7.0` 태그 push 완료)**
  - `FUNCTIONAL_CHECKLIST.md`에 §8-15(v1.7 액션 20항목)·§8-16(트리거 7항목) 추가 — 사용자 실기 확인 대기
  - `release-notes/v1.7.0.md` 작성(v1.5.0 이후 전체), `v1.6.0.md`에 "배포되지 않음" 명시. `MARKETING_VERSION` 1.7.0
  - 검증: 버전 가드 1.7.0 통과, unit **755건 0실패**(2 skip), i18n **1477키 일치**
  - **태그 `v1.7.0` 생성·push 완료** — v1.6.0은 배포하지 않고 통합
- [x] **T-219** 3차 — 시스템 액션 6종 — **완료** (`9f6fd1b`)
  - 구현 2종: `network`(networksetup Wi-Fi 상태/켜기/끄기) · `focusMode`(사용자 Shortcuts 단축어 실행)
  - 영구 제외 4종 확정(2026-11-09): `clearRecents` · `airDrop` · `bluetooth` · `videoDownloader` — `isCatalogHidden`으로 카탈로그에서 숨김(구현 상태는 planned 유지)
  - 검증: unit **772건 0실패**(2 skip), i18n **1493키 일치**
- [x] **T-220** 3차 — 미디어 편집·캡처 7종 — **완료** (`9a782fd`)
  - 구현: `rotateImage` · `cropImage`(CoreImage, 원본 보존·파생 파일) · `trimVideo`(`/usr/bin/avconvert`) · `camera`(AVFoundation + `NSCameraUsageDescription`) · `setVolumeMedia` · `moveMedia`(확인 후 이동) · `musicAndVideo`(AppleScript)
  - `slideshow`·`bookmark`는 공개 API 부재로 planned 유지, `takeScreenshot`은 `screenshot`과 중복이라 숨김 유지
  - 검증: unit **795건 0실패**(2 skip), i18n **1539키 일치**
- [x] **T-221** 3차 — 콘텐츠·위치·웹 8종 — **완료** (`d1f796f`)
  - 구현: `message`(Messages AppleScript, 기본 확인 후 발송) · `email`(Mail 초안 재사용) · `map`·`transportation`(`maps.apple.com` URL scheme) · `webContent`(URLSession + 로컬 HTML 파싱) · `webIntegration`(fetch/URL 인코딩·디코딩) · `presentation`(Keynote) · `createShortcutIcon`(1024×1024 PNG)
  - `documentsAndFiles`·`devicesAndSheet`는 공개 경로 부재로 planned 유지
  - 검증: unit **818건 0실패**(2 skip), i18n **1585키 일치**
- [x] **T-222** 3차 — App Intents·자동화 카탈로그 7종 — **완료** (`c49b534`)
  - 구현: `findApp`(설치 앱 이름·번들ID 검색) · `appIntent`(Shortcuts 단축어 실행, 입력은 임시 파일) · `appAction`(앱 URL scheme 열기) · `automation`·`findAutomation`(ApexKey 트리거 목록) · `automationRun`(이름으로 단축어 실행) · `trigger`(트리거 일치 확인 후 즉시 실행)
  - App Intent를 직접 호출하는 공개 런타임 API가 없어 Shortcuts 단축어 경유로 한계를 문서화
  - 검증: unit **837건 0실패**(2 skip), i18n **1610키 일치**
- [x] **T-223** 3차 — 플랫폼 백로그 — **완료**(1건 구현 / 3건 대기)
  - `{이름}` 사용자 변수 토큰 구현(VariableResolver·ExecutionContext·ExecutionEngine). 특수 변수 우선, 숨김 제외, 중첩 실행 후 이름 표 복원
  - macOS 14 실기·Developer ID 서명·`error_message_ko.json`은 사용자·환경 대기 — 절차·완료 기준을 `docs/plans/BACKLOG_v1.8_platform_macos.md`에 기록
  - 검증: unit **848건 0실패**(2 skip)
- [x] **T-224** 3차 — 검증·릴리스 **v1.8.0** (2d) — **완료 (PR #22 머지·`v1.8.0` 태그 push)**
  - `release-notes/v1.8.0.md` 작성(v1.5.0 이후 전체 + v1.8 신규 24종·`{이름}` 토큰·영구 제외)
  - `FUNCTIONAL_CHECKLIST.md` §8-17(v1.8 액션 25항목)·§8-18(변수 토큰 5항목) 추가, §9 한계표 갱신
  - `STATUS.md` 수치·미해결 표 갱신, 이 PLAN에 §9 3차 완료 기록
  - 검증: unit **848건 0실패**(2 skip), i18n **1610키 일치**, 카탈로그 구현 **124/154**
  - **`MARKETING_VERSION` 1.8.0 범프·버전 가드 통과** — **PR #22 머지·`v1.8.0` 태그 push 완료**

## v1.9.0 — 트랙패드 v2 + 밝기 (2026-11-19, PLAN_v1.9.0)

- [x] **R-20261119-02 트랙패드 v2 재설계** — 완료 (사용자 실기 확인 · PR #26)
  - 기본 규칙을 OS 미점유 입력으로: 1손가락·오른쪽 에지·연속 매핑(감도 1.5·띠 7%·임계 1.5%)
  - 수정자(⌃⌥⌘) 정확 일치 레이어, 무수정자 규칙과 배타
  - 절대값 볼륨(경계 클램프)·1/16 햅틱·커서 고정·이동 시작 즉시 스크롤 억제
  - `MTBridge` count 0 프레임 버그 수정, 자동 시드 제거·빈 상태 "권장 설정 불러오기"
  - 검증: unit **883건 0실패**(3 skip) · 게이트 3종 · 클린 빌드 신규 경고 0
- [x] **밝기 대상** — 완료 (`SliderTarget.brightness` 스텁 승격)
  - 공개 IOKit 실패(macOS 27.2.1) → `DisplayServices` dlopen 격리, 실패 시 밝기만 비활성
  - HUD 해 아이콘·%·방향 힌트, en/ko **1637키 일치**

## v1.8.1 — 시스템 볼륨 HUD (2026-11-15, PLAN_v1.8.1_volume-hud)

- [x] **T-225 시스템 볼륨·음소거 HUD** (0.5d) — **완료 (2026-11-15 사용자 실동작 확인 · PR #23 머지 `3bc40d8`)**
  - 원인: 볼륨 액션이 CoreAudio로 값을 직접 바꿔 시스템 HUD(미디어 키 반응)를 건너뛴다
  - 변경: `SystemMediaKey`(NX_SYSDEFINED 주입) 신규 + `SystemActionExecutor` 볼륨/음소거를 미디어 키 우선으로.
    주입 실패 시 CoreAudio/AppleScript 폴백. mute는 실제 음소거 플래그(볼륨 보존)
  - 실측(2026-11-15, macOS 27.2.1): CoreAudio → HUD 없음 / 미디어 키 → 1/16 스텝 + `MenuBarAgent` HUD
  - 검증: `SystemMediaKeyTests` + unit + 사용자 단축키 실동작(시스템 HUD)

**예상**: 1차 9~10일 → 구현 약 73/154 · 2차 16~18일 → 약 93 · 3차 20일 → 약 115.
**실제**: 1차 73 · 2차 100 · 3차 **124 / 154** (계획 115 초과).

---

## v0.33 — 트랙패드 제스처 (구현 완료, 2026-11-08)

> **구현 완료.** 위 "현재 미해결 7건" 집계에는 포함하지 않는다.
> 근거: `docs/plans/SPIKE_v0.33_trackpad.md` (실측 7항목 통과) · 설계: `docs/plans/PLAN_v0.33_trackpad-gestures.md`
> 승인: 2026-11-08 사용자 — **모듈형 포함 / 새 권한 없음 / 기본 꺼짐 / v0.33 완료 시 동결 예외 종료**
> 빌드: `xcodebuild build` 성공 · 전체 609건 0실패 · 경계 가드 통과

- [x] **T-196** 스파이크 재현 + 터치 fixture 채집 (0.5d)
  - SPIKE 문서 7항목 그대로 재현. **실기 원본 프레임은 보관하지 않았고**, 리플레이 fixture는
    같은 모양으로 합성했다(`TrackpadReplayTests`). 실기 채집본이 생기면 같은 JSON 형식으로 교체.
- [x] **T-197** `Trackpad/` 뼈대: 소스·프레임·실패 격리 (1d) — `MTBridge`가 `dlopen` 실패·레이아웃 불일치 시 기능만 끔
- [x] **T-198** `EdgeZone` + `GestureRecognizer` 상태머신 (2d) — `EdgeSliderRecognizer`(활성/쿨다운/반전/엄지) + 탭·스와이프
- [x] **T-199** `ScrollSuppressor` — 이벤트 탭 수명주기·타임아웃 복구 (1d) — 전용 스레드, 3회 타임아웃 시 억제 포기
- [x] **T-200** `SystemVolume` — CoreAudio 증분 제어 + `SystemActionType.volumeUp/volumeDown` (0.75d)
- [x] **T-201** `GestureRouter` → `ExecutionEngine` 연결 — 워크플로우·단축키·메뉴 명령·시스템 액션 (1.25d)
- [x] **T-202** `GestureConfig` + `ConfigStore` 저장 (0.5d) — UserDefaults JSON(스키마 무변경), 첫 실행 기본 규칙 1개
- [x] **T-203** 트랙패드 스테이션 UI — 미리보기·목록·권한 카드 (2d)
- [x] **T-203b** 슬라이더·제스처 편집 시트 — 상세 옵션 (1.5d) — 메뉴 항목 실행·시스템 액션 파라미터 포함
- [x] **T-204** 라이브 미리보기 (1d) — 30Hz 스로틀, 최신 프레임만 처리(코얼레싱)
- [x] **T-205** 볼륨 HUD (0.5d) — 하단 중앙 비활성 패널, 0.8초 후 페이드
- [x] **T-206** `scripts/check-trackpad-boundary.py` + 빌드 게이트 연결 (0.5d) — `build_and_run.sh` 0/6c
- [x] **T-207** fixture 리플레이 + 단위 테스트 (1d) — 인식기 18개 + 리플레이 2개 + 처리량 1개 + 저장 8개
- [x] **T-208** 성능 예산 측정 + 문서화 (0.5d) — 10,000프레임 < 1초(실측 ~0.02초), 프레임당 수 µs
- [x] **T-209** 실기 피드백 반영 (0.5d, 2026-11-08) — ① y축 방향 확정(아래=0·위=1, Jitouch 판정과 일치) 후 슬라이더·스와이프·에지 띠·팜 리젝트·미리보기 교정 ② 두 손가락 에지 인식을 **평균 위치** 기준으로(간격 10% 허용) ③ 체감 완화(1스텝 14%·프레임당 1스텝·쿨다운 120ms·임계 7%) + HUD ▲/▼·방향 문구 ④ 시드 기본값 한 번 보정(`pref.trackpad.tuningVersion`)

> 합계 약 14일. 사이드바 배치: `도구` 섹션의 **워크플로우 아래·자동화 위** (2026-11-08 사용자 결정).

**사용자 확인 대기**: `FUNCTIONAL_CHECKLIST.md` §8-21 11항목(A4·A5·A7 미확인). §8-14(v0.33)는 v1.9.0에서 대체됐다.
**P1(v0.34)**: 회전 다이얼·TipTap·앱별 프로필·프리셋 (밝기는 v1.9.0에서 완료)
**영구 제외**: Magic Mouse, 키보드 리매핑 확대, 그리기 제스처, 제스처 통계, App Store
