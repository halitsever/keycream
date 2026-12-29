import Foundation

/** A Mechvibes `config.json`, in the classic format (`defines`) or the one Mechvibes 3 writes (`definitions`). */
struct SoundPackConfig: Decodable {
    struct Span: Hashable {
        let startMs: Double
        let endMs: Double
    }

    /** What one key press plays: a whole file, or a part of a longer recording. */
    struct Clip: Hashable {
        let file: String
        var span: Span?
    }

    let name: String
    let recommendedVolume: Double
    /** Clips by scan code. A key with several plays a random one each time. */
    let clips: [String: [Clip]]
    /** For keys without clips of their own. Empty in packs that leave those keys silent. */
    let fallback: [Clip]

    var files: Set<String> { Set((clips.values.joined() + fallback).map(\.file)) }

    private enum CodingKeys: String, CodingKey {
        case name, sound, soundup, defines, definitions, defs, options
        case keyDefineType = "key_define_type"
        case recommendedVolume = "recommended_volume"
        case definitionMethod = "definition_method"
        case audioFile = "audio_file"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        var volume = try? container.decode(Double.self, forKey: .recommendedVolume)

        if container.contains(.defines) {
            let isMulti = (try? container.decode(String.self, forKey: .keyDefineType)) == "multi"
            let sound = (try? container.decode(String.self, forKey: .sound)) ?? ""
            clips = try container.decode([String: ClassicDefinition].self, forKey: .defines)
                .filter { !$0.key.hasSuffix("-up") }
                .mapValues { definition in
                    switch definition {
                    case let .file(name) where isMulti: Self.expand(name)
                    case let .span(span) where !isMulti && !sound.isEmpty: [Clip(file: sound, span: span)]
                    default: []
                    }
                }
                .filter { !$0.value.isEmpty }
            // Only packs with release sounds use `sound` for every key they don't list.
            fallback = isMulti && container.contains(.soundup) ? Self.expand(sound) : []
        } else {
            let isMulti = (try? container.decode(String.self, forKey: .definitionMethod)) == "multi"
            let audioFile = try? container.decode(String.self, forKey: .audioFile)
            let definitions = try container.decode(
                [String: ModernDefinition].self, forKey: container.contains(.definitions) ? .definitions : .defs
            )
            var clips: [String: [Clip]] = [:]
            for (key, definition) in definitions {
                guard let code = KeyCodeMap.mechvibesCode(named: key) else { continue }
                let found = definition.clips(isMulti: isMulti, audioFile: audioFile)
                if !found.isEmpty { clips[code] = found }
            }
            self.clips = clips
            fallback = []
            volume = (try? container.decode(Options.self, forKey: .options))?.recommendedVolume ?? volume
        }
        recommendedVolume = min(max(volume ?? 1, 0), 2)
    }

    /** `press_{0-4}.mp3` stands for five recordings of the same key. */
    private static func expand(_ name: String) -> [Clip] {
        guard let match = name.firstMatch(of: #/\{(\d+)-(\d+)\}/#),
              let first = Int(match.1), let last = Int(match.2), first <= last, last - first < 100 else {
            return name.isEmpty ? [] : [Clip(file: name)]
        }
        return (first...last).map { Clip(file: name.replacingCharacters(in: match.range, with: String($0))) }
    }

    private enum ClassicDefinition: Decodable {
        case file(String)
        case span(Span)
        /** Packs write null for a silent key. */
        case none

        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let name = try? container.decode(String.self) {
                self = .file(name)
            } else if let values = try? container.decode([Double].self), values.count == 2, values[1] > 0 {
                self = .span(Span(startMs: values[0], endMs: values[0] + values[1]))
            } else {
                self = .none
            }
        }
    }

    private struct ModernDefinition: Decodable {
        struct Variant: Decodable {
            let timing: [[Double]]
        }

        let audioFile: String?
        let timing: [[Double]]?
        let variants: [Variant]?

        enum CodingKeys: String, CodingKey {
            case timing, variants
            case audioFile = "audio_file"
        }

        func clips(isMulti: Bool, audioFile shared: String?) -> [Clip] {
            let own = isMulti ? audioFile.flatMap { $0.isEmpty ? nil : $0 } : nil
            guard let file = own ?? shared, !file.isEmpty else { return [] }
            guard let timing else { return isMulti ? [Clip(file: file)] : [] }
            let timings = [timing] + (isMulti ? [] : (variants ?? []).map(\.timing))
            return timings.compactMap { press(in: $0).map { Clip(file: file, span: $0) } }
        }

        /** A second part is the release. Where it follows right on, the press was cut in half and is played whole. */
        private func press(in timing: [[Double]]) -> Span? {
            guard (1...2).contains(timing.count), timing.allSatisfy({ $0.count == 2 }) else { return nil }
            let isCutInHalf = timing.count == 2 && abs(timing[1][0] - timing[0][1]) < 1
            let end = isCutInHalf ? timing[1][1] : timing[0][1]
            return end > timing[0][0] ? Span(startMs: timing[0][0], endMs: end) : nil
        }
    }

    private struct Options: Decodable {
        let recommendedVolume: Double?

        enum CodingKeys: String, CodingKey {
            case recommendedVolume = "recommended_volume"
        }
    }
}

struct SoundPack {
    /** The folder name, stable across launches and used to remember the selection. */
    let id: String
    let directory: URL
    let config: SoundPackConfig

