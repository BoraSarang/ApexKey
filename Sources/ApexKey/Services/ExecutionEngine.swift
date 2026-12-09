import Foundation
import AppKit

/// 단축어 실행 엔진 — 단계를 순서대로 실행하며 흐름 제어(If/Repeat/ChooseFromMenu) 처리
final class ExecutionEngine {
    static let shared = ExecutionEngine()

    /// 실행 전용 **직렬** 큐 (E-MAC-ACT-3006)
    ///
    /// 왜 직렬인가: 실행 횟수가 아니라 **상태가 하나뿐인 싱글턴**이 있다.
    /// - `ActionExecutor.pauseSemaphore` — 사이보그 모드는 대기 중 세마포어 하나를 갖는다.
    ///   두 실행이 겹치면 나중에 시작한 쪽이 이전 세마포어를 교체·신호해 대기가 깨진다.
    /// - `ActionExecutor.pauseMonitor` — NSEvent 모니터도 하나뿐이다.
    /// 메인 스레드 동기 실행에서는 이 직렬성이 런타임이 공짜로 보장했으므로
    /// 백그라운드로 옮기면서 **직접 보존해야 한다.** `DispatchQueue.global`로 풀면 안 된다.
    ///
    /// 핫키 실행·자동화 실행·단계 테스트가 전부 이 큐를 공유한다.
    static let executionQueue = DispatchQueue(
        label: "com.borasarang.ApexKey.execution",
        qos: .userInitiated
    )

    /// Run Shortcut이 호출할 단축어 조회 클로저 (ConfigStore에서 주입)
    var shortcutProvider: ((UUID) -> ShortcutItem?)?

    /// 자동화 카탈로그(T-222)가 조회할 전체 단축어 목록 (ConfigStore에서 주입)
    var shortcutListProvider: (() -> [ShortcutItem])?

    /// 트리거 카탈로그가 조회할 전체 트리거 규칙 목록 (ConfigStore에서 주입)
    var triggerRuleListProvider: (() -> [TriggerRule])?

    /// 앱 찾기(T-222)가 사용할 설치 앱 목록 — 테스트에서 주입한다
    var appListProvider: (() -> [AppItem])?

    /// Run Shortcut 최대 재귀 깊이 (순환 호출 가드)
    static let maxRunShortcutDepth = 10

    /// 실행 상태
    enum ControlFlow {
        case continueExecution  // 계속 실행
        case stop               // 단축어 중지
        case ended              // Stop Shortcut 결과
        case breakLoop          // 반복 중단
        case continueLoop       // 다음 반복으로
    }
    
    /// 실행 결과
    struct Result {
        var success: Bool = true
        var controlFlow: ControlFlow = .continueExecution
        var error: String?
        
        static let continueRunning = Result(success: true, controlFlow: .continueExecution)
    }
    
    /// 단축어 실행
    @discardableResult
    func execute(_ shortcut: ShortcutItem, context: inout UseModelExecutor.ExecutionContext, depth: Int = 0) -> Result {
        if depth >= ExecutionEngine.maxRunShortcutDepth {
            Logger.error("E-MAC-FLOW-7009", "Run Shortcut 재귀 깊이 초과 (\(ExecutionEngine.maxRunShortcutDepth)) — 순환 호출 확인")
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(shortcut.name))
        }
        Logger.info("ExecutionEngine", "실행 시작: \(shortcut.name) (\(shortcut.steps.count)단계)")

        // T-223: 사용자 변수 이름 토큰 `{이름}` 지원. 중첩 단축어가 끝나면
        // 바깥 이름 표를 되돌려 이름이 새어 나가지 않게 한다.
        let previousNames = context.variableNames
        for variable in shortcut.variables where variable.type == .manual && !variable.isHidden {
            let name = variable.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { continue }
            context.variableNames[name] = variable.id
        }

        let result = execute(steps: shortcut.steps, context: &context, depth: depth)
        context.variableNames = previousNames
        
