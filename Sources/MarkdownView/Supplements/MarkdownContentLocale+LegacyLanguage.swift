import Foundation

extension MarkdownContentLocale {
    /// Folds a locale identifier the way `normalizedLanguage(_:)` folds a `Locale.Language`,
    /// for systems before iOS 16 and Mac Catalyst 16, which have no `Locale.Language`.
    ///
    /// It reads the components through `NSLocale`, whose keys are not deprecated on any platform,
    /// and stands in for `Locale.Language.maximalIdentifier` with the script CLDR's likely
    /// subtags give Chinese written without one.
    static func normalizedLanguage(localeIdentifier: String) -> String {
        let components = NSLocale.components(fromLocaleIdentifier: localeIdentifier)
        let languageCode = components[NSLocale.Key.languageCode.rawValue]
        if languageCode == "ja" { return "ja" }
        if languageCode == "ko" { return "ko" }
        guard languageCode == "zh" else { return "zh-Hans" }
        let regionCode = components[NSLocale.Key.countryCode.rawValue]
        let scriptCode = components[NSLocale.Key.scriptCode.rawValue] ?? likelyChineseScriptCode(regionCode: regionCode)
        guard scriptCode == "Hant" else { return "zh-Hans" }
        guard let regionCode, regionCode != "TW" else { return "zh-Hant" }
        return "zh-Hant-\(regionCode)"
    }

    /// The script CLDR's likely subtags assign to Chinese with no explicit script:
    /// Traditional in Taiwan, Hong Kong and Macao, Simplified everywhere else.
    private static func likelyChineseScriptCode(regionCode: String?) -> String {
        switch regionCode {
        case "TW", "HK", "MO": "Hant"
        default: "Hans"
        }
    }
}
