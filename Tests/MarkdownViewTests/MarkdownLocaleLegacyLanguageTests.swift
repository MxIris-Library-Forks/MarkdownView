import Foundation
@testable import MarkdownView
import Testing

private let foldedIdentifiers: [(String, String)] = [
    ("zh", "zh-Hans"), ("zh_CN", "zh-Hans"), ("zh_SG", "zh-Hans"), ("zh-Hans", "zh-Hans"),
    ("zh-Hans-CN", "zh-Hans"), ("zh-Hans_HK", "zh-Hans"), ("zh_CN@calendar=chinese", "zh-Hans"),
    ("zh-Hant", "zh-Hant"), ("zh_TW", "zh-Hant"), ("zh-Hant-TW", "zh-Hant"),
    ("zh-Hant_US", "zh-Hant-US"), ("zh_HK", "zh-Hant-HK"), ("zh_MO", "zh-Hant-MO"),
    ("ja", "ja"), ("ja_JP", "ja"), ("ko", "ko"), ("ko_KR", "ko"),
    ("en_US", "zh-Hans"), ("jam", "zh-Hans"), ("kok", "zh-Hans"), ("", "zh-Hans"),
]

private let otherSpellings = [
    "zh_Hant_HK", "zh_Hans_MO", "zh_Hant", "zh-TW", "zh-HK", "zh-Hant-CN", "yue_HK", "ja_TW", "ko_CN",
]

@MainActor
struct MarkdownLocaleLegacyLanguageTests {
    @Test(arguments: foldedIdentifiers)
    func `The pre-iOS 16 fold folds a locale by its language, script and region`(identifier: String, expected: String) {
        #expect(MarkdownContentLocale.normalizedLanguage(localeIdentifier: identifier) == expected)
    }

    @available(iOS 16.0, macCatalyst 16.0, *)
    @Test(arguments: foldedIdentifiers.map(\.0) + otherSpellings)
    func `The pre-iOS 16 fold agrees with the Locale.Language fold`(identifier: String) {
        #expect(MarkdownContentLocale.normalizedLanguage(localeIdentifier: identifier) == MarkdownContentLocale.normalizedLanguage(Locale(identifier: identifier).language))
    }
}
