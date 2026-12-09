import Foundation

/// "새 트리거"에서 고를 수 있는 사건 종류.
///
/// 로그인/로그아웃은 발동 보장이 없어 선택지에서 제외한다(사용자 결정).
/// 와이파이·블루투스·집중 모드·스테이지 매니저는 감시자가 없어 노출하지 않는다.
/// 같은 종류를 여러 규칙으로 만들 수 있으므로, 이 타입은 "생성 기본값"만 담당한다.
enum TriggerKind: String, CaseIterable, Identifiable {
    case time
    case folder
    case file
    case externalDrive
    case display
    case app
    case screenLock
    case sleepWake
    case battery
    case charger

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .time: return "ui.automation.time".localized
        case .folder: return "ui.automation.folder".localized
        case .file: return "ui.automation.file".localized
        case .externalDrive: return "ui.automation.external_drive".localized
        case .display: return "ui.automation.display".localized
        case .app: return "ui.automation.app".localized
        case .screenLock: return "ui.automation.screen_lock".localized
        case .sleepWake: return "ui.automation.sleep_wake".localized
        case .battery: return "ui.automation.battery".localized
        case .charger: return "ui.automation.charger".localized
        }
    }

    var systemImage: String {
        switch self {
        case .time: return "clock"
        case .folder: return "folder"
        case .file: return "doc.badge.gearshape"
        case .externalDrive: return "externaldrive"
        case .display: return "display"
        case .app: return "app.badge"
        case .screenLock: return "lock.fill"
        case .sleepWake: return "moon.zzz.fill"
        case .battery: return "battery.100"
        case .charger: return "bolt.fill"
        }
    }

    /// 목록에서 종류를 고를 때 보여주는 한 줄 설명.
    var detail: String {
        switch self {
        case .time: return "ui.trigger.kind.time_detail".localized
        case .folder: return "ui.trigger.kind.folder_detail".localized
        case .file: return "ui.trigger.kind.file_detail".localized
        case .externalDrive: return "ui.trigger.kind.drive_detail".localized
        case .display: return "ui.trigger.kind.display_detail".localized
        case .app: return "ui.trigger.kind.app_detail".localized
        case .screenLock: return "ui.trigger.kind.screen_lock_detail".localized
        case .sleepWake: return "ui.trigger.kind.sleep_wake_detail".localized
        case .battery: return "ui.trigger.kind.battery_detail".localized
        case .charger: return "ui.trigger.kind.charger_detail".localized
        }
    }

    /// 새 규칙의 기본 사건. 옵션 화면에서 세부 값을 바꾼다.
    func makeTrigger() -> AutomationTrigger {
        switch self {
        case .time:
            return .timeOfDay(TimeOfDayTrigger(
                time: DateComponents(hour: 9, minute: 0),
                repeatRule: .daily
            ))
        case .folder:
            return .folder(FolderTrigger(folderPath: ""))
        case .file:
            return .file(FileTrigger(filePath: ""))
        case .externalDrive:
            return .externalDrive(ExternalDriveTrigger())
        case .display:
            return .display(DisplayTrigger())
        case .app:
            return .app(AppTrigger(bundleID: ""))
        case .screenLock:
            return .screenLock(ScreenLockTrigger())
        case .sleepWake:
            return .sleepWake(SleepWakeTrigger())
        case .battery:
            return .battery(BatteryTrigger(condition: .fallsBelow, threshold: 0.2))
        case .charger:
            return .charger(ChargerTrigger(eventTypes: [.connected]))
        }
    }
}
