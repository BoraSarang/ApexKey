import Foundation

/// 두벌식 자판 오타 보정.
/// 영문 키로 입력한 문자열을 한글로, 한글을 영문 키 입력으로 변환한다.
/// 런처·앱 검색에서 원 질의가 매칭되지 않을 때 보조 질의를 만드는 데 쓴다.
/// (예: `dus` → `연`, `연락처` → `dusfkrcj`)
enum HangulKeyboard {
    // MARK: - 자판 매핑

    /// 두벌식 QWERTY → 호환 자모. Shift 키는 쌍자음·ㅒ·ㅖ.
    private static let latinToJamo: [Character: Character] = [
        "q": "ㅂ", "w": "ㅈ", "e": "ㄷ", "r": "ㄱ", "t": "ㅅ",
        "y": "ㅛ", "u": "ㅕ", "i": "ㅑ", "o": "ㅐ", "p": "ㅔ",
        "a": "ㅁ", "s": "ㄴ", "d": "ㅇ", "f": "ㄹ", "g": "ㅎ",
        "h": "ㅗ", "j": "ㅓ", "k": "ㅏ", "l": "ㅣ",
        "z": "ㅋ", "x": "ㅌ", "c": "ㅊ", "v": "ㅍ",
        "b": "ㅠ", "n": "ㅜ", "m": "ㅡ",
        "Q": "ㅃ", "W": "ㅉ", "E": "ㄸ", "R": "ㄲ", "T": "ㅆ",
        "O": "ㅒ", "P": "ㅖ",
    ]

    /// 겹모음 → 두 키 입력.
    private static let compoundVowelKeys: [Character: String] = [
        "ㅘ": "hk", "ㅙ": "ho", "ㅚ": "hl",
        "ㅝ": "nj", "ㅞ": "np", "ㅟ": "nl", "ㅢ": "ml",
    ]

    /// 겹받침 → 두 키 입력.
    private static let compoundFinalKeys: [Character: String] = [
        "ㄳ": "rt", "ㄵ": "sw", "ㄶ": "sg", "ㄺ": "fr", "ㄻ": "fa",
        "ㄼ": "fq", "ㄽ": "ft", "ㄾ": "fx", "ㄿ": "fv", "ㅀ": "fg", "ㅄ": "qt",
    ]

    private static let jamoToLatin: [Character: String] = {
        var map: [Character: String] = [:]
        for (latin, jamo) in latinToJamo {
            map[jamo] = String(latin)
        }
        for (jamo, keys) in compoundVowelKeys { map[jamo] = keys }
        for (jamo, keys) in compoundFinalKeys { map[jamo] = keys }
        return map
    }()

    // MARK: - 조합 테이블

    private static let initials: [Character] = Array("ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ")
    private static let medials: [Character] = Array("ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ")
    /// 종성 27자 (인덱스는 유니코드 순서대로 1부터).
    private static let finals: [Character] = Array("ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ")

    private static let initialIndex: [Character: Int] = Dictionary(
        uniqueKeysWithValues: initials.enumerated().map { ($0.element, $0.offset) }
    )
    private static let medialIndex: [Character: Int] = Dictionary(
        uniqueKeysWithValues: medials.enumerated().map { ($0.element, $0.offset) }
    )
    private static let finalIndex: [Character: Int] = Dictionary(
        uniqueKeysWithValues: finals.enumerated().map { ($0.element, $0.offset + 1) }
    )
    private static let finalSet = Set(finals)

    /// 겹모음 조합: ㅗ+ㅏ → ㅘ 등.
    private static let compoundMedial: [String: Character] = [
        "ㅗㅏ": "ㅘ", "ㅗㅐ": "ㅙ", "ㅗㅣ": "ㅚ",
        "ㅜㅓ": "ㅝ", "ㅜㅔ": "ㅞ", "ㅜㅣ": "ㅟ",
        "ㅡㅣ": "ㅢ",
    ]

    /// 겹받침 조합: ㄱ+ㅅ → ㄳ 등.
    private static let compoundFinal: [String: Character] = [
        "ㄱㅅ": "ㄳ", "ㄴㅈ": "ㄵ", "ㄴㅎ": "ㄶ",
        "ㄹㄱ": "ㄺ", "ㄹㅁ": "ㄻ", "ㄹㅂ": "ㄼ", "ㄹㅅ": "ㄽ",
        "ㄹㅌ": "ㄾ", "ㄹㅍ": "ㄿ", "ㄹㅎ": "ㅀ", "ㅂㅅ": "ㅄ",
    ]

