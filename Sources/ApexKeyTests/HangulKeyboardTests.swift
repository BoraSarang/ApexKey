import XCTest
@testable import ApexKey

/// 두벌식 자판 오타 보정 (HangulKeyboard) 단위 테스트
final class HangulKeyboardTests: XCTestCase {

    // MARK: - 영문 키 → 한글

    func testLatinToHangulComposesSyllables() {
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "rk"), "가")
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "rkr"), "각")
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "dus"), "연")
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "dusfkrcj"), "연락처")
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "gksrmf"), "한글")
    }

    func testLatinToHangulKeepsIncompleteTail() {
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "d"), "ㅇ")
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "du"), "여")
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "dus"), "연")
    }

    func testLatinToHangulMovesFinalBeforeVowel() {
        // 각 + ㅏ → 가가 (종성이 다음 음절 초성으로 이동)
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "rkrj"), "가거")
        // 갃 + ㅏ → 각사 (겹받침 갈라짐)
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "rkrtk"), "각사")
    }

    func testLatinToHangulHandlesShiftAndCapsLock() {
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "Rk"), "까")
        XCTAssertEqual(HangulKeyboard.hangul(fromLatin: "DUS"), "연")
    }

    // MARK: - 한글 → 영문 키

    func testHangulToLatinDecomposesSyllables() {
        XCTAssertEqual(HangulKeyboard.latin(fromHangul: "연락처"), "dusfkrcj")
        XCTAssertEqual(HangulKeyboard.latin(fromHangul: "한글"), "gksrmf")
        XCTAssertEqual(HangulKeyboard.latin(fromHangul: "사파리"), "tkvkfl")
    }

    func testHangulToLatinHandlesCompatibilityJamo() {
        // 영문 키를 한글 입력 상태로 친 경우: safari → ㄴㅁㄹㅁㄱㅑ
        XCTAssertEqual(HangulKeyboard.latin(fromHangul: "ㄴㅁㄹㅁㄱㅑ"), "safari")
        XCTAssertEqual(HangulKeyboard.latin(fromHangul: "ㅇㅕㄴ"), "dus")
    }

    func testHangulToLatinPassesNonHangulThrough() {
        XCTAssertEqual(HangulKeyboard.latin(fromHangul: "연락처 Pro"), "dusfkrcj pro")
    }

    // MARK: - 질의 변환

    func testQueryVariantsPrioritizesOriginal() {
        let variants = HangulKeyboard.queryVariants("dus")
        XCTAssertEqual(variants.first, "dus")
        XCTAssertTrue(variants.contains("연"))
    }

    func testQueryVariantsBothDirections() {
        XCTAssertTrue(HangulKeyboard.queryVariants("dus").contains("연"))
        XCTAssertTrue(HangulKeyboard.queryVariants("연락처").contains("dusfkrcj"))
        XCTAssertTrue(HangulKeyboard.queryVariants("ㄴㅁㄹㅁㄱㅑ").contains("safari"))
        XCTAssertTrue(HangulKeyboard.queryVariants("ㅇㅕㄴ").contains("연"))
    }

    func testQueryVariantsDeduplicatesAndSkipsEmpty() {
        XCTAssertEqual(HangulKeyboard.queryVariants("   "), [])
        // 변환 결과가 원문과 같으면 중복 추가하지 않는다.
        XCTAssertEqual(HangulKeyboard.queryVariants("!@#"), ["!@#"])
    }

    func testQueryVariantsSkipsSingleJamoNoise() {
        // 단일 키 → 단일 자모는 초성 매칭이 지나치게 넓어져 보조 질의에서 제외한다.
        XCTAssertEqual(HangulKeyboard.queryVariants("d"), ["d"])
        XCTAssertEqual(HangulKeyboard.queryVariants("ㄴ"), ["ㄴ"])
        // 완성형 음절이 만들어지는 두 키부터는 보조 질의로 사용한다.
        XCTAssertTrue(HangulKeyboard.queryVariants("du").contains("여"))
    }

    func testQueryVariantsMixedTextDoesNotProduceNonsenseHangul() {
        // 한글이 섞인 질의는 영→한 변환을 시도하지 않는다 (예: `pro` → `페개`).
        let variants = HangulKeyboard.queryVariants("연락처 pro")
        XCTAssertEqual(variants.first, "연락처 pro")
        XCTAssertTrue(variants.contains("dusfkrcj pro"))
        XCTAssertFalse(variants.contains { $0.contains("페개") })
    }
}