        if result.controlFlow == .continueExecution || result.controlFlow == .stop {
            Logger.info("ExecutionEngine", "실행 완료: \(shortcut.name) (success=\(result.success))")
        }
        return result
    }
    
    /// 단계 배열 실행
    func execute(steps: [ShortcutStep], context: inout UseModelExecutor.ExecutionContext, depth: Int = 0) -> Result {
        var ok = true
        // E-MAC-FLOW-7009: 실패 사유를 최초 1건만 보존한다.
        // 이전에는 `error`를 버려서 스크립트 문법 오류 같은 구체적 원인이
        // 상위에서 "동작 실패: <이름>"으로 뭉개졌다.
        var firstError: String?
        for (index, step) in steps.enumerated() {
            // 스킵된 단계는 건너뜀
            if step.isSkipped {
                Logger.info("ExecutionEngine", "스킵: \(step.type.displayName) — \(step.title)")
                continue
            }

            Logger.info("ExecutionEngine", "단계 \(index + 1)/\(steps.count): \(step.type.displayName)")

            let result = executeStep(step, context: &context, depth: depth)
            if !result.success {
                ok = false
                if firstError == nil { firstError = result.error }
            }

            // 흐름 제어 처리
            switch result.controlFlow {
            case .breakLoop:
                // 반복 탈출은 상위로 전파 (반복 핸들러가 변환 담당).
                // 그때까지 실패가 있으면 전체 실패로 전파 (성공 둔팝 방지)
                return Result(success: ok && result.success, controlFlow: .breakLoop, error: firstError)
            case .continueLoop:
                continue
            case .stop, .ended:
                // E-MAC-FLOW-7009: stop/ended는 `result`만 반환해 그 이전에 쌓인 실패를 버렸다.
                // Stop Shortcut 이전에 실패한 단계가 있어도 success:true가 보고됐다.
                return Result(success: ok && result.success, controlFlow: result.controlFlow, error: firstError ?? result.error)
            case .continueExecution:
                break  // 계속
            }
        }
        return Result(success: ok, controlFlow: .continueExecution, error: firstError)
    }
    
    // MARK: - 텍스트 액션 (E-MAC-TEXT-6001)
    
    /// 텍스트 액션 11종 실행.
    ///
    /// `target`이 주 입력이고, 나머지 파라미터는 `actionParameters`의
    /// `TextActionConfig`에서 온다. `target`의 Magic Variable 토큰을 먼저 해석한다.
    private func executeTextAction(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        let config = TextActionConfig.decode(from: step.actionParameters)
        let ctx = makeResolveContext(context)
        // 주 입력: actionParameters.text가 우선, 없으면 target
        let rawInput = config.text?.isEmpty == false ? config.text! : step.target
        let input = VariableResolver.resolveText(rawInput, context: ctx)
        // 보조 입력들도 Magic Variable를 받을 수 있어야 한다
        let search = VariableResolver.resolveText(config.search ?? "", context: ctx)
        let replacement = VariableResolver.resolveText(config.replacement ?? "", context: ctx)
        let separator = VariableResolver.resolveText(config.separator ?? "", context: ctx)

        let outcome: TextActions.Outcome
        switch step.type {
        case .text:
            outcome = TextActions.text(input)
        case .combineText:
            // `\u{1F}` 블록 구분은 설정 UI가 쓰는 다중 입력 표현이다
            let parts = separator.isEmpty
                ? input.components(separatedBy: "\u{1F}")
                : input.components(separatedBy: separator)
            outcome = TextActions.combine(parts.isEmpty ? [input] : parts, separator: config.separator ?? " ")
        case .splitText:
            outcome = TextActions.split(input, separator: separator)
        case .trimWhitespace:
            outcome = TextActions.trimWhitespace(input)
        case .replaceText:
            outcome = TextActions.replace(input, search: search, replacement: replacement)
        case .regex:
            // 치환 문자열이 있으면 치환, 없으면 매치 추출
            if config.replacement?.isEmpty == false {
                outcome = TextActions.regexReplace(input, pattern: search, replacement: replacement)
            } else {
                outcome = TextActions.regex(input, pattern: search, allMatches: step.title == "all")
            }
        case .matchText:
            outcome = TextActions.matches(input, pattern: search)
        case .count:
            outcome = TextActions.count(input, unit: config.countUnit ?? .characters)
        case .formatNumber:
            outcome = TextActions.formatNumber(
                input,
                style: config.numberStyle ?? .decimal,
                decimals: config.decimals ?? 0,
                grouping: config.grouping ?? true
            )
        case .getClipboard:
            outcome = TextActions.getClipboard()
        case .setClipboard:
            outcome = TextActions.setClipboard(input)
        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }

        switch outcome {
        case .success(let value):
            context.setOutput(.text(value), for: step.id)
            context.lastOutput = .text(value)
            Logger.info("ExecutionEngine", "텍스트 액션 완료: \(step.type.rawValue) (\(value.count)자)")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-TEXT-6002", "텍스트 액션 실패: \(step.type.rawValue) — \(reason)")
            return Result(success: false, controlFlow: .continueExecution, error: reason.messageKey.localized)
        }
    }

    /// 수치·날짜·목록 보조 액션 12종 실행 (E-MAC-TEXT-6002)
    ///
    /// `TextActions`와 같은 배선 규칙을 따른다 — `target`이 주 입력,
    /// 나머지는 `actionParameters`의 `TextActionConfig`에서.
    private func executeDataAction(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        let config = TextActionConfig.decode(from: step.actionParameters)
        let ctx = makeResolveContext(context)
        let rawInput = config.text?.isEmpty == false ? config.text! : step.target
        let input = VariableResolver.resolveText(rawInput, context: ctx)
        let separator = VariableResolver.resolveText(config.separator ?? "", context: ctx)

        let outcome: DataActions.Outcome
        switch step.type {
        case .changeCase:
            outcome = DataActions.changeCase(input, style: config.caseStyle ?? .uppercase)
        case .sort:
            outcome = DataActions.sort(
                input,
                separator: separator,
                order: config.sortOrder ?? .ascending,
                mode: config.sortMode ?? .text
            )
        case .surroundText:
            outcome = DataActions.surround(
                input,
                prefix: config.prefix ?? "",
                suffix: config.suffix ?? ""
            )
        case .wordCount:
            outcome = DataActions.wordCount(input)
        case .calculate:
            outcome = DataActions.calculate(input)
        case .math:
            outcome = DataActions.math(input, operation: config.mathOperation ?? .add, separator: separator)
        case .number:
            outcome = DataActions.toNumber(input, decimals: config.decimals ?? 0)
        case .outputDifference:
            outcome = DataActions.difference(input, separator: separator)
        case .base64Encode:
            outcome = DataActions.base64(input, decode: config.decode ?? false)
        case .hash:
            outcome = DataActions.hash(input, algorithm: config.hashAlgorithm ?? .sha256)
        case .uuid:
            outcome = DataActions.generateUUID(count: config.count ?? 1)
        case .dateFormatter:
            outcome = DataActions.formatDate(input, format: config.dateFormat ?? "yyyy-MM-dd")
        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }

        switch outcome {
        case .success(let value):
            context.setOutput(.text(value), for: step.id)
            context.lastOutput = .text(value)
            Logger.info("ExecutionEngine", "데이터 액션 완료: \(step.type.rawValue) (\(value.count)자)")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-TEXT-6003", "데이터 액션 실패: \(step.type.rawValue) — \(reason)")
            return Result(success: false, controlFlow: .continueExecution, error: reason.messageKey.localized)
        }
    }

    /// 텍스트·숫자 입력 2종 실행 (E-MAC-TEXT-6003)
    ///
    /// 키 입력은 `AXIsProcessTrusted()`가 없으면 **조용히 무응답**이 된다.
    /// 그래서 권한이 없으면 false를 돌려 "실패"로 보고한다 — 사용자가
    /// "입력했는데 반영 안 됨"을 헤맬 이유를 없앤다.
    private func executeTypingAction(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        let config = TextActionConfig.decode(from: step.actionParameters)
        let ctx = makeResolveContext(context)
        let rawInput = config.text?.isEmpty == false ? config.text! : step.target
        let input = VariableResolver.resolveText(rawInput, context: ctx)

        switch step.type {
        case .typeText:
            guard !TypingActions.typeText(input) else { break }
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.text_no_permission".localized
            )
        case .typeNumber:
            if case .failure(let reason) = TypingActions.typeNumber(input, decimals: config.decimals ?? 0) {
                Logger.error("E-MAC-TEXT-6004", "숫자 입력 실패: \(step.type.rawValue) — \(reason)")
                return Result(success: false, controlFlow: .continueExecution, error: reason.messageKey.localized)
            }
        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }
        return .continueRunning
    }

    // MARK: - T-211 순수 로직·UI 액션 14종

    /// 언어 감지·측정 변환·날짜·딕셔너리·목록·저장·OCR/QR·대화상자·QuickLook·잠자기 방지.
    ///
    /// 입력 규칙은 텍스트 액션과 같다 — `actionParameters.text`가 우선, 없으면 `target`.
    /// Magic Variable은 실행 직전에 해석한다.
    private func executeNextAction(
        _ step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        let config = TextActionConfig.decode(from: step.actionParameters)
        let ctx = makeResolveContext(context)
        let rawInput = config.text?.isEmpty == false ? config.text! : step.target
        let input = VariableResolver.resolveText(rawInput, context: ctx)

        switch step.type {
        case .recognizeText:
            return apply(
                VisionActions.recognizeText(imageData: VisionActions.imageData(from: input)),
                step: step,
                context: &context
            )

        case .scanQRCode:
            return apply(
                VisionActions.scanQRCode(imageData: VisionActions.imageData(from: input)),
                step: step,
                context: &context
            )

        case .recognizeAnimal:
            return apply(
                VisionActions.recognizeAnimal(imageData: VisionActions.imageData(from: input)),
                step: step,
                context: &context
            )

        case .detectLanguage:
            return apply(NextActions.detectLanguage(input), step: step, context: &context)

        case .measurement:
            return apply(
                NextActions.measurement(
                    input,
                    from: config.measurementFromUnit,
                    to: config.measurementUnit ?? .meters
                ),
                step: step,
                context: &context
            )

        case .adjustDate:
            return apply(
                NextActions.adjustDate(
                    input,
                    amount: config.dateAmount ?? 0,
                    unit: config.dateUnit ?? .days,
                    format: config.dateFormat
                ),
                step: step,
                context: &context
            )

        case .typeDateTime:
            let text = NextActions.formatDate(
                Date(),
                format: config.dateFormat ?? "yyyy-MM-dd HH:mm"
            )
            guard TypingActions.typeText(text) else {
                return Result(
                    success: false,
                    controlFlow: .continueExecution,
                    error: "error.user.text_no_permission".localized
                )
            }
            context.setOutput(.text(text), for: step.id)
            context.lastOutput = .text(text)
            Logger.info("ExecutionEngine", "날짜/시간 입력 완료: \(text)")
            return .continueRunning

        case .dialog:
            let initial = VariableResolver.resolveText(config.defaultText ?? "", context: ctx)
            let answer = UserPromptActions.dialog(message: input, defaultText: initial)
            context.setOutput(.text(answer), for: step.id)
            context.lastOutput = .text(answer)
            Logger.info("ExecutionEngine", "대화상자 응답: \(answer.count)자")
            return .continueRunning

        case .getConfirmation:
            let confirmed = UserPromptActions.confirmation(message: input)
            let answer = confirmed ? "true" : "false"
            context.setOutput(.text(answer), for: step.id)
            context.lastOutput = .text(answer)
            Logger.info("ExecutionEngine", "확인 결과: \(answer)")
            return .continueRunning

        case .quickLook:
            switch QuickLookActions.shared.preview(path: input) {
            case .success:
                context.setOutput(.text(input), for: step.id)
                context.lastOutput = .text(input)
                return .continueRunning
            case .failure(let reason):
                return Result(
                    success: false,
                    controlFlow: .continueExecution,
                    error: reason.messageKey.localized
                )
            }

        case .preventSleep:
            return executePreventSleep(config, step: step, context: &context)

        case .getDictionary:
            let content = Self.readTextFileIfExists(input) ?? input
            let key = VariableResolver.resolveText(config.dictionaryKey ?? "", context: ctx)
            return apply(
                NextActions.dictionary(content, key: key),
                step: step,
                context: &context
            )

        case .listActions:
            return apply(NextActions.listActions(), step: step, context: &context)

        case .saveOutput:
            let content: String
            if config.text?.isEmpty == false {
                content = VariableResolver.resolveText(config.text!, context: ctx)
            } else {
                content = outputText(context.lastOutput)
            }
            let rawPath = config.savePath?.isEmpty == false ? config.savePath! : step.target
            let path = VariableResolver.resolveText(rawPath, context: ctx)
            return apply(
                NextActions.saveOutput(content, to: path, append: config.append ?? false),
                step: step,
                context: &context
            )

        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }
    }

    private func executePreventSleep(
        _ config: TextActionConfig,
        step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        let controller = PreventSleepController.shared
        let mode = config.preventSleepMode ?? .toggle
        switch mode {
        case .on:
            guard controller.setActive(true) else {
                return Result(
                    success: false,
                    controlFlow: .continueExecution,
                    error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
                )
            }
        case .off:
            controller.setActive(false)
        case .toggle:
            controller.toggle()
        case .status:
            break
        }
        let status = controller.statusText
        context.setOutput(.text(status), for: step.id)
        context.lastOutput = .text(status)
        Logger.info("ExecutionEngine", "잠자기 방지: \(mode.rawValue) → \(status)")
        return .continueRunning
    }

    /// 액션 결과를 컨텍스트 출력으로 기록하고 엔진 결과로 변환한다
    private func apply(
        _ outcome: NextActions.Outcome,
        step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        switch outcome {
        case .success(let value):
            context.setOutput(.text(value), for: step.id)
            context.lastOutput = .text(value)
            Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료: \(value.count)자")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-NEXT-6100", "\(step.type.rawValue) 실패: \(reason)")
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: reason.messageKey.localized
            )
        }
    }

    private func apply(
        _ outcome: VisionActions.Outcome,
        step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        switch outcome {
        case .success(let value):
            context.setOutput(.text(value), for: step.id)
            context.lastOutput = .text(value)
            Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료: \(value.count)자")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-NEXT-6102", "\(step.type.rawValue) 실패: \(reason)")
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: reason.messageKey.localized
            )
        }
    }

    /// 경로가 실제 파일이면 내용을 읽는다 (딕셔너리 액션 입력)
    private static func readTextFileIfExists(_ path: String) -> String? {
        let trimmed = path.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let expanded = (trimmed as NSString).expandingTildeInPath
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: expanded, isDirectory: &isDirectory),
              !isDirectory.boolValue else { return nil }
        return try? String(contentsOfFile: expanded, encoding: .utf8)
    }

    /// `lastOutput`을 다음 액션이 쓸 수 있는 텍스트로 바꾼다
    private func outputText(_ value: VariableValue) -> String {
        switch value {
        case .text(let text):
            return text
        case .number(let number):
            return NextActions.formatNumber(number)
        case .boolean(let flag):
            return flag ? "true" : "false"
        case .file(let url):
            return url.path
        case .date(let date):
            return NextActions.formatDate(date)
        case .list, .dictionary:
            guard let data = try? JSONEncoder().encode(value),
                  let text = String(data: data, encoding: .utf8) else { return "" }
            return text
        case .image, .null:
            return ""
        }
    }

    // MARK: - T-213 파일 액션 7종

    /// 파일 액션 실행.
    ///
    /// 입력 경로 우선순위: `actionParameters.sourcePaths` → 이전 단계 출력(파일/목록/줄바꿈 텍스트)
    /// → `step.target`. 데이터를 바꾸는 동작은 `confirmBeforeChange`(기본 켜짐)일 때만 확인 창을 띄운다.
    private func executeFileAction(
        _ step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        let config = FileActionConfig.decode(from: step.actionParameters)
        let ctx = makeResolveContext(context)
        let sources = fileSourcePaths(
            config,
            step: step,
            context: context,
            resolveContext: ctx,
            fallbackToTarget: true
        )
        let confirm: FileActions.Confirmer = config.shouldConfirm
            ? FileActions.defaultConfirmer
            : { _ in true }
        let destination = VariableResolver.resolveText(
            config.destination ?? "",
            context: ctx
        ).trimmingCharacters(in: .whitespacesAndNewlines)

        switch step.type {
        case .getFiles:
            guard let folder = sources.first else {
                return fileFailure(.emptyPath, step: step)
            }
            return fileOutcome(
                FileActions.listFiles(
                    path: folder,
                    recursive: config.recursive ?? false,
                    includeHidden: config.includeHidden ?? false,
                    extensions: config.extensions
                ),
                step: step,
                context: &context
            )

        case .moveFiles:
            return fileOutcome(
                FileActions.move(
                    sources,
                    to: destination,
                    overwrite: config.shouldOverwrite,
                    confirm: confirm
                ),
                step: step,
                context: &context
            )

        case .renameFiles:
            return fileOutcome(
                FileActions.rename(
                    sources,
                    template: config.template,
                    find: config.findText,
                    replace: config.replaceText,
                    startNumber: config.startNumber ?? 1,
                    overwrite: config.shouldOverwrite,
                    confirm: confirm
                ),
                step: step,
                context: &context
            )

        case .extractArchive:
            guard let archive = sources.first else {
                return fileFailure(.emptyPath, step: step)
            }
            return fileOutcome(
                FileActions.extractArchive(
                    archive: archive,
                    to: destination.isEmpty ? nil : destination
                ),
                step: step,
                context: &context
            )

        case .externalStorage:
            if (config.storageMode ?? .list) == .list {
                let volumes = FileActions.externalVolumes()
                guard !volumes.isEmpty else {
                    return fileFailure(.noExternalVolume, step: step)
                }
                return fileSuccess(volumes, step: step, context: &context)
            }
            return fileOutcome(
                FileActions.saveToExternalStorage(
                    sources,
                    volumeName: config.volumeName,
                    subpath: destination.isEmpty ? nil : destination,
                    overwrite: config.shouldOverwrite,
                    confirm: confirm
                ),
                step: step,
                context: &context
            )

        case .fileActions:
            return fileOutcome(
                FileActions.perform(
                    operation: config.operation ?? .copy,
                    sourcePaths: sources,
                    destination: destination.isEmpty ? nil : destination,
                    overwrite: config.shouldOverwrite,
                    confirm: confirm
                ),
                step: step,
                context: &context
            )

        case .getAttachment:
            return fileOutcome(
                FileActions.mailAttachments(to: destination.isEmpty ? nil : destination),
                step: step,
                context: &context
            )

        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }
    }

    /// 입력 경로를 설정·이전 출력·`target` 순서로 모은다 (Magic Variable 해석 포함)
    private func fileSourcePaths(
        _ config: FileActionConfig,
        step: ShortcutStep,
        context: UseModelExecutor.ExecutionContext,
        resolveContext: VariableResolver.ResolveContext,
        fallbackToTarget: Bool
    ) -> [String] {
        let resolveLines: (String) -> [String] = { text in
            text.split(whereSeparator: { $0 == "\n" || $0 == "\r" })
                .map { VariableResolver.resolveText(String($0), context: resolveContext) }
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        }

        if let configured = config.sourcePaths, !configured.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let lines = resolveLines(configured)
            if !lines.isEmpty { return lines }
        }

        if let list = context.lastOutput.asList {
            let paths = list.compactMap { value -> String? in
                if case .file(let url) = value { return url.path }
                if let text = value.asText, !text.isEmpty { return text }
                return nil
            }
            if !paths.isEmpty { return paths }
        }
        if let file = context.lastOutput.asFile {
            return [file.path]
        }
        if let text = context.lastOutput.asText, !text.isEmpty {
            let lines = resolveLines(text)
            if !lines.isEmpty { return lines }
        }

        guard fallbackToTarget else { return [] }
        let target = VariableResolver.resolveText(step.target, context: resolveContext)
        return target
            .split(whereSeparator: { $0 == "\n" || $0 == "\r" })
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func fileOutcome(
        _ outcome: FileActions.OperationResult,
        step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        switch outcome {
        case .success(let urls):
            return fileSuccess(urls, step: step, context: &context)
        case .failure(let reason):
            return fileFailure(reason, step: step)
        }
    }

    private func fileSuccess(
        _ urls: [URL],
        step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        context.setOutput(.list(urls.map { .file($0) }), for: step.id)
        Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료: \(urls.count)개")
        return .continueRunning
    }

    private func fileFailure(
        _ reason: FileActions.FailureReason,
        step: ShortcutStep
    ) -> Result {
        Logger.error("E-MAC-FILE-6200", "\(step.type.rawValue) 실패: \(reason)")
        return Result(
            success: false,
            controlFlow: .continueExecution,
            error: reason.message
        )
    }

    // MARK: - T-214 Apple 앱 1 — Notes·Reminders·Calendar

    /// Notes·Reminders·Calendar 실행.
    ///
    /// 모든 텍스트 필드는 Magic Variable을 해석한 뒤 넘긴다. 날짜는 절대 시각이 아니라
    /// "지금부터 몇 분"으로 전달한다 — 로케일 의존 파싱을 피하기 위해서다.
    private func executeAppleApp(
        _ step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        let config = AppleAppConfig.decode(from: step.actionParameters)
        let ctx = makeResolveContext(context)
        let text: (String?) -> String = { value in
            VariableResolver.resolveText(value ?? "", context: ctx)
        }
        let title = text(config.title)
        let body = text(config.body)

        switch step.type {
        case .createNote:
            return appleOutcome(
                AppleApps.createNote(title: title, body: body),
                step: step,
                context: &context
            )

        case .noteActions:
            return appleOutcome(
                AppleApps.noteAction(
                    config.resolvedNoteOperation,
                    title: title,
                    text: body,
                    folderName: text(config.folderName)
                ),
                step: step,
                context: &context
            )

        case .reminders:
            switch config.resolvedReminderOperation {
            case .add:
                return appleOutcome(
                    AppleApps.addReminder(
                        title: title,
                        listName: text(config.listName),
                        notes: body,
                        dueOffsetMinutes: config.dueOffsetMinutes
                    ),
                    step: step,
                    context: &context
                )
            case .listLists:
                return appleListOutcome(
                    AppleApps.reminderLists(),
                    step: step,
                    context: &context
                )
            }

        case .calendar:
            switch config.resolvedCalendarOperation {
            case .addEvent:
                return appleOutcome(
                    AppleApps.addEvent(
                        title: title,
                        calendarName: text(config.calendarName),
                        startOffsetMinutes: config.resolvedStartOffset,
                        durationMinutes: config.resolvedDuration,
                        location: text(config.location),
                        notes: body
                    ),
                    step: step,
                    context: &context
                )
            case .listCalendars:
                return appleListOutcome(
                    AppleApps.calendarNames(),
                    step: step,
                    context: &context
                )
            }

        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }
    }

    private func appleOutcome(
        _ outcome: AppleApps.Outcome,
        step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        switch outcome {
        case .success(let lines):
            let value = lines.joined(separator: "\n")
            context.setOutput(.text(value), for: step.id)
            Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료: \(value.count)자")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-APPLE-6300", "\(step.type.rawValue) 실패: \(reason)")
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: reason.message
            )
        }
    }

    /// 목록 결과는 `.list`로 남겨 다음 단계가 선택·반복할 수 있게 한다
    private func appleListOutcome(
        _ outcome: AppleApps.Outcome,
        step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        switch outcome {
        case .success(let lines):
            let values = lines.map { VariableValue.text($0) }
            context.setOutput(.list(values), for: step.id)
            Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료: \(lines.count)개")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-APPLE-6300", "\(step.type.rawValue) 실패: \(reason)")
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: reason.message
            )
        }
    }

    // MARK: - T-215 Apple 앱 2 — Mail·Music·Podcasts·Photos

    /// Mail·Music·Podcasts·Photos 실행.
    ///
    /// 메일은 기본이 초안 열기다(`sendImmediately`). `emailData`는 본문·첨부가
    /// 비어 있으면 이전 단계 출력에서 가져온다 — "데이터를 메일로 보내는" 동작이므로
    /// 입력이 곧 내용이다.
    private func executeMediaApp(
        _ step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        let config = AppleMediaConfig.decode(from: step.actionParameters)
        let ctx = makeResolveContext(context)
        let text: (String?) -> String = { value in
            VariableResolver.resolveText(value ?? "", context: ctx)
        }

        switch step.type {
        case .mail, .emailData:
            var attachments = AppleMediaApps.parsePaths(text(config.attachments))
            if attachments.isEmpty {
                attachments = filePaths(from: context.lastOutput)
            }
            let configuredBody = text(config.body)
            let body = (step.type == .emailData && configuredBody.isEmpty)
                ? (context.lastOutput.asText ?? "")
                : configuredBody
            return mediaOutcome(
                AppleMediaApps.composeMail(
                    to: text(config.to),
                    cc: text(config.cc),
                    bcc: text(config.bcc),
                    subject: text(config.subject),
                    body: body,
                    attachments: attachments,
                    send: config.shouldSend
                ),
                step: step,
                context: &context
            )

        case .setMailBody:
            return mediaOutcome(
                AppleMediaApps.setMailBody(text(config.body)),
                step: step,
                context: &context
            )

        case .setMailRecipients:
            return mediaOutcome(
                AppleMediaApps.setMailRecipients(
                    to: text(config.to),
                    cc: text(config.cc),
                    bcc: text(config.bcc)
                ),
                step: step,
                context: &context
            )

        case .playMusic:
            return mediaOutcome(
                AppleMediaApps.playMusic(
                    query: text(config.query),
                    playlistName: text(config.playlistName)
                ),
                step: step,
                context: &context
            )

        case .podcasts:
            return mediaOutcome(AppleMediaApps.openPodcasts(), step: step, context: &context)

        case .playPodcast:
            let configured = text(config.podcastURL)
            let target = configured.isEmpty ? text(step.target) : configured
            return mediaOutcome(
                AppleMediaApps.playPodcast(url: target),
                step: step,
                context: &context
            )

        case .photos:
            return mediaListOutcome(
                AppleMediaApps.recentPhotos(count: config.resolvedPhotoCount),
                asFiles: false,
                step: step,
                context: &context
            )

        case .getLastPhoto:
            return mediaListOutcome(
                AppleMediaApps.exportLastPhotos(
                    count: config.resolvedPhotoCount,
                    to: text(config.destination)
                ),
                asFiles: true,
                step: step,
                context: &context
            )

        case .viewPhotos:
            return mediaOutcome(
                AppleMediaApps.spotlightLatestPhoto(albumName: text(config.albumName)),
                step: step,
                context: &context
            )

        case .randomPhoto:
            return mediaOutcome(AppleMediaApps.randomPhoto(), step: step, context: &context)

        case .album:
            if config.resolvedAlbumOperation == .list {
                return mediaListOutcome(
                    AppleMediaApps.albums(),
                    asFiles: false,
                    step: step,
                    context: &context
                )
            }
            return mediaOutcome(
                AppleMediaApps.createAlbum(name: text(config.albumName)),
                step: step,
                context: &context
            )

        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }
    }

    /// 이전 단계 출력에서 파일 경로만 뽑는다
    private func filePaths(from value: VariableValue) -> [String] {
        if let list = value.asList {
            return list.compactMap { item in
                if case .file(let url) = item { return url.path }
                return nil
            }
        }
        if let file = value.asFile { return [file.path] }
        if let text = value.asText, !text.isEmpty {
            return AppleMediaApps.parsePaths(text)
        }
        return []
    }

    private func mediaOutcome(
        _ outcome: AppleMediaApps.Outcome,
        step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        switch outcome {
        case .success(let lines):
            let value = lines.joined(separator: "\n")
            context.setOutput(.text(value), for: step.id)
            Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-MEDIA-6400", "\(step.type.rawValue) 실패: \(reason)")
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: reason.message
            )
        }
    }

    private func mediaListOutcome(
        _ outcome: AppleMediaApps.Outcome,
        asFiles: Bool,
        step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        switch outcome {
        case .success(let lines):
            let values: [VariableValue] = asFiles
                ? lines.map { VariableValue.file(URL(fileURLWithPath: $0)) }
                : lines.map { VariableValue.text($0) }
            context.setOutput(.list(values), for: step.id)
            Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료: \(lines.count)개")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-MEDIA-6400", "\(step.type.rawValue) 실패: \(reason)")
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: reason.message
            )
        }
    }

    // MARK: - T-216 문서 앱 — Pages·Numbers·TextEdit

    /// 문서 앱 실행. 경로는 설정 → 이전 단계 파일 → 이전 단계 텍스트 순으로 찾는다.
    /// 본문 편집·글꼴은 TextEdit 전용이며, 다른 앱은 사유를 돌려준다.
    private func executeDocumentApp(
        _ step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        let config = DocumentConfig.decode(from: step.actionParameters)
        let ctx = makeResolveContext(context)
        let text: (String?) -> String = { value in
            VariableResolver.resolveText(value ?? "", context: ctx)
        }
        let path = documentPath(config: config, context: context, resolveContext: ctx)

        switch step.type {
        case .newDocument:
            let configured = text(config.content)
            let content = configured.isEmpty ? (context.lastOutput.asText ?? "") : configured
            return documentOutcome(
                DocumentApps.createDocument(app: config.resolvedApp, content: content),
                step: step,
                context: &context
            )

        case .viewDocument:
            return documentOutcome(
                DocumentApps.viewDocument(
                    path: path,
                    app: config.app ?? .defaultApp
                ),
                step: step,
                context: &context
            )

        case .editDocument:
            let configured = text(config.content)
            let content = configured.isEmpty ? (context.lastOutput.asText ?? "") : configured
            return documentOutcome(
                DocumentApps.editDocument(
                    path: path,
                    text: content,
                    mode: config.resolvedEditMode,
                    app: config.app ?? .textEdit
                ),
                step: step,
                context: &context
            )

        case .setParagraphStyle:
            return documentOutcome(
                DocumentApps.setParagraphStyle(
                    path: path,
                    fontName: text(config.fontName),
                    fontSize: config.resolvedFontSize,
                    app: config.app ?? .textEdit
                ),
                step: step,
                context: &context
            )

        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }
    }

    private func documentPath(
        config: DocumentConfig,
        context: UseModelExecutor.ExecutionContext,
        resolveContext: VariableResolver.ResolveContext
    ) -> String {
        let configured = VariableResolver.resolveText(config.path ?? "", context: resolveContext)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if !configured.isEmpty { return configured }
        if let file = context.lastOutput.asFile { return file.path }
        if let list = context.lastOutput.asList, case .file(let url) = list.first {
            return url.path
        }
        if let text = context.lastOutput.asText {
            return text
                .split(whereSeparator: { $0 == "\n" || $0 == "\r" })
                .first
                .map(String.init)?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        }
        return ""
    }

    private func documentOutcome(
        _ outcome: DocumentApps.Outcome,
        step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        switch outcome {
        case .success(let lines):
            let value = lines.joined(separator: "\n")
            context.setOutput(.text(value), for: step.id)
            Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-DOC-6500", "\(step.type.rawValue) 실패: \(reason)")
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: reason.message
            )
        }
    }

    // MARK: - 시스템 제어 (T-219)

    private func executeSystemControl(
        _ step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        let config = SystemControlConfig.decode(from: step.actionParameters)
        let outcome: SystemControls.Outcome

        switch step.type {
        case .network:
            outcome = SystemControls.wifi(action: config.resolvedWiFiAction)
        case .focusMode:
            let ctx = makeResolveContext(context)
            let name = VariableResolver.resolveText(config.shortcutName ?? "", context: ctx)
            outcome = SystemControls.focus(shortcutName: name)
        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }

        switch outcome {
        case .success(let lines):
            let value = lines.joined(separator: "\n")
            context.setOutput(.text(value), for: step.id)
            Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-SYS-6600", "\(step.type.rawValue) 실패: \(reason)")
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: reason.message
            )
        }
    }

    // MARK: - 미디어 편집·캡처 (T-220)

    private func executeMediaEditing(
        _ step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        let config = MediaEditingConfig.decode(from: step.actionParameters)
        let ctx = makeResolveContext(context)
        let resolve: (String?) -> String = { raw in
            VariableResolver.resolveText(raw ?? "", context: ctx)
        }

        let path = resolve(config.path)
        let output = resolve(config.outputPath)
        let outcome: MediaEditing.Outcome

        switch step.type {
        case .rotateImage:
            outcome = MediaEditing.rotateImage(
                path: path,
                outputPath: output,
                angleDegrees: config.resolvedAngle
            )
        case .cropImage:
            outcome = MediaEditing.cropImage(
                path: path,
                outputPath: output,
                x: config.cropX ?? 0,
                y: config.cropY ?? 0,
                width: config.cropWidth ?? 0,
                height: config.cropHeight ?? 0
            )
        case .trimVideo:
            outcome = MediaEditing.trimVideo(
                path: path,
                outputPath: output,
                startSeconds: config.resolvedStart,
                endSeconds: config.resolvedEnd
            )
        case .camera:
            outcome = MediaEditing.capturePhoto(outputPath: output)
        case .setVolumeMedia:
            outcome = MediaEditing.setVolume(percent: config.resolvedVolume)
        case .moveMedia:
            outcome = MediaEditing.moveCurrentTrack(
                destination: resolve(config.destination),
                confirmBeforeChange: config.resolvedConfirm
            )
        case .musicAndVideo:
            outcome = MediaEditing.music(command: config.resolvedPlayback)
        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }

        switch outcome {
        case .success(let lines):
            let value = lines.joined(separator: "\n")
            context.setOutput(.text(value), for: step.id)
            Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-MEDIA-6700", "\(step.type.rawValue) 실패: \(reason)")
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: reason.message
            )
        }
    }

    // MARK: - 콘텐츠·위치·웹 (T-221)

    private func executeContentLink(
        _ step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        let config = ContentLinkConfig.decode(from: step.actionParameters)
        let ctx = makeResolveContext(context)
        let resolve: (String?) -> String = { raw in
            VariableResolver.resolveText(raw ?? "", context: ctx)
        }

        let outcome: ContentLinkActions.Outcome

        switch step.type {
        case .message:
            outcome = ContentLinkActions.message(
                recipients: resolve(config.recipients),
                body: resolve(config.body),
                preview: config.resolvedPreview
            )
        case .email:
            var resolved = config
            resolved.recipients = resolve(config.recipients)
            resolved.subject = resolve(config.subject)
            resolved.body = resolve(config.body)
            outcome = ContentLinkActions.email(config: resolved)
        case .map:
            outcome = ContentLinkActions.openMap(
                origin: resolve(config.origin),
                destination: resolve(config.destination),
                mode: config.resolvedTravelMode
            )
        case .transportation:
            outcome = ContentLinkActions.openMap(
                origin: resolve(config.origin),
                destination: resolve(config.destination),
                mode: .transit
            )
        case .webContent:
            outcome = ContentLinkActions.webContent(
                urlString: resolve(config.url),
                mode: config.resolvedWebContentMode
            )
        case .webIntegration:
            let action = config.resolvedWebAction
            let input = action == .fetch ? resolve(config.url) : resolve(config.body)
            outcome = ContentLinkActions.webIntegration(action: action, input: input)
        case .presentation:
            outcome = ContentLinkActions.presentation(action: config.resolvedPresentationAction)
        case .createShortcutIcon:
            outcome = ContentLinkActions.createIcon(
                symbolName: resolve(config.symbolName),
                colorHex: resolve(config.colorHex),
                outputPath: resolve(config.outputPath)
            )
        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }

        switch outcome {
        case .success(let lines):
            let value = lines.joined(separator: "\n")
            context.setOutput(.text(value), for: step.id)
            context.lastOutput = .text(value)
            Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료")
            return .continueRunning
        case .failure(let reason):
            Logger.error("E-MAC-CONTENT-6800", "\(step.type.rawValue) 실패: \(reason)")
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: reason.message
            )
        }
    }

    // MARK: - App Intents·자동화 카탈로그 (T-222)

    private func executeAutomationAction(
        _ step: ShortcutStep,
        context: inout UseModelExecutor.ExecutionContext,
        depth: Int
    ) -> Result {
        let config = AppIntentAutomationConfig.decode(from: step.actionParameters)
        let ctx = makeResolveContext(context)
        let resolve: (String?) -> String = { raw in
            VariableResolver.resolveText(raw ?? "", context: ctx)
        }

        switch step.type {
        case .findApp:
            let all = appListProvider?() ?? AppFinder.installedApps()
            let apps = config.resolvedIncludeSystemApps
                ? all
                : all.filter { !$0.path.hasPrefix("/System/Applications") }
            switch AutomationCatalog.findApps(query: resolve(config.query), apps: apps) {
            case .success(let lines):
                return finishAutomationStep(step, lines: lines, context: &context)
            case .failure(let reason):
                return automationFailure(step, reason: reason)
            }

        case .appIntent, .appAction:
            let outcome: AutomationCatalog.Outcome
            if step.type == .appIntent {
                outcome = AutomationCatalog.runShortcut(
                    named: resolve(config.shortcutName),
                    input: resolve(config.input)
                )
            } else {
                outcome = AutomationCatalog.openURL(resolve(config.url))
            }
            switch outcome {
            case .success(let lines):
                return finishAutomationStep(step, lines: lines, context: &context)
            case .failure(let reason):
                return automationFailure(step, reason: reason)
            }

        case .automation, .findAutomation:
            let shortcuts = shortcutListProvider?() ?? []
            let rules = triggerRuleListProvider?() ?? []
            let lines = AutomationCatalog.automationLines(
                rules: rules,
                shortcuts: shortcuts,
                query: resolve(config.query),
                includeUnsupported: config.resolvedIncludeUnsupported
            )
            guard !lines.isEmpty else {
                return automationFailure(step, reason: .noMatches(resolve(config.query)))
            }
            return finishAutomationStep(step, lines: lines, context: &context)

        case .automationRun, .trigger:
            let shortcuts = shortcutListProvider?() ?? []
            let name = resolve(config.shortcutName)
            guard let target = AutomationCatalog.shortcut(named: name, in: shortcuts) else {
                return automationFailure(step, reason: .shortcutNotInApexKey(name))
            }
            if step.type == .trigger {
                let triggerName = resolve(config.triggerName)
                let rules = triggerRuleListProvider?() ?? []
                guard AutomationCatalog.hasTrigger(rules: rules, shortcut: target, triggerName: triggerName) else {
                    return automationFailure(step, reason: .triggerMissing(target.name, triggerName))
                }
                context.shortcutInput = .text(triggerName)
            }
            Logger.info("ExecutionEngine", "자동화 실행: \(target.name)")
            return execute(target, context: &context, depth: depth + 1)

        default:
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
            )
        }
    }

    private func finishAutomationStep(
        _ step: ShortcutStep,
        lines: [String],
        context: inout UseModelExecutor.ExecutionContext
    ) -> Result {
        let value = lines.joined(separator: "\n")
        context.setOutput(.text(value), for: step.id)
        context.lastOutput = .text(value)
        Logger.info("ExecutionEngine", "\(step.type.rawValue) 완료: \(lines.count)건")
        return .continueRunning
    }

    private func automationFailure(
        _ step: ShortcutStep,
        reason: AutomationCatalog.FailureReason
    ) -> Result {
        Logger.error("E-MAC-AUTO-6900", "\(step.type.rawValue) 실패: \(reason)")
        return Result(success: false, controlFlow: .continueExecution, error: reason.message)
    }

    // MARK: - 단계 실행

    private func executeStep(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext, depth: Int = 0) -> Result {
        switch step.type {
        // === 텍스트 액션 11종 (E-MAC-TEXT-6001) ===
        case .text, .combineText, .splitText, .trimWhitespace, .replaceText,
             .regex, .matchText, .count, .formatNumber, .getClipboard, .setClipboard:
            return executeTextAction(step, context: &context)
        // === 텍스트·숫자 입력 3종 (E-MAC-TEXT-6003) ===
        case .typeText, .typeNumber:
            return executeTypingAction(step, context: &context)
        case .htmlToMarkdown:
            let config = TextActionConfig.decode(from: step.actionParameters)
            let htmlCtx = makeResolveContext(context)
            let rawHTML = config.text?.isEmpty == false ? config.text! : step.target
            let html = VariableResolver.resolveText(rawHTML, context: htmlCtx)
            switch HTMLToMarkdown.convert(html) {
            case .success(let markdown):
                context.setOutput(.text(markdown), for: step.id)
                context.lastOutput = .text(markdown)
                Logger.info("ExecutionEngine", "HTML→Markdown 변환 완료: \(markdown.count)자")
                return .continueRunning
            case .failure(let reason):
                Logger.error("E-MAC-TEXT-6005", "HTML→Markdown 실패 — \(reason)")
                return Result(success: false, controlFlow: .continueExecution, error: reason.messageKey.localized)
            }
        // === 수치·날짜·목록 보조 12종 (E-MAC-TEXT-6002) ===
        case .changeCase, .sort, .surroundText, .wordCount, .calculate, .math,
             .number, .outputDifference, .base64Encode, .hash, .uuid, .dateFormatter:
            return executeDataAction(step, context: &context)

        // === T-211 순수 로직·UI 액션 14종 ===
        case .recognizeText, .scanQRCode, .recognizeAnimal, .detectLanguage,
             .measurement, .adjustDate, .typeDateTime, .dialog,
             .getConfirmation, .quickLook, .preventSleep, .getDictionary,
             .listActions, .saveOutput:
            return executeNextAction(step, context: &context)

        // === T-213 파일 액션 7종 ===
        case .getFiles, .moveFiles, .renameFiles, .extractArchive,
             .externalStorage, .fileActions, .getAttachment:
            return executeFileAction(step, context: &context)

        // === T-214 Apple 앱 1 — Notes·Reminders·Calendar ===
        case .createNote, .noteActions, .reminders, .calendar:
            return executeAppleApp(step, context: &context)

        // === T-215 Apple 앱 2 — Mail·Music·Podcasts·Photos ===
        case .mail, .setMailBody, .setMailRecipients, .emailData,
             .playMusic, .playPodcast, .podcasts,
             .photos, .viewPhotos, .album, .randomPhoto, .getLastPhoto:
            return executeMediaApp(step, context: &context)

        // === T-216 문서 앱 — Pages·Numbers·TextEdit ===
        case .newDocument, .viewDocument, .editDocument, .setParagraphStyle:
            return executeDocumentApp(step, context: &context)

        // === T-219 시스템 제어 — Wi-Fi·집중 모드 ===
        case .network, .focusMode:
            return executeSystemControl(step, context: &context)

        // === T-220 미디어 편집·캡처 ===
        case .rotateImage, .cropImage, .trimVideo, .camera,
             .setVolumeMedia, .moveMedia, .musicAndVideo:
            return executeMediaEditing(step, context: &context)

        // === T-221 콘텐츠·위치·웹 ===
        case .message, .email, .map, .transportation,
             .webContent, .presentation, .webIntegration, .createShortcutIcon:
            return executeContentLink(step, context: &context)

        // === T-222 App Intents·자동화 카탈로그 ===
        case .findApp, .appIntent, .appAction,
             .automation, .findAutomation, .automationRun, .trigger:
            return executeAutomationAction(step, context: &context, depth: depth)

        // === AI 액션 ===
        case .useModel:
            let ok = UseModelExecutor.shared.execute(step, context: &context)
            if !ok {
                return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
            }
            return .continueRunning

        case .writingTool:
            let ok = WritingToolExecutor.shared.execute(step, context: &context)
            if !ok {
                return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
            }
            return .continueRunning

        case .imagePlayground:
            let ok = ImagePlaygroundExecutor.shared.execute(step, context: &context)
            if !ok {
                return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
            }
            return .continueRunning
            
        // === 흐름 제어 ===
        case .ifElse:
            return executeIf(step, context: &context, depth: depth)

        case .repeatLoop:
            if let loop = step.repeatLoop, loop.mode == .whileLoop {
                // whileLoop는 아직 조건 표현식이 없어 횟수 반복으로 폴백 (1회)
                Logger.error("E-MAC-FLOW-7008", "whileLoop 모드는 미지원 — 1회 반복으로 처리: \(step.title)")
            }
            return executeRepeatCount(step, context: &context, depth: depth)

        case .repeatEach:
            return executeRepeatEach(step, context: &context, depth: depth)
            
        case .endRepeat:
            return .continueRunning  // Repeat 블록 내부에서 처리됨
            
        case .chooseFromMenu:
            return executeChooseFromMenu(step, context: &context)

        case .runShortcut:
            return executeRunShortcut(step, context: &context, depth: depth)
            
        case .stopShortcut:
            return executeStopShortcut(step, context: &context)
            
        case .comment:
            return .continueRunning  // 주석은 실행 없음
            
        case .setVariable:
            return executeSetVariable(step, context: &context)

        case .script, .runScriptInShell:
            return executeShellScript(step, context: &context)

        case .appleScript:
            return executeAppleScript(step, context: &context)

        case .javaScriptForAutomation:
            return executeJXA(step, context: &context)

        case .launchApp:
            return executeLaunchApp(step, context: &context)

        case .keyCombo:
            return executeKeyCombo(step, context: &context)
            
        case .outputToVariable:
            return executeOutputToVariable(step, context: &context)

        case .file:
            return executeFile(step, context: &context)

        case .openInTerminal:
            return executeOpenInTerminal(step, context: &context)

        default:
            // 일반 액션은 변수 토큰 치환 후 실행, 실패는 성공으로 둔팝시키지 않고 전파 (R-01)
            var binding = step.toBinding()
            binding.target = VariableResolver.resolveText(step.target, context: makeResolveContext(context))
            // E-MAC-FLOW-7009: `setOutput`이 아예 없어서 `{lastResult}`·출력-변수 단계가
            // 이 단계의 결과가 아니라 **이전 블록의 잔여값**을 읽었다.
            // 실행 결과를 이 단계의 출력으로 기록해 흐름을 이어간다.
            let detail = ActionExecutor.shared.executeWithDetail(binding)
            context.setOutput(.text(detail.message ?? ""), for: step.id)
            context.lastOutput = .text(detail.message ?? "")
            if !detail.success {
                return Result(
                    success: false,
                    controlFlow: .continueExecution,
                    error: detail.message ?? "error.user.action_failed_fmt".localizedFormat(step.type.displayName)
                )
            }
            return .continueRunning
        }
    }
    
    // MARK: - If/Otherwise
    
    private func executeIf(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext, depth: Int = 0) -> Result {
        guard let branch = step.ifBranch else {
            Logger.error("E-MAC-FLOW-7001", "If 단계에 ifBranch 설정이 없음")
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
        }

        // 조건 평가 — 변수/특수변수(반복 인덱스 등)/매직변수 모두 포함
        let conditionResult = branch.condition.evaluate(with: makeResolveContext(context))
        Logger.info("ExecutionEngine", "If 조건: \(branch.condition.displayString) → \(conditionResult ? "참" : "거짓")")

        let stepsToRun = conditionResult ? branch.thenSteps : (branch.elseSteps ?? [])
        return execute(steps: stepsToRun, context: &context, depth: depth)
    }

    // MARK: - Repeat (횟수 반복)

    private func executeRepeatCount(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext, depth: Int = 0) -> Result {
        guard let loop = step.repeatLoop else {
            Logger.error("E-MAC-FLOW-7002", "Repeat 단계에 repeatLoop 설정이 없음")
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
        }
        
        // whileLoop/count 미설정 시 기본 1회 (기존 0회 조용한 실패 방지)
        let count = loop.count ?? 1
        guard count > 0 else {
            Logger.error("E-MAC-FLOW-7008", "반복 횟수 0 이하 — 실행 생략 (count=\(loop.count ?? 0))")
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
        }
        Logger.info("ExecutionEngine", "반복 시작: \(count)회 (\(loop.mode.rawValue))")
        
        let previousRepeatIndex = context.repeatIndex
        let previousRepeatItem = context.repeatItem

        // E-MAC-FLOW-7009: 반복 내부의 실패를 흡수하지 않고 상위로 전파한다.
        // 이전에는 controlFlow만 보고 `.continueExecution`을 무시한 뒤 무조건
        // `.continueRunning`(success: true)을 반환해, 반복 안의 AppleScript/셸이
        // 매 회 실패해도 단축어가 성공으로 보고되고 runCount가 증가했다.
        var anyFailed = false
        var firstError: String?

        for iteration in 1...count {
            context.repeatIndex = iteration
            context.repeatItem = .number(Double(iteration))
            // 인덱스 변수가 지정된 때만 기록 (nil이면 매번 랜덤 UUID에 쌓이는 쓰레기 출력 방지)
            if let indexVarID = loop.repeatIndexVariable {
                context.setOutput(.number(Double(iteration)), for: indexVarID)
            }

            let result = execute(steps: loop.steps, context: &context, depth: depth)
            if !result.success {
                anyFailed = true
                if firstError == nil { firstError = result.error }
            }
            switch result.controlFlow {
            case .breakLoop:
                Logger.info("ExecutionEngine", "반복 중단됨 (iteration \(iteration))")
                context.repeatIndex = previousRepeatIndex
                context.repeatItem = previousRepeatItem
                if anyFailed {
                    return Result(success: false, controlFlow: .continueExecution, error: firstError)
                }
                return .continueRunning
            case .stop, .ended:
                context.repeatIndex = previousRepeatIndex
                context.repeatItem = previousRepeatItem
                return Result(success: !anyFailed && result.success, controlFlow: result.controlFlow, error: firstError ?? result.error)
            case .continueLoop:
                continue
            case .continueExecution:
                continue
            }
        }

        context.repeatIndex = previousRepeatIndex
        context.repeatItem = previousRepeatItem
        Logger.info("ExecutionEngine", "반복 완료: \(count)회 (실패=\(anyFailed))")
        if anyFailed {
            return Result(success: false, controlFlow: .continueExecution, error: firstError)
        }
        return .continueRunning
    }
    
    // MARK: - Repeat with Each (항목 반복)
    
    private func executeRepeatEach(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext, depth: Int = 0) -> Result {
        guard let loop = step.repeatLoop else {
            Logger.error("E-MAC-FLOW-7003", "Repeat Each 단계에 repeatLoop 설정이 없음")
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
        }
        
        // 컬렉션 가져오기
        let collection: [VariableValue]
        if let varID = loop.collectionVariable {
            collection = context.variables[varID]?.asList ?? []
        } else {
            collection = []
        }
        
        Logger.info("ExecutionEngine", "각 항목 반복 시작: \(collection.count)개 항목")
        
        let previousRepeatIndex = context.repeatIndex
        let previousRepeatItem = context.repeatItem

        // E-MAC-FLOW-7009 — executeRepeatCount와 동일하게 내부 실패를 전파한다.
        var anyFailed = false
        var firstError: String?

        for (index, item) in collection.enumerated() {
            let iteration = index + 1
            context.repeatIndex = iteration
            context.repeatItem = item
            if let indexVarID = loop.repeatIndexVariable {
                context.setOutput(.number(Double(iteration)), for: indexVarID)
            }
            if let itemVarID = loop.repeatItemVariable {
                context.setOutput(item, for: itemVarID)
            }

            let result = execute(steps: loop.steps, context: &context, depth: depth)
            if !result.success {
                anyFailed = true
                if firstError == nil { firstError = result.error }
            }
            switch result.controlFlow {
            case .breakLoop:
                Logger.info("ExecutionEngine", "반복 중단됨 (item \(iteration))")
                context.repeatIndex = previousRepeatIndex
                context.repeatItem = previousRepeatItem
                if anyFailed {
                    return Result(success: false, controlFlow: .continueExecution, error: firstError)
                }
                return .continueRunning
            case .stop, .ended:
                context.repeatIndex = previousRepeatIndex
                context.repeatItem = previousRepeatItem
                return Result(success: !anyFailed && result.success, controlFlow: result.controlFlow, error: firstError ?? result.error)
            case .continueLoop:
                continue
            case .continueExecution:
                break
            }
        }
        
        context.repeatIndex = previousRepeatIndex
        context.repeatItem = previousRepeatItem
        Logger.info("ExecutionEngine", "항목 반복 완료: \(collection.count)개 (실패=\(anyFailed))")
        if anyFailed {
            return Result(success: false, controlFlow: .continueExecution, error: firstError)
        }
        return .continueRunning
    }
    
    // MARK: - Choose from Menu
    
    private func executeChooseFromMenu(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        guard let menu = step.chooseFromMenu else {
            Logger.error("E-MAC-FLOW-7004", "Choose From Menu 단계에 설정이 없음")
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
        }

        guard !menu.options.isEmpty else {
            Logger.error("E-MAC-FLOW-7005", "메뉴 옵션이 없음")
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
        }
        
        // 메뉴 표시 (동기식 대화상자) — NSAlert.runModal은 메인 스레드에서만 가능
        var selectedValue: VariableValue? = nil
        var cancelled = false
        
        func presentMenu() {
            let alert = NSAlert()
            alert.messageText = menu.prompt
            alert.alertStyle = .informational
            
            for option in menu.options {
                alert.addButton(withTitle: option.title)
            }
            if menu.showCancelButton {
                alert.addButton(withTitle: "ui.cancel".localized)
            }
            
            let response = alert.runModal()
            
            // 응답 처리
            let firstRaw = NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
            let cancelRaw = firstRaw + menu.options.count  // 취소 버튼 = 마지막
            if menu.showCancelButton && response.rawValue == cancelRaw {
                cancelled = true
                return
            }
            
            let selectedIndex = response.rawValue - firstRaw
            guard selectedIndex >= 0 && selectedIndex < menu.options.count else {
                cancelled = true
                return
            }
            selectedValue = menu.options[selectedIndex].value
        }
        
        if Thread.isMainThread {
            presentMenu()
        } else {
            // main.sync 대신 async+세마포어 — 역방향 대기 시 영구 교착 대신 단계 실패로 처리하려 했으나
            // 메뉴는 사용자 선택이 필수라 타임아웃을 둘 수 없다. 메인은 실행큐를 기다리지 않는
            // 설계(runOffMainThread async)이므로 이 대기는 정상적으로 풀린다.
            let sem = DispatchSemaphore(value: 0)
            DispatchQueue.main.async {
                presentMenu()
                sem.signal()
            }
            sem.wait()
        }
        
        if cancelled {
            Logger.info("ExecutionEngine", "메뉴 선택 취소")
            context.setOutput(.null, for: menu.outputVariable)
            return .continueRunning
        }
        
        context.setOutput(selectedValue ?? .null, for: menu.outputVariable)
        if let sv = selectedValue {
            let title = menu.options.first(where: { $0.value == sv })?.title ?? ""
            Logger.info("ExecutionEngine", "메뉴 선택: \(title)")
        }
        
        return .continueRunning
    }
    
    // MARK: - Run Shortcut
    
    private func executeRunShortcut(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext, depth: Int = 0) -> Result {
        guard let targetID = UUID(uuidString: step.target) else {
            Logger.error("E-MAC-FLOW-7006", "Run Shortcut 대상 UUID가 유효하지 않음: \(step.target)")
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
        }

        guard let targetShortcut = shortcutProvider?(targetID) else {
            Logger.error("E-MAC-FLOW-7007", "Run Shortcut 대상 단축어 없음: \(targetID.uuidString.prefix(8))")
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
        }

        Logger.info("ExecutionEngine", "단축어 호출: \(targetShortcut.name)")
        return execute(targetShortcut, context: &context, depth: depth + 1)
    }
    
    // MARK: - Stop Shortcut
    
    private func executeStopShortcut(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        // StopShortcutAction을 actionParameters에서 디코딩해 outputVariable에 기록 (E-MAC-UX-9003)
        if let data = step.actionParameters,
           let action = try? JSONDecoder().decode(StopShortcutAction.self, from: data),
           let outputVariable = action.outputVariable {
            let value = action.outputValue ?? context.lastOutput
            context.variables[outputVariable] = value
            Logger.info("ExecutionEngine", "단축어 중지 → 출력 변수 기록")
        }
        Logger.info("ExecutionEngine", "단축어 중지")
        return Result(success: true, controlFlow: .ended)
    }
    
    // MARK: - Set Variable
    
    private func executeSetVariable(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        // target 값을 변수로 설정 (변수 토큰 해석)
        if let outputVariable = step.outputVariables?.first {
            let resolveCtx = makeResolveContext(context)
            let resolvedTarget = VariableResolver.resolveText(step.target, context: resolveCtx)
            let value = inferValue(from: resolvedTarget)
            context.variables[outputVariable.id] = value
            Logger.info("ExecutionEngine", "변수 설정: \(outputVariable.name) = \(resolvedTarget)")
        }
        return .continueRunning
    }
    
    // MARK: - Output to Variable
    
    private func executeOutputToVariable(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        // 마지막 출력을 변수로 저장
        if let outputVariable = step.outputVariables?.first {
            context.variables[outputVariable.id] = context.lastOutput
            Logger.info("ExecutionEngine", "출력 → 변수: \(outputVariable.name)")
        }
        return .continueRunning
    }

    // MARK: - 파일 열기 (T-188)

    private func executeFile(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        let ctx = makeResolveContext(context)
        let path = VariableResolver.resolveText(step.target, context: ctx)
        let cfg = FileOpenConfig.decode(from: step.actionParameters)
        let rawApp = cfg.appBundleID ?? ""
        let appID = VariableResolver.resolveText(rawApp, context: ctx)
        let ok = ActionExecutor.openFile(path: path, withAppBundleID: appID)
        context.setOutput(.text(path), for: step.id)
        context.lastOutput = .text(path)
        if !ok {
            return Result(success: false, controlFlow: .continueExecution, error: "toast.reason.file_missing".localized)
        }
        return .continueRunning
    }

    // MARK: - 터미널에서 열기 (T-195)

    /// `target` = 명시 경로(비우면 파인더에서 읽기), `actionParameters` = TerminalOpenConfig
    private func executeOpenInTerminal(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        let ctx = makeResolveContext(context)
        let path = VariableResolver.resolveText(step.target, context: ctx)
        let config = TerminalOpenConfig.decode(from: step.actionParameters)
        let appID = VariableResolver.resolveText(config.appBundleID ?? "", context: ctx)
        let appPath = VariableResolver.resolveText(config.appPath ?? "", context: ctx)
        let result = ActionExecutor.openInTerminal(
            path: path,
            appBundleID: appID,
            appPath: appPath,
            openInNewTab: config.openInNewTab
        )
        // 열린 폴더를 출력으로 남긴다 — 다음 단계가 같은 경로를 쓸 수 있다 (실패 시엔 빈 값)
        let output = result.path ?? ""
        context.setOutput(.text(output), for: step.id)
        context.lastOutput = .text(output)
        if !result.success {
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: result.message ?? "toast.reason.terminal_open_failed".localized
            )
        }
        return .continueRunning
    }

    /// 스크립트 단계 실행 — 변수 토큰({마법변수} 등)을 해석한 뒤 셸에서 실행
    private func executeShellScript(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        // E-MAC-SCRIPT-6004: 치환된 값은 셸 리터럴로 인용한다.
        // {clipboard}·{lastResult}는 비신뢰 출처(사용자 클립보드, 직전 AI/웹 결과)이므로
        // 인용 없이 `/bin/zsh -c`에 들어가면 메타문자가 실행될 수 있다.
        let resolved = VariableResolver.resolveText(
            step.target,
            context: makeResolveContext(context),
            escaping: ShellEnvironment.literal
        )
        let ok = ActionExecutor.shared.runShellScriptResult(resolved)
        // E-MAC-FLOW-7009: 이전에는 `runShellScript`(성공 여부만 반환)가 stdout을 버려서
        // 출력 변수에 **스크립트 소스코드**가 기록됐다. `{lastResult}`나 출력-변수 단계가
        // 실행 결과가 아니라 명령 문자열을 받는 문제가 있었다.
        // AppleScript 경로처럼 실제 r.output을 기록한다.
        context.setOutput(.text(ok.output), for: step.id)
        context.lastOutput = .text(ok.output)
        if !ok.success {
            let detail = ok.errorOutput.isEmpty ? ok.output : ok.errorOutput
            return Result(
                success: false,
                controlFlow: .continueExecution,
                error: detail.isEmpty
                    ? "error.user.script_failed".localized
                    : String(detail.prefix(160))
            )
        }
        return .continueRunning
    }

    // MARK: - AppleScript / JXA

    private func executeAppleScript(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        let resolved = VariableResolver.resolveText(step.target, context: makeResolveContext(context))
        let r = ScriptExecutor.runAppleScript(resolved)
        context.setOutput(.text(r.output), for: step.id)
        context.lastOutput = .text(r.output)
        if !r.success {
            return Result(success: false, controlFlow: .continueExecution, error: r.errorOutput.isEmpty ? "error.user.script_failed".localized : r.errorOutput)
        }
        return .continueRunning
    }

    private func executeJXA(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        let resolved = VariableResolver.resolveText(step.target, context: makeResolveContext(context))
        let r = ScriptExecutor.runJXA(resolved)
        context.setOutput(.text(r.output), for: step.id)
        context.lastOutput = .text(r.output)
        if !r.success {
            return Result(success: false, controlFlow: .continueExecution, error: r.errorOutput.isEmpty ? "error.user.script_failed".localized : r.errorOutput)
        }
        return .continueRunning
    }

    // MARK: - 앱 실행/토글

    private func executeLaunchApp(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        var config = step.effectiveLaunchConfig
        // 변수 토큰 해석 (bundleID/path/args/스킴 전부)
        let ctx = makeResolveContext(context)
        config.bundleID = VariableResolver.resolveText(config.bundleID, context: ctx)
        config.path = VariableResolver.resolveText(config.path, context: ctx)
        config.args = VariableResolver.resolveText(config.args, context: ctx)
        config.urlScheme = VariableResolver.resolveText(config.urlScheme, context: ctx)
        let ok = AppSwitcher.execute(config: config)
        context.setOutput(.text(config.displayName), for: step.id)
        context.lastOutput = .text(config.displayName)
        if !ok {
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
        }
        return .continueRunning
    }

    // MARK: - 키 조합 보내기

    private func executeKeyCombo(_ step: ShortcutStep, context: inout UseModelExecutor.ExecutionContext) -> Result {
        // 구조화 설정 우선, 없으면 레거시 target "keyCode:modifiers" 파싱
        let combo: HotKeyCombo?
        if let press = step.keyPress, !press.isEmpty {
            combo = press
        } else {
            combo = ActionExecutor.parseKeyPress(from: VariableResolver.resolveText(step.target, context: makeResolveContext(context)))
        }
        guard let combo else {
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
        }
        let ok = ActionExecutor.sendKeyPress(combo)
        let label = KeyboardUtil.displayString(keyCode: combo.keyCode, modifiers: combo.modifiers)
        context.setOutput(.text(label), for: step.id)
        context.lastOutput = .text(label)
        if !ok {
            return Result(success: false, controlFlow: .continueExecution, error: "error.user.action_failed_fmt".localizedFormat(step.type.displayName))
        }
        return .continueRunning
    }

    // MARK: - 헬퍼
    
    /// ExecutionContext → VariableResolver.ResolveContext 변환
    private func makeResolveContext(_ context: UseModelExecutor.ExecutionContext) -> VariableResolver.ResolveContext {
        var resolveCtx = VariableResolver.ResolveContext()
        resolveCtx.variables = context.variables
        resolveCtx.stepOutputs = context.stepOutputs
        resolveCtx.lastOutput = context.lastOutput
        resolveCtx.repeatIndex = context.repeatIndex
        resolveCtx.repeatItem = context.repeatItem
        resolveCtx.shortcutInput = context.shortcutInput
        resolveCtx.variableNames = context.variableNames
        return resolveCtx
    }
    
    /// 문자열에서 숫자/불리언/텍스트 타입 추론
    private func inferValue(from text: String) -> VariableValue {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed == "true" || trimmed == "참" || trimmed == "예" { return .boolean(true) }
        if trimmed == "false" || trimmed == "거짓" || trimmed == "아니오" { return .boolean(false) }
        if let number = Double(trimmed) { return .number(number) }
        return .text(text)
    }
}
