import XCTest
@testable import Relief

final class PresetTests: XCTestCase {
    private let mine = SavedEQ(presetID: "rock", gains: [5, 4, 3, 1, -1, -1, 1, 3, 4, 5], enabled: true)
    private func eq(_ id: String?) -> SavedEQ { SavedEQ(presetID: id, gains: [], enabled: true) }

    func testAnAppsPresetWhileItPlaysThenMineAgain() {
        var s = AppPresetSwitcher()
        s.rules = ["com.spotify.client": "bass"]
        XCTAssertEqual(s.update(app: "com.spotify.client", current: mine), .apply(presetID: "bass"))
        // Still playing: nothing to do.
        XCTAssertNil(s.update(app: "com.spotify.client", current: eq("bass")))
        // Stopped: my preset, with its exact gains, comes back.
        XCTAssertEqual(s.update(app: nil, current: eq("bass")), .restore(mine))
        XCTAssertNil(s.update(app: nil, current: mine))
    }

    func testAPresetChosenByHandIsNotUndone() {
        var s = AppPresetSwitcher()
        s.rules = ["tv.plex": "movie"]
        XCTAssertEqual(s.update(app: "tv.plex", current: mine), .apply(presetID: "movie"))
        // Chosen by hand while Plex plays.
        XCTAssertNil(s.update(app: nil, current: eq("vocal")))
    }

    func testFromOneAppToAnotherKeepsWhatToGoBackTo() {
        var s = AppPresetSwitcher()
        s.rules = ["a": "bass", "b": "vocal"]
        XCTAssertEqual(s.update(app: "a", current: mine), .apply(presetID: "bass"))
        XCTAssertEqual(s.update(app: "b", current: eq("bass")), .apply(presetID: "vocal"))
        XCTAssertEqual(s.update(app: nil, current: eq("vocal")), .restore(mine))
    }

    func testTheAppInFrontWinsAmongThoseWithAPreset() {
        var s = AppPresetSwitcher()
        s.rules = ["a": "bass", "b": "vocal"]
        XCTAssertEqual(s.ruledApp(playing: ["x", "a", "b"], frontmost: "b"), "b")
        XCTAssertEqual(s.ruledApp(playing: ["x", "a", "b"], frontmost: "x"), "a")
        XCTAssertNil(s.ruledApp(playing: ["x"], frontmost: "a"))
    }

    func testPresetFilesRoundTripAndAreCleaned() throws {
        let presets = [EQPreset(id: "custom.1", name: "Soirée", gains: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10], isCustom: true)]
        var n = 0
        let back = try PresetFile.decode(PresetFile.encode(presets)) { n += 1; return "id\(n)" }
        XCTAssertEqual(back, [EQPreset(id: "id1", name: "Soirée", gains: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10], isCustom: true)])

        let messy = Data(#"{"app":"Relief","version":1,"presets":[{"name":"  Fort  ","gains":[40,-40,0.3,0,0,0,0,0,0,0]},{"name":"","gains":[0,0,0,0,0,0,0,0,0,0]},{"name":"Court","gains":[1,2]}]}"#.utf8)
        let cleaned = try PresetFile.decode(messy)
        XCTAssertEqual(cleaned.map(\.name), ["Fort"])
        XCTAssertEqual(cleaned.first?.gains.prefix(3), [12, -12, 0.5])
        XCTAssertThrowsError(try PresetFile.decode(Data("not json".utf8)))
    }

    func testImportedNamesDoNotClash() {
        let existing = [EQPreset(id: "x", name: "Soirée", gains: [], isCustom: true)]
        let imported = [EQPreset(id: "a", name: "Soirée", gains: [], isCustom: true), EQPreset(id: "b", name: "Soirée", gains: [], isCustom: true)]
        XCTAssertEqual(PresetFile.merged(imported, into: existing).map(\.name), ["Soirée 2", "Soirée 3"])
    }
}
