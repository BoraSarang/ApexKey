import Foundation
import CoreAudio

/// 기본 입력 장치(마이크) 음소거 토글 — CoreAudio 직접 제어.
///
/// `kAudioDevicePropertyMute`(input scope, main element)를 지원하는 장치는
/// 하드웨어 음소거 플래그를 그대로 토글한다(입력 볼륨 값은 보존).
/// 미지원 장치는 입력 볼륨을 0으로 내리고, 해제할 때 이전 볼륨을 복원한다.
///
/// TCC 마이크 권한은 필요 없다 — 오디오 스트림을 열지 않고 장치 속성만 읽고 쓴다.
/// 스레드: `AudioObjectGet/SetPropertyData`는 스레드 안전이므로 핫키·워크플로우
/// 어느 실행 경로에서든 그대로 호출할 수 있다.
enum MicMute {
    /// 볼륨 폴백 음소거 이전 값 — 앱을 재시작해도 복원할 수 있게 저장한다.
    private static let savedVolumeKey = "micMute.fallbackVolume"
    /// 이전 볼륨을 알 수 없을 때(첫 실행 직후 등) 복원 기본값.
    private static let defaultRestoreVolume: Float = 0.6

    private static let mainElement = AudioObjectPropertyElement(kAudioObjectPropertyElementMain)

    /// 기본 입력 장치를 음소거/해제한다. 성공 여부 반환.
    static func toggle() -> Bool {
        guard let device = defaultInputDevice else {
            Logger.error("E-MAC-SYS-8015", "기본 입력 장치 없음 — 마이크 음소거 불가")
            return false
        }
        if let muted = readMute(device: device), writeMute(device: device, muted: !muted) {
            Logger.info("SystemActionExecutor", "마이크 \(muted ? "음소거 해제" : "음소거") — 하드웨어 플래그")
            return true
        }
        return toggleInputVolume(device: device)
    }

    // MARK: - 장치

    private static var defaultInputDevice: AudioDeviceID? {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultInputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: mainElement
        )
        var device = AudioDeviceID(0)
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        let status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &device
        )
        guard status == noErr, device != 0 else { return nil }
        return device
    }

    // MARK: - 음소거 플래그

    private static func inputMuteAddress() -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyMute,
            mScope: kAudioDevicePropertyScopeInput,
            mElement: mainElement
        )
    }

    private static func readMute(device: AudioDeviceID) -> Bool? {
        var address = inputMuteAddress()
        guard AudioObjectHasProperty(device, &address) else { return nil }
        var value = UInt32(0)
        var size = UInt32(MemoryLayout<UInt32>.size)
        guard AudioObjectGetPropertyData(device, &address, 0, nil, &size, &value) == noErr else {
            return nil
        }
        return value != 0
    }

    private static func writeMute(device: AudioDeviceID, muted: Bool) -> Bool {
        var address = inputMuteAddress()
        guard AudioObjectHasProperty(device, &address) else { return false }
        var settable = DarwinBoolean(false)
        guard AudioObjectIsPropertySettable(device, &address, &settable) == noErr, settable.boolValue else {
            return false
        }
        var value = UInt32(muted ? 1 : 0)
        let size = UInt32(MemoryLayout<UInt32>.size)
        return AudioObjectSetPropertyData(device, &address, 0, nil, size, &value) == noErr
    }

    // MARK: - 볼륨 폴백

    /// 음소거 플래그를 지원하지 않는 장치는 입력 볼륨 0 ↔ 이전 값으로 토글한다.
    ///
    /// 현재 볼륨이 0이면 "음소거 상태"로 간주해 저장해 둔 값을 복원한다.
    private static func toggleInputVolume(device: AudioDeviceID) -> Bool {
        guard let current = readInputVolume(device: device) else {
            Logger.error("E-MAC-SYS-8016", "입력 볼륨 조회 실패 — 마이크 음소거 불가")
            return false
        }
        if current > 0 {
            UserDefaults.standard.set(current, forKey: savedVolumeKey)
            guard writeInputVolume(device: device, value: 0) else {
                Logger.error("E-MAC-SYS-8016", "입력 볼륨 0 쓰기 실패 — 마이크 음소거 불가")
                return false
            }
            Logger.info("SystemActionExecutor", "마이크 음소거 — 입력 볼륨 0 (이전 \(percent(current)))")
            return true
        }
        let saved = UserDefaults.standard.object(forKey: savedVolumeKey) != nil
            ? UserDefaults.standard.float(forKey: savedVolumeKey)
            : defaultRestoreVolume
        let restore = min(max(saved, 0.01), 1)
        guard writeInputVolume(device: device, value: restore) else {
            Logger.error("E-MAC-SYS-8016", "입력 볼륨 복원 실패 — 마이크 음소거 해제 불가")
            return false
        }
        Logger.info("SystemActionExecutor", "마이크 음소거 해제 — 입력 볼륨 \(percent(restore)) 복원")
        return true
    }

    /// main element 우선, 없으면 채널 1·2 평균 (구형/USB 마이크).
    private static func readInputVolume(device: AudioDeviceID) -> Float? {
        if let value = readVolume(device: device, element: mainElement) {
            return value
        }
        guard let left = readVolume(device: device, element: 1) else { return nil }
        let right = readVolume(device: device, element: 2) ?? left
        return (left + right) / 2
    }

    @discardableResult
    private static func writeInputVolume(device: AudioDeviceID, value: Float) -> Bool {
        if writeVolume(device: device, element: mainElement, value: value) {
            return true
        }
        // main element가 없는 장치는 채널별로 쓴다. 한 채널이라도 성공하면 음소거 목적은 달성한다.
        let left = writeVolume(device: device, element: 1, value: value)
        let right = writeVolume(device: device, element: 2, value: value)
        return left || right
    }

    // MARK: - 저수준

    private static func volumeAddress(element: AudioObjectPropertyElement) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioDevicePropertyScopeInput,
            mElement: element
        )
    }

    private static func readVolume(device: AudioDeviceID, element: AudioObjectPropertyElement) -> Float? {
        var address = volumeAddress(element: element)
        guard AudioObjectHasProperty(device, &address) else { return nil }
        var value = Float32(0)
        var size = UInt32(MemoryLayout<Float32>.size)
        guard AudioObjectGetPropertyData(device, &address, 0, nil, &size, &value) == noErr,
              value.isFinite else { return nil }
        return min(max(value, 0), 1)
    }

    @discardableResult
    private static func writeVolume(
        device: AudioDeviceID,
        element: AudioObjectPropertyElement,
        value: Float
    ) -> Bool {
        var address = volumeAddress(element: element)
        guard AudioObjectHasProperty(device, &address) else { return false }
        var settable = DarwinBoolean(false)
        guard AudioObjectIsPropertySettable(device, &address, &settable) == noErr, settable.boolValue else {
            return false
        }
        var v = Float32(value)
        let size = UInt32(MemoryLayout<Float32>.size)
        return AudioObjectSetPropertyData(device, &address, 0, nil, size, &v) == noErr
    }

    private static func percent(_ value: Float) -> String {
        "\(Int((value * 100).rounded()))%"
    }
}
