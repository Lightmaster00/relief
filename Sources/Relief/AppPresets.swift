import Foundation

/// The equalizer as it was before an app's own preset took over, to go back to.
struct SavedEQ: Equatable {
    var presetID: String?
    var gains: [Float]
    var enabled: Bool
}

/// Applies an app's own equalizer preset while it plays, then puts back the one chosen by hand.
struct AppPresetSwitcher {
    enum Change: Equatable {
        case apply(presetID: String)
        case restore(SavedEQ)
    }

    /// Bundle identifier → preset id.
    var rules: [String: String] = [:]
    /// What to go back to; nil while no app's preset is applied.
    private(set) var base: SavedEQ?
    /// The preset applied for an app, to notice a change made by hand meanwhile.
    private(set) var applied: String?

    /// The app whose preset counts: among the apps playing that have one, the one in front, else the first.
    func ruledApp(playing: [String], frontmost: String?) -> String? {
        let candidates = playing.filter { rules[$0] != nil }
        if let frontmost, candidates.contains(frontmost) { return frontmost }
        return candidates.first
    }

    /// What to do now that `app` (or no app) has the say, the equalizer being `current`.
    mutating func update(app: String?, current: SavedEQ) -> Change? {
        // A preset chosen by hand meanwhile wins: it is not undone later.
        if applied != nil, current.presetID != applied {
            base = nil
            applied = nil
        }
        if let app, let preset = rules[app] {
            if applied == nil { base = current }
            applied = preset
            return current.presetID == preset && current.enabled ? nil : .apply(presetID: preset)
        }
        guard applied != nil, let back = base else { return nil }
        base = nil
        applied = nil
        return back == current ? nil : .restore(back)
    }
}

/// Presets shared as a file: `.reliefpresets`, JSON.
enum PresetFile {
    static let fileExtension = "reliefpresets"
    private struct Content: Codable {
        var app = "Relief"
        var version = 1
        var presets: [Entry]
    }
    private struct Entry: Codable {
        var name: String
        var gains: [Float]
    }

    static func encode(_ presets: [EQPreset]) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(Content(presets: presets.map { Entry(name: $0.name, gains: $0.gains) }))
    }

    /// The presets of a file, cleaned: a name of at most 40 characters, 10 finite gains within the range,
    /// a fresh id each. A file that is not a presets file throws.
    static func decode(_ data: Data, makeID: () -> String = { "custom.\(UUID().uuidString)" }) throws -> [EQPreset] {
        let content = try JSONDecoder().decode(Content.self, from: data)
        return content.presets.prefix(100).compactMap { entry in
            let name = String(entry.name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
            guard !name.isEmpty, entry.gains.count == SoundSettings.bandCount else { return nil }
            let gains = entry.gains.map { g -> Float in
                g.isFinite ? min(max((g * 2).rounded() / 2, SoundSettings.bandRange.lowerBound), SoundSettings.bandRange.upperBound) : 0
            }
            return EQPreset(id: makeID(), name: name, gains: gains, isCustom: true)
        }
    }

    /// Imported presets next to existing ones: a name already used gets " 2", " 3"…
    static func merged(_ imported: [EQPreset], into existing: [EQPreset]) -> [EQPreset] {
        var names = Set(existing.map(\.name))
        return imported.map { preset in
            var p = preset
            var n = 2
            while names.contains(p.name) {
                p.name = "\(String(preset.name.prefix(36))) \(n)"
                n += 1
            }
            names.insert(p.name)
            return p
        }
    }
}
