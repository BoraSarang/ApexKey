import XCTest
@testable import ApexKey

/// T-217 자동화 트리거 4종 — 파일·외장 드라이브·디스플레이·앱 검증.
///
/// 실제 볼륨 연결·화면 분리·앱 실행 없이, 알림 이름 매핑과 화면 수 변화 판정 같은
/// 순수 로직을 검사한다. 감시자 등록 자체는 시스템 이벤트가 필요하므로 실기 확인 항목이다.
final class AutomationTriggersTests: XCTestCase {

    // MARK: - 지원 플래그

    func testT217TriggersAreWatcherSupported() {
        let supported: [AutomationTrigger] = [
            .file(FileTrigger(filePath: "/tmp/a.txt")),
            .externalDrive(ExternalDriveTrigger()),
            .display(DisplayTrigger()),
            .app(AppTrigger(bundleID: "com.apple.Safari")),
            .screenLock(ScreenLockTrigger()),
            .sleepWake(SleepWakeTrigger()),
            .loginLogout(LoginLogoutTrigger()),
        ]
        for trigger in supported {
            XCTAssertTrue(trigger.isWatcherSupported, trigger.displayName)
            XCTAssertTrue(trigger.runsInBackground, trigger.displayName)
        }
    }

    func testStillUnsupportedTriggers() {
        let unsupported: [AutomationTrigger] = [
            .wifi(WiFiTrigger()),
            .bluetooth(BluetoothTrigger()),
            .focus(FocusTrigger()),
            .stageManager(StageManagerTrigger()),
        ]
        for trigger in unsupported {
            XCTAssertFalse(trigger.isWatcherSupported, trigger.displayName)
        }
    }

    // MARK: - 트리거 선택지

    /// "새 트리거"에서 고를 수 있는 종류는 전부 감시자가 있어야 한다.
    /// 로그인/로그아웃은 발동 보장이 없어 제외(사용자 결정), 같은 종류는 여러 규칙으로 만들 수 있다.
    func testTriggerKindsAreWatcherSupportedAndExcludeLoginLogout() {
        XCTAssertEqual(TriggerKind.allCases.count, 10)
        XCTAssertFalse(TriggerKind.allCases.contains { $0.rawValue == "loginLogout" })

        for kind in TriggerKind.allCases {
            let trigger = kind.makeTrigger()
            XCTAssertTrue(trigger.isWatcherSupported, kind.rawValue)
            XCTAssertFalse(kind.displayName.isEmpty, kind.rawValue)
            XCTAssertFalse(kind.detail.isEmpty, kind.rawValue)
        }
    }

    // MARK: - 파일 경로

    func testParentDirectoryOfFile() {
        XCTAssertEqual(AutomationManager.parentDirectory(of: "/tmp/a.txt"), "/tmp")
        XCTAssertEqual(AutomationManager.parentDirectory(of: "/tmp/dir/a.txt"), "/tmp/dir")
        XCTAssertNil(AutomationManager.parentDirectory(of: "   "))
    }

    func testNormalizedPathExpandsTilde() {
        XCTAssertEqual(
            AutomationManager.normalizedPath("~/note.txt"),
            URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("note.txt").path
        )
        XCTAssertEqual(AutomationManager.normalizedPath("  /tmp//a/../b.txt "), "/tmp/b.txt")
        XCTAssertEqual(AutomationManager.normalizedPath(""), "")
    }

    // MARK: - 디스플레이

    func testDisplayEventTypesFromScreenCount() {
        XCTAssertEqual(
            AutomationManager.displayEventTypes(previousCount: 1, currentCount: 2),
            [.connected]
        )
        XCTAssertEqual(
            AutomationManager.displayEventTypes(previousCount: 2, currentCount: 1),
            [.disconnected]
        )
    }

    func testDisplayEventTypesIgnoreResolutionOnlyChange() {
        XCTAssertTrue(
            AutomationManager.displayEventTypes(previousCount: 2, currentCount: 2).isEmpty
        )
    }

    // MARK: - 외장 드라이브

    func testDriveEventNotificationMapping() {
        XCTAssertEqual(
            AutomationManager.driveEventType(forNotification: NSWorkspace.didMountNotification),
            .mounted
        )
        XCTAssertEqual(
            AutomationManager.driveEventType(forNotification: NSWorkspace.didUnmountNotification),
            .unmounted
        )
        XCTAssertNil(
            AutomationManager.driveEventType(forNotification: NSWorkspace.didLaunchApplicationNotification)
        )
    }