    /// 쌍자음 조합: ㄱ+ㄱ → ㄲ 등 (모음이 뒤따르면 초성이 된다).
    private static let doubleInitial: [String: Character] = [
        "ㄱㄱ": "ㄲ", "ㄷㄷ": "ㄸ", "ㅂㅂ": "ㅃ", "ㅅㅅ": "ㅆ", "ㅈㅈ": "ㅉ",
    ]

    /// 겹받침이 모음 앞에서 갈라질 때 (앞은 종성, 뒤는 다음 초성).
    private static let finalSplit: [Character: (Character, Character)] = [
        "ㄳ": ("ㄱ", "ㅅ"), "ㄵ": ("ㄴ", "ㅈ"), "ㄶ": ("ㄴ", "ㅎ"),
        "ㄺ": ("ㄹ", "ㄱ"), "ㄻ": ("ㄹ", "ㅁ"), "ㄼ": ("ㄹ", "ㅂ"),
        "ㄽ": ("ㄹ", "ㅅ"), "ㄾ": ("ㄹ", "ㅌ"), "ㄿ": ("ㄹ", "ㅍ"),
        "ㅀ": ("ㄹ", "ㅎ"), "ㅄ": ("ㅂ", "ㅅ"),
    ]

    // MARK: - 공개 변환

    /// 영문 키 입력을 한글로 조합한다. 미완성 음절은 자모로 남긴다.
    /// `d` → `ㅇ`, `du` → `여`, `dus` → `연`.
    static func hangul(fromLatin text: String) -> String {
        let jamos = text.map { ch -> Character in
            if let jamo = latinToJamo[ch] { return jamo }
            // Caps Lock 등으로 대문자가 섞여도 기본 자모로 되돌린다.
            if ch.isASCII, let lower = ch.lowercased().first, let jamo = latinToJamo[lower] {
                return jamo
            }
            return ch
        }
        return compose(jamos)
    }

    /// 한글 음절·자모를 두벌식 영문 키 입력으로 되돌린다.
    /// `연락처` → `dusfkrcj`, `ㄴㅁㄹㅁㄱㅑ` → `safari`.
    static func latin(fromHangul text: String) -> String {
        var out = ""
        for ch in text {
            if let (cho, jung, jong) = decompose(ch) {
                out += jamoToLatin[cho] ?? String(cho)
                out += jamoToLatin[jung] ?? String(jung)
                if let jong {
                    out += jamoToLatin[jong] ?? String(jong)
                }
            } else if let keys = jamoToLatin[ch] {
                out += keys
            } else if ch.isASCII, ch.isLetter {
                out += ch.lowercased()
            } else {
                out.append(ch)
            }
        }
        return out
    }

    /// 원 질의 + 자판 변환 질의(영→한, 한→영, 자모 조합)를 중복 없이 돌려준다.
    /// 원 질의를 항상 첫 번째에 두어 기존 검색 결과가 우선하도록 한다.
    static func queryVariants(_ query: String) -> [String] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        var result = [trimmed]
        var hasLatin = false
        var hasHangul = false
        for ch in trimmed {
            if ch.isASCII, ch.isLetter { hasLatin = true }
            if ch.unicodeScalars.contains(where: isHangulScalar) { hasHangul = true }
        }