    /** Added by the user, so it can also be removed. */
    var isImported: Bool { id.hasPrefix(Self.importedPrefix) }

    enum Feel: Int, CaseIterable {
        case linear, tactile, clicky

        var titleKey: String { ["feel_linear", "feel_tactile", "feel_clicky"][rawValue] }
    }

    /** How a known switch is named and drawn. Colors match the website's switch drawings. */
    struct Look {
        let brand: String
        let switchName: String
        let feel: Feel
        let housing: UInt32
        let stem: UInt32
        /** Crystal housings let the plate show through. */
        var isClear = false
        /** For a switch whose own name is someone's trademark. */
        var appStoreName: String?
    }

    /** Recording credits stay in THIRD_PARTY_NOTICES.md, so the menu only names the switch. */
    var name: String { brand.map { "\($0) \(switchName)" } ?? switchName }
    /** Menus list packs under their brand, so items there show only this part. */
    var switchName: String {
        guard let look else { return config.name }
        return Distribution.isAppStore ? look.appStoreName ?? look.switchName : look.switchName
    }
    /** App Review turns down apps that use other companies' names, so the App Store copy leaves them out. */
    var brand: String? { Distribution.isAppStore ? nil : look?.brand }
    /** nil for a pack KeyCream doesn't ship. */
    var look: Look? { Self.looks[id] }

    static let defaultID = "NovelKeys-cream"
    static let importedPrefix = "imported-"

    /** Outside the app, since an update replaces the app and a change inside it breaks its signature. */
    static let importedFolder = URL.applicationSupportDirectory.appending(path: "KeyCream/SoundPacks", directoryHint: .isDirectory)

    private static let looks: [String: Look] = [
        "NovelKeys-cream": Look(brand: "NovelKeys", switchName: "Cream", feel: .linear, housing: 0xE6D8BA, stem: 0xF6ECD6),
        "CherryMX-black-pbt": Look(brand: "Cherry MX", switchName: "Black (PBT)", feel: .linear, housing: 0x2B2A2C, stem: 0x141315),
        "CherryMX-red-pbt": Look(brand: "Cherry MX", switchName: "Red (PBT)", feel: .linear, housing: 0x2B2A2C, stem: 0xD8352D),
        "CherryMX-brown-pbt": Look(brand: "Cherry MX", switchName: "Brown (PBT)", feel: .tactile, housing: 0x2B2A2C, stem: 0x8B5632),
        "CherryMX-blue-pbt": Look(brand: "Cherry MX", switchName: "Blue (PBT)", feel: .clicky, housing: 0x2B2A2C, stem: 0x2F6FE0),
        "Everglide-crystal-purple": Look(brand: "Everglide", switchName: "Crystal Purple", feel: .tactile, housing: 0xB7A2EA, stem: 0x7A4BD8, isClear: true),
        "Everglide-oreo": Look(brand: "Everglide", switchName: "Oreo", feel: .tactile, housing: 0x1B1A1C, stem: 0xF1EFEA, appStoreName: "Cookie"),
    ]

    /** Packs by brand, brands sorted by name, then the user's own. By feel where brands aren't shown. */
    static func grouped(_ packs: [SoundPack]) -> [(title: String, packs: [SoundPack])] {
        let brands = Distribution.isAppStore ? groupedByFeel(packs) : Dictionary(grouping: packs.filter { !$0.isImported }) { $0.brand ?? $0.config.name }
            .map { (title: $0.key, packs: $0.value) }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        let imported = packs.filter(\.isImported)
        return imported.isEmpty ? brands : brands + [(title: Localization.string("packs_yours"), packs: imported)]
    }

    static func groupedByFeel(_ packs: [SoundPack]) -> [(title: String, packs: [SoundPack])] {
        Feel.allCases.compactMap { feel in
            let packs = packs.filter { $0.look?.feel == feel }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            return packs.isEmpty ? nil : (Localization.string(feel.titleKey), packs)
        }
    }

    /** The packs KeyCream ships and the ones the user added, sorted by display name. */
    static func all() -> [SoundPack] {
        let bundled = Bundle.main.resourceURL?.appendingPathComponent("SoundPacks")
        return [bundled, importedFolder].compactMap { $0 }.flatMap(packs(in:))
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    init(id: String, directory: URL) throws {
        let data = try Data(contentsOf: directory.appendingPathComponent("config.json"))
        self.id = id
        self.directory = directory
        config = try JSONDecoder().decode(SoundPackConfig.self, from: data)
    }

    /** nil when the name leads out of the pack's folder, which a pack from the internet could try. */
    func url(for file: String) -> URL? {
        guard !file.split(separator: "/").contains("..") else { return nil }
        let root = directory.resolvingSymlinksInPath().standardizedFileURL.path + "/"
        let url = directory.appendingPathComponent(file).resolvingSymlinksInPath().standardizedFileURL
        return url.path.hasPrefix(root) ? url : nil
    }

    private static func packs(in root: URL) -> [SoundPack] {
        let folders = (try? FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)) ?? []
        return folders.compactMap { folder in
            do {
                return try SoundPack(id: folder.lastPathComponent, directory: folder)
            } catch {
                print("Skipping sound pack \(folder.lastPathComponent): \(error)")
                return nil
            }
        }
    }
}