    func testDriveTriggerEventSummary() {
        let trigger = ExternalDriveTrigger(eventTypes: [.mounted, .unmounted])
        let parts = Set(trigger.eventTypes.displaySummary.components(separatedBy: ", "))
        XCTAssertEqual(
            parts,
            Set([DriveEventType.mounted.displayName, DriveEventType.unmounted.displayName])
        )
    }

    // MARK: - 앱

    func testAppEventNotificationMapping() {
        XCTAssertEqual(
            AutomationManager.appEventType(forNotification: NSWorkspace.didLaunchApplicationNotification),
            .launched
        )
        XCTAssertEqual(
            AutomationManager.appEventType(forNotification: NSWorkspace.didTerminateApplicationNotification),
            .terminated
        )
        XCTAssertEqual(
            AutomationManager.appEventType(forNotification: NSWorkspace.didActivateApplicationNotification),
            .activated
        )
        XCTAssertEqual(
            AutomationManager.appEventType(forNotification: NSWorkspace.didDeactivateApplicationNotification),
            .deactivated
        )
        XCTAssertNil(
            AutomationManager.appEventType(forNotification: NSWorkspace.didMountNotification)
        )
    }

    // MARK: - 이벤트 데이터

    func testFileEventPayload() {
        let id = UUID()
        let url = URL(fileURLWithPath: "/tmp/a.txt")
        let event = TriggerEventData.fileEvent(triggerID: id, fileURL: url)
        XCTAssertEqual(event.triggerType, "file")
        XCTAssertEqual(event.triggerID, id)
        XCTAssertEqual(event.data["file"], .file(url))
        XCTAssertEqual(event.data["filePath"], .text("/tmp/a.txt"))
    }

    func testDriveEventPayload() {
        let id = UUID()
        let event = TriggerEventData.driveEvent(
            triggerID: id,
            eventType: .mounted,
            driveName: "Backup",
            mountPoint: "/Volumes/Backup"
        )
        XCTAssertEqual(event.triggerType, "externalDrive")
        XCTAssertEqual(event.data["eventType"], .text("mounted"))
        XCTAssertEqual(event.data["driveName"], .text("Backup"))
        XCTAssertEqual(event.data["mountPoint"], .text("/Volumes/Backup"))
    }

    func testDisplayEventPayload() {
        let id = UUID()
        let event = TriggerEventData.displayEvent(
            triggerID: id,
            eventType: .connected,
            screenCount: 2
        )
        XCTAssertEqual(event.triggerType, "display")
        XCTAssertEqual(event.data["eventType"], .text("connected"))
        XCTAssertEqual(event.data["screenCount"], .number(2))
    }

    func testAppEventPayload() {
        let id = UUID()
        let event = TriggerEventData.appEvent(
            triggerID: id,
            eventType: .launched,
            bundleID: "com.apple.Safari"
        )
        XCTAssertEqual(event.triggerType, "app")
        XCTAssertEqual(event.data["eventType"], .text("launched"))
        XCTAssertEqual(event.data["bundleID"], .text("com.apple.Safari"))
    }

    // MARK: - 세션 트리거 (화면 잠금/잠자기/로그인)

    func testScreenLockNotificationMapping() {
        XCTAssertEqual(
            AutomationManager.screenLockEventType(
                forNotification: Notification.Name("com.apple.screenIsLocked")
            ),
            .locked
        )
        XCTAssertEqual(
            AutomationManager.screenLockEventType(
                forNotification: Notification.Name("com.apple.screenIsUnlocked")
            ),
            .unlocked
        )
        XCTAssertNil(
            AutomationManager.screenLockEventType(
                forNotification: NSWorkspace.didWakeNotification
            )
        )
    }

    func testScreenLockEventPayload() {
        let id = UUID()
        let event = TriggerEventData.screenLockEvent(triggerID: id, eventType: .unlocked)
        XCTAssertEqual(event.triggerType, "screenLock")
        XCTAssertEqual(event.data["eventType"], .text("unlocked"))
    }

    func testSleepWakeEventPayload() {
        let id = UUID()
        let event = TriggerEventData.sleepWakeEvent(triggerID: id, eventType: .wake)
        XCTAssertEqual(event.triggerType, "sleepWake")
        XCTAssertEqual(event.data["eventType"], .text("wake"))
    }

    func testLoginLogoutEventPayload() {
        let id = UUID()
        let event = TriggerEventData.loginLogoutEvent(triggerID: id, eventType: .logout)
        XCTAssertEqual(event.triggerType, "loginLogout")
        XCTAssertEqual(event.data["eventType"], .text("logout"))
    }
}