        if hasLatin, !hasHangul {
            let converted = hangul(fromLatin: trimmed)
            // 단일 자모(예: `d` → `ㅇ`)까지 보조 질의로 쓰면 초성 매칭이 과도하게 넓어지므로
            // 완성형 음절이 하나 이상 나온 경우만 보조 질의로 인정한다.
            if converted.contains(where: isSyllable) {
                append(converted, to: &result)
            }
        }
        if hasHangul {
            let latinKeys = latin(fromHangul: trimmed)
            // 한 글자 자모(`ㄴ` → `s`)는 원래 초성 검색 의도일 가능성이 커서 제외한다.
            if latinKeys.filter({ $0.isASCII && $0.isLetter }).count >= 2 {
                append(latinKeys, to: &result)
            }
            let jamoOnly = trimmed.filter(isCompatibilityJamo)
            if !jamoOnly.isEmpty {
                append(compose(Array(jamoOnly)), to: &result)
            }
        }
        return result
    }

    // MARK: - 내부 조합

    /// 자모 시퀀스를 음절로 조합한다. 마지막 음절이 미완성이면 자모로 남긴다.
    private static func compose(_ jamos: [Character]) -> String {
        var out = ""
        var cho: Character?
        var jung: Character?
        var jong: Character?

        func emit() {
            if let c = cho {
                if let j = jung {
                    if let syllable = syllable(c, j, jong) { out.append(syllable) }
                } else {
                    out.append(c)
                }
            } else if let j = jung {
                out.append(j)
            }
            cho = nil
            jung = nil
            jong = nil
        }

        for jamo in jamos {
            if medials.contains(jamo) {
                if let j = jong {
                    // 종성은 다음 음절의 초성으로 넘어간다 (각 + ㅏ → 가가).
                    jong = nil
                    if let c = cho, let m = jung {
                        if let split = finalSplit[j] {
                            if let syllable = syllable(c, m, split.0) { out.append(syllable) }
                            cho = split.1
                        } else {
                            if let syllable = syllable(c, m, nil) { out.append(syllable) }
                            cho = j
                        }
                        jung = jamo
                    } else {
                        emit()
                        jung = jamo
                    }
                } else if let m = jung {
                    if let compound = compoundMedial[String([m, jamo])] {
                        jung = compound
                    } else {
                        emit()
                        jung = jamo
                    }
                } else {
                    jung = jamo
                }
            } else if initials.contains(jamo) {
                if let j = jong {
                    if let compound = compoundFinal[String([j, jamo])] {
                        jong = compound
                    } else {
                        emit()
                        cho = jamo
                    }
                } else if jung != nil {
                    if cho != nil, finalSet.contains(jamo) {
                        jong = jamo
                    } else {
                        emit()
                        cho = jamo
                    }
                } else if let c = cho {
                    if let double = doubleInitial[String([c, jamo])] {
                        cho = double
                    } else {
                        emit()
                        cho = jamo
                    }
                } else {
                    cho = jamo
                }
            } else {
                emit()
                out.append(jamo)
            }
        }
        emit()
        return out
    }

    private static func syllable(_ cho: Character, _ jung: Character, _ jong: Character?) -> Character? {
        guard let choIndex = initialIndex[cho], let jungIndex = medialIndex[jung] else { return nil }
        let jongIndex = jong.flatMap { finalIndex[$0] } ?? 0
        let value = 0xAC00 + (choIndex * 21 + jungIndex) * 28 + jongIndex
        guard let scalar = UnicodeScalar(UInt32(value)) else { return nil }
        return Character(scalar)
    }

    private static func decompose(_ ch: Character) -> (Character, Character, Character?)? {
        guard ch.unicodeScalars.count == 1, let scalar = ch.unicodeScalars.first else { return nil }
        let value = Int(scalar.value)
        guard value >= 0xAC00, value <= 0xD7A3 else { return nil }
        let index = value - 0xAC00
        let cho = initials[index / (21 * 28)]
        let jung = medials[(index % (21 * 28)) / 28]
        let jongIndex = index % 28
        return (cho, jung, jongIndex == 0 ? nil : finals[jongIndex - 1])
    }

    // MARK: - 문자 판별

    private static func isHangulScalar(_ scalar: Unicode.Scalar) -> Bool {
        let value = scalar.value
        return (0xAC00...0xD7A3).contains(value)
            || (0x3131...0x318E).contains(value)
            || (0x1100...0x11FF).contains(value)
    }

    private static func isSyllable(_ ch: Character) -> Bool {
        guard let scalar = ch.unicodeScalars.first, ch.unicodeScalars.count == 1 else { return false }
        return (0xAC00...0xD7A3).contains(scalar.value)
    }

    private static func isCompatibilityJamo(_ ch: Character) -> Bool {
        guard let scalar = ch.unicodeScalars.first, ch.unicodeScalars.count == 1 else { return false }
        return (0x3131...0x318E).contains(scalar.value) && (initials.contains(ch) || medials.contains(ch))
    }

    private static func append(_ candidate: String, to list: inout [String]) {
        guard !candidate.isEmpty, !list.contains(candidate) else { return }
        list.append(candidate)
    }
}
