import AppKit
import SwiftUI

/// 트리거 규칙 편집 시트 — `사건 선택 → 옵션 → 워크플로우 선택` 3단계.
///
/// 새 규칙은 사건부터 고르고, 기존 규칙은 옵션 단계부터 연다.
/// v1에서는 동작을 직접 추가하지 않는다. 동작은 대상 워크플로우가 소유한다.
struct AutomationSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme
    @EnvironmentObject private var store: ConfigStore

    private enum Step: Int, Comparable {
        case kind
        case options
        case workflow

        static func < (lhs: Step, rhs: Step) -> Bool { lhs.rawValue < rhs.rawValue }
    }

    @State private var step: Step
    @State private var draft: TriggerRule
    private let isEditing: Bool

    init(rule: TriggerRule? = nil) {
        if let rule {
            _draft = State(initialValue: rule)
            _step = State(initialValue: .options)
            isEditing = true
        } else {
            _draft = State(initialValue: TriggerRule(event: TriggerKind.time.makeTrigger()))
            _step = State(initialValue: .kind)
            isEditing = false
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    stepIndicator
                    switch step {
                    case .kind:
                        kindStep
                    case .options:
                        optionsStep
                    case .workflow:
                        workflowStep
                    }
                }
                .padding(16)
            }
            Divider()
            footer
        }
        .frame(width: 480, height: 560)
        .background(theme.primaryBackground)
    }

    // MARK: - 헤더/단계 표시

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "bolt.badge.clock")
                .foregroundColor(theme.accentColor)
            VStack(alignment: .leading, spacing: 2) {
                Text(isEditing ? "ui.trigger.edit_title".localized : "ui.trigger.new_title".localized)
                    .font(.headline)
                Text(stepSubtitle)
                    .font(.caption)
                    .foregroundColor(theme.secondaryText)
            }
            Spacer()
            Button("ui.cancel".localized) { dismiss() }
                .controlSize(.small)
        }
        .padding(16)
    }

    private var stepSubtitle: String {
        switch step {
        case .kind: return "ui.trigger.kind_prompt".localized
        case .options: return "ui.trigger.options_prompt".localized
        case .workflow: return "ui.trigger.workflow_prompt".localized
        }
    }

    private var stepIndicator: some View {
        HStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { index in
                Capsule()
                    .fill(index <= step.rawValue ? theme.accentColor : theme.secondaryText.opacity(0.25))
                    .frame(height: 3)
            }
        }
    }

    // MARK: - 1단계: 사건 종류

    private var kindStep: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(TriggerKind.allCases) { kind in
                Button {
                    draft.event = kind.makeTrigger()
                    step = .options
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: kind.systemImage)
                            .frame(width: 20)
                            .foregroundColor(theme.accentColor)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(kind.displayName)
                                .font(.callout)
                                .fontWeight(.medium)
                                .foregroundColor(theme.primaryText)
                            Text(kind.detail)
                                .font(.caption2)
                                .foregroundColor(theme.secondaryText)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.inputBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - 2단계: 옵션

    private var optionsStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color(for: draft.event).opacity(0.15))
                        .frame(width: 36, height: 36)
                    Image(systemName: draft.event.systemImage)
                        .foregroundColor(color(for: draft.event))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(draft.event.displayName)
                        .font(.callout)
                        .fontWeight(.medium)
                    Text(draft.event.category.displayName)
                        .font(.caption2)
                        .foregroundColor(theme.secondaryText)
                }
                Spacer()
                if !isEditing {
                    Button("ui.trigger.back".localized) { step = .kind }
                        .controlSize(.small)
                }
            }

            optionsEditor
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.inputBackground)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    /// 사건별 옵션 편집. 감시자가 없는 사건은 여기까지 오지 않는다.
    @ViewBuilder
    private var optionsEditor: some View {
        switch draft.event {
        case .timeOfDay(let value):
            VStack(alignment: .leading, spacing: 10) {
                DatePicker(
                    "ui.trigger.time_of_day".localized,
                    selection: Binding(
                        get: { Self.date(from: value.time) },
                        set: { newDate in
                            let comps = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                            updateEvent { updated in
                                if case .timeOfDay(var time) = updated {
                                    time.time = comps
                                    updated = .timeOfDay(time)
                                }
                            }
                        }
                    ),
                    displayedComponents: .hourAndMinute
                )
                .datePickerStyle(.field)

                Picker("repeat.rule".localized, selection: Binding(
                    get: { value.repeatRule },
                    set: { newValue in
                        updateEvent { updated in
                            guard case .timeOfDay(var time) = updated else { return }
                            time.repeatRule = newValue
                            if newValue == .weekly, time.weeklyWeekday == nil {
                                time.weeklyWeekday = Calendar.current.component(.weekday, from: Date())
                            }
                            if newValue == .monthly, time.monthlyDay == nil {
                                time.monthlyDay = Calendar.current.component(.day, from: Date())
                            }
                            if newValue == .custom, time.customWeekdays?.isEmpty != false {
                                time.customWeekdays = [Calendar.current.component(.weekday, from: Date())]
                            }
                            updated = .timeOfDay(time)
                        }
                    }
                )) {
                    ForEach(RepeatRule.allCases) { rule in
                        Text(rule.displayName).tag(rule)
                    }
                }
                .pickerStyle(.menu)
                .controlSize(.small)

                switch value.repeatRule {
                case .weekly:
                    Picker("ui.automation.weekday".localized, selection: Binding(
                        get: { value.weeklyWeekday ?? Calendar.current.component(.weekday, from: Date()) },
                        set: { day in
                            updateEvent { updated in
                                guard case .timeOfDay(var time) = updated else { return }
                                time.weeklyWeekday = day
                                updated = .timeOfDay(time)
                            }
                        }
                    )) {
                        ForEach(1...7, id: \.self) { day in
                            Text(Calendar.current.weekdaySymbols[day - 1]).tag(day)
                        }
                    }
                    .pickerStyle(.segmented)
                case .monthly:
                    Stepper(
                        "ui.automation.month_day_fmt".localizedFormat(String(value.monthlyDay ?? 1)),
                        value: Binding(
                            get: { value.monthlyDay ?? 1 },
                            set: { day in
                                updateEvent { updated in
                                    guard case .timeOfDay(var time) = updated else { return }
                                    time.monthlyDay = day
                                    updated = .timeOfDay(time)
                                }
                            }
                        ),
                        in: 1...31
                    )
                    .font(.caption)
                case .custom:
                    HStack(spacing: 4) {
                        ForEach(1...7, id: \.self) { day in
                            let selected = value.customWeekdays?.contains(day) ?? false
                            Button {
                                updateEvent { updated in
                                    guard case .timeOfDay(var time) = updated else { return }
                                    var days = time.customWeekdays ?? []
                                    if selected { days.remove(day) } else { days.insert(day) }
                                    time.customWeekdays = days
                                    updated = .timeOfDay(time)
                                }
                            } label: {
                                Text(String(Calendar.current.weekdaySymbols[day - 1].prefix(1)))
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                            .tint(selected ? .accentColor : nil)
                        }
                    }
                default:
                    EmptyView()
                }
            }

        case .folder(let value):
            VStack(alignment: .leading, spacing: 8) {
                pathField(
                    title: "ui.automation.folder_path".localized,
                    value: value.folderPath,
                    isDirectory: true
                ) { newValue in
                    updateEvent { updated in
                        if case .folder(var folder) = updated {
                            folder.folderPath = newValue
                            updated = .folder(folder)
                        }
                    }
                }
                eventToggle(
                    "ui.trigger.subfolders".localized,
                    isOn: value.watchSubfolders
                ) { isOn in
                    updateEvent { updated in
                        if case .folder(var folder) = updated {
                            folder.watchSubfolders = isOn
                            updated = .folder(folder)
                        }
                    }
                }
            }

        case .file(let value):
            pathField(
                title: "ui.automation.file_path".localized,
                value: value.filePath,
                isDirectory: false
            ) { newValue in
                updateEvent { updated in
                    if case .file(var file) = updated {
                        file.filePath = newValue
                        updated = .file(file)
                    }
                }
            }

        case .externalDrive(let value):
            VStack(alignment: .leading, spacing: 8) {
                textField(
                    title: "ui.automation.drive_name".localized,
                    hint: "ui.automation.drive_name_hint".localized,
                    value: value.driveName ?? ""
                ) { newValue in
                    updateEvent { updated in
                        if case .externalDrive(var drive) = updated {
                            drive.driveName = newValue.isEmpty ? nil : newValue
                            updated = .externalDrive(drive)
                        }
                    }
                }
                HStack(spacing: 14) {
                    eventToggle("ui.trigger.connected".localized, isOn: value.eventTypes.contains(.mounted)) { isOn in
                        updateEventTypes(DriveEventType.mounted, isOn: isOn)
                    }
                    eventToggle("ui.trigger.disconnected".localized, isOn: value.eventTypes.contains(.unmounted)) { isOn in
                        updateEventTypes(DriveEventType.unmounted, isOn: isOn)
                    }
                }
            }

        case .display(let value):
            HStack(spacing: 14) {
                eventToggle("ui.trigger.connected".localized, isOn: value.eventTypes.contains(.connected)) { isOn in
                    updateEventTypes(DisplayEventType.connected, isOn: isOn)
                }
                eventToggle("ui.trigger.disconnected".localized, isOn: value.eventTypes.contains(.disconnected)) { isOn in
                    updateEventTypes(DisplayEventType.disconnected, isOn: isOn)
                }
            }

        case .app(let value):
            VStack(alignment: .leading, spacing: 8) {
                textField(
                    title: "ui.automation.app_bundle".localized,
                    hint: "ui.automation.app_bundle_hint".localized,
                    value: value.bundleID
                ) { newValue in
                    updateEvent { updated in
                        if case .app(var app) = updated {
                            app.bundleID = newValue
                            updated = .app(app)
                        }
                    }
                }
                HStack(spacing: 12) {
                    ForEach(AppEventType.allCases) { eventType in
                        eventToggle(eventType.displayName, isOn: value.eventTypes.contains(eventType)) { isOn in
                            updateEventTypes(eventType, isOn: isOn)
                        }
                    }
                }
            }

        case .screenLock(let value):
            HStack(spacing: 12) {
                ForEach(ScreenLockEventType.allCases) { eventType in
                    eventToggle(eventType.displayName, isOn: value.eventTypes.contains(eventType)) { isOn in
                        updateEventTypes(eventType, isOn: isOn)
                    }
                }
            }

        case .sleepWake(let value):
            HStack(spacing: 12) {
                ForEach(SleepWakeEventType.allCases) { eventType in
                    eventToggle(eventType.displayName, isOn: value.eventTypes.contains(eventType)) { isOn in
                        updateEventTypes(eventType, isOn: isOn)
                    }
                }
            }

        case .battery, .charger:
            Text("ui.trigger.fixed_options_hint".localized)
                .font(.caption)
                .foregroundColor(theme.secondaryText)

        default:
            // 와이파이·블루투스·집중 모드 등 감시자 없는 사건은 생성 목록에 없다.
            Text("ui.trigger.unsupported".localized)
                .font(.caption)
                .foregroundColor(.orange)
        }
    }

    // MARK: - 3단계: 워크플로우

    private var workflowStep: some View {
        VStack(alignment: .leading, spacing: 8) {
            if store.shortcuts.isEmpty {
                Text("ui.automation.no_workflows".localized)
                    .font(.callout)
                    .foregroundColor(theme.secondaryText)
                    .padding(.vertical, 20)
            } else {
                ForEach(store.shortcuts) { shortcut in
                    Button {
                        draft.targetShortcutID = shortcut.id
                        finish()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "square.stack.3d.up")
                                .foregroundColor(theme.accentColor)
                            Text(shortcut.name)
                                .font(.body)
                                .foregroundColor(theme.primaryText)
                            Spacer()
                            Text("ui.trigger.workflow_steps".localizedFormat(shortcut.steps.count))
                                .font(.caption2)
                                .foregroundColor(theme.secondaryText)
                            Image(systemName: "chevron.right")
                                .font(.caption2)
                                .foregroundColor(theme.secondaryText)
                        }
                        .padding(10)
                        .background(theme.inputBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - 하단 버튼

    @ViewBuilder
    private var footer: some View {
        HStack {
            if step == .workflow {
                Button("ui.trigger.back".localized) { step = .options }
                    .controlSize(.small)
            }
            Spacer()
            if isEditing && step == .options {
                Button("ui.trigger.change_workflow".localized) { step = .workflow }
                    .controlSize(.small)
                Button("ui.trigger.save".localized) { finish() }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
            } else if step == .options {
                Button("ui.trigger.next".localized) { step = .workflow }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
            }
        }
        .padding(12)
    }

    // MARK: - 저장/편집 유틸

    private func finish() {
        guard draft.targetShortcutID != nil else { return }
        if isEditing {
            store.updateTriggerRule(draft)
        } else {
            store.addTriggerRule(draft)
        }
        dismiss()
    }

    private func updateEvent(_ body: (inout AutomationTrigger) -> Void) {
        var value = draft.event
        body(&value)
        draft.event = value
    }

    private func updateEventTypes<T: Hashable>(_ type: T, isOn: Bool) {
        updateEvent { updated in
            switch updated {
            case .externalDrive(var drive):
                guard let event = type as? DriveEventType else { return }
                if isOn { drive.eventTypes.insert(event) } else { drive.eventTypes.remove(event) }
                updated = .externalDrive(drive)
            case .display(var display):
                guard let event = type as? DisplayEventType else { return }
                if isOn { display.eventTypes.insert(event) } else { display.eventTypes.remove(event) }
                updated = .display(display)
            case .app(var app):
                guard let event = type as? AppEventType else { return }
                if isOn { app.eventTypes.insert(event) } else { app.eventTypes.remove(event) }
                updated = .app(app)
            case .screenLock(var lock):
                guard let event = type as? ScreenLockEventType else { return }
                if isOn { lock.eventTypes.insert(event) } else { lock.eventTypes.remove(event) }
                updated = .screenLock(lock)
            case .sleepWake(var sleep):
                guard let event = type as? SleepWakeEventType else { return }
                if isOn { sleep.eventTypes.insert(event) } else { sleep.eventTypes.remove(event) }
                updated = .sleepWake(sleep)
            default:
                break
            }
        }
    }

    private func pathField(
        title: String,
        value: String,
        isDirectory: Bool,
        onChange: @escaping (String) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(theme.secondaryText)
            HStack {
                TextField("ui.automation.path_hint".localized, text: Binding(
                    get: { value },
                    set: onChange
                ))
                .textFieldStyle(.roundedBorder)
                Button("ui.browse".localized) {
                    choosePath(isDirectory: isDirectory, onChange: onChange)
                }
                .controlSize(.small)
            }
        }
    }

    private func textField(
        title: String,
        hint: String,
        value: String,
        onChange: @escaping (String) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(theme.secondaryText)
            TextField(hint, text: Binding(get: { value }, set: onChange))
                .textFieldStyle(.roundedBorder)
        }
    }

    private func eventToggle(
        _ title: String,
        isOn: Bool,
        onChange: @escaping (Bool) -> Void
    ) -> some View {
        Toggle(title, isOn: Binding(get: { isOn }, set: onChange))
            .toggleStyle(.checkbox)
            .controlSize(.small)
    }

    private func choosePath(isDirectory: Bool, onChange: @escaping (String) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = !isDirectory
        panel.canChooseDirectories = isDirectory
        panel.canCreateDirectories = isDirectory
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            onChange(url.path)
        }
    }

    private func color(for trigger: AutomationTrigger) -> Color {
        switch trigger.category {
        case .time: return .blue
        case .filesystem: return .green
        case .hardware: return .gray
        case .network: return .teal
        case .power: return .yellow
        case .system: return .indigo
        }
    }

    /// `DateComponents(hour:minute:)` → 오늘 날짜의 시각. DatePicker 바인딩용.
    private static func date(from components: DateComponents) -> Date {
        let calendar = Calendar.current
        let now = Date()
        var comps = calendar.dateComponents([.year, .month, .day], from: now)
        comps.hour = components.hour ?? 9
        comps.minute = components.minute ?? 0
        return calendar.date(from: comps) ?? now
    }
}
