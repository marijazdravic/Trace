//
//  SharedLocalizationTestHelpers.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 29.12.2026..
//

import Foundation
import Testing

func assertLocalizedKeyAndValuesExist(
    in presentationBundle: Bundle,
    _ table: String,
    sourceLocation: SourceLocation = #_sourceLocation
) throws {
    let localizationBundles = try allLocalizationBundles(in: presentationBundle, sourceLocation: sourceLocation)
    let localizedStringKeys = try allLocalizedStringKeys(in: localizationBundles, table: table, sourceLocation: sourceLocation)
    try #require(!localizedStringKeys.isEmpty, sourceLocation: sourceLocation)

    for (bundle, localization) in localizationBundles {
        for key in localizedStringKeys.sorted() {
            let localizedString = bundle.localizedString(forKey: key, value: nil, table: table)

            #expect(
                localizedString != key,
                "Missing \(localization) localized string for key: '\(key)' in table: '\(table)'",
                sourceLocation: sourceLocation
            )
        }
    }
}

private typealias LocalizedBundle = (bundle: Bundle, localization: String)

private func allLocalizationBundles(in bundle: Bundle, sourceLocation: SourceLocation) throws -> [LocalizedBundle] {
    try bundle.localizations.map { localization in
        let path = try #require(bundle.path(forResource: localization, ofType: "lproj"), sourceLocation: sourceLocation)
        let localizedBundle = try #require(Bundle(path: path), sourceLocation: sourceLocation)
        return (localizedBundle, localization)
    }
}

private func allLocalizedStringKeys(
    in bundles: [LocalizedBundle],
    table: String,
    sourceLocation: SourceLocation
) throws -> Set<String> {
    try bundles.reduce(into: []) { keys, current in
        let url = try #require(current.bundle.url(forResource: table, withExtension: "strings"), sourceLocation: sourceLocation)
        let strings = try #require(NSDictionary(contentsOf: url) as? [String: String], sourceLocation: sourceLocation)
        keys.formUnion(strings.keys)
    }
}
