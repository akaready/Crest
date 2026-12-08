import Foundation
import XCTest

@testable import Crest

@MainActor
final class BrowserLibraryButtonPlacementTests: XCTestCase {
    func testLibraryButtonLocationKeepsItsChoiceAndFallsBackToTheDefault() throws {
        let name = "crest-test-library-button-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let key = BrowserDeviceAppearanceStore.libraryButtonLocationKey

        XCTAssertEqual(BrowserDeviceAppearanceStore(defaults: defaults).libraryButtonLocation, .bottom)

        defaults.set("a-location-this-build-lacks", forKey: key)
        let store = BrowserDeviceAppearanceStore(defaults: defaults)
        XCTAssertEqual(store.libraryButtonLocation, BrowserLookAndFeelDefaults.libraryButtonLocation)

        store.libraryButtonLocation = .topBar
        XCTAssertEqual(BrowserDeviceAppearanceStore(defaults: defaults).libraryButtonLocation, .topBar)

        store.libraryButtonLocation = BrowserLookAndFeelDefaults.libraryButtonLocation
        XCTAssertEqual(BrowserDeviceAppearanceStore(defaults: defaults).libraryButtonLocation, .bottom)
    }
}
