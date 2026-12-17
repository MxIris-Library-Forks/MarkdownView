# About this fork

This fork of [Lakr233/MarkdownView](https://github.com/Lakr233/MarkdownView) lowers the deployment target from iOS 16 and Mac Catalyst 16 to **iOS 15 and Mac Catalyst 15**, for apps that still support them. Everything else follows upstream.

## What differs from upstream

- `Package.swift` declares `.iOS(.v15)` and `.macCatalyst(.v15)`.
- `MarkdownContentLocale` picks the language tag Core Text uses for CJK text with `Locale.Language` on iOS 16 and later, and with `normalizedLanguage(localeIdentifier:)` on iOS 15. The iOS 15 version reads the locale through `NSLocale` and gives the same result; `MarkdownLocaleLegacyLanguageTests` checks that the two agree.
- The SwiftUI wrapper's `sizeThatFits(_:uiView:context:)` is marked available from iOS 16, the release that introduced it.
- The test that calls `Locale.Language` directly is marked available from iOS 16, so the tests still compile for iOS 15.
- `MarkdownViewCatalog` builds its SwiftUI catalog on macOS only; on iOS it prints a notice. Its views need iOS 16, and a SwiftPM executable cannot run as an iOS app anyway. The `Example` project remains the iOS demo.
- `MarkdownViewBenchmark` times each case with `DispatchTime` instead of `ContinuousClock`, which needs iOS 16. Its output format is unchanged.
- `MarkdownParser(parsesMath:)` can turn math parsing off (it stays on by default). With it off, `$…$`, `$$…$$`, `\(…\)` and `\[…\]` are plain text, and the streamed tail never holds back on them. Spreadsheet formulas need this: upstream renders the `1:` in `=SUM($A$1:$A$10)` as inline math. `MathParsingOptionTests` covers it.
- swift-collections is required from 1.1.0 instead of 1.7.1, so apps that pin it to 1.1.x can resolve the package. The library only uses `OrderedDictionary`, which 1.1 already has.

## Behaviour on iOS 15 and Mac Catalyst 15

- The SwiftUI `MarkdownView` does not size itself to the proposed width. Use `MarkdownTextView` from UIKit instead.
- Selecting text in a table does not offer **Copy as Markdown**. Litext shows its selection menu through `UIMenuController` there, and custom items in that menu need `UIEditMenuInteraction`, which arrived in iOS 16. The system Copy still works.

## Syncing with upstream

Merge rather than rebase, so the published `main` never needs a force push:

```bash
git fetch upstream
git merge upstream/main
```

Then build the library and its tests for the lowest targets. A new iOS 16 API used upstream shows up as `is only available in iOS 16 or newer`. `Example.xcworkspace` at the root hides the package's `MarkdownView-Package` scheme from `xcodebuild`, so build from a copy without it:

```bash
rsync -a --exclude .git --exclude Example --exclude Example.xcworkspace --exclude .build ./ /tmp/MarkdownView-package-only/
cd /tmp/MarkdownView-package-only
xcodebuild build-for-testing -scheme MarkdownView-Package -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO
xcodebuild build-for-testing -scheme MarkdownView-Package -destination 'generic/platform=macOS,variant=Mac Catalyst' CODE_SIGNING_ALLOWED=NO
cd -
swift test --filter MarkdownLocale
```

Mark such a use `@available(iOS 16.0, macCatalyst 16.0, *)` or give it an iOS 15 fallback, then add it to the list above.
