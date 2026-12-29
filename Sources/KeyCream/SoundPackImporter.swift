import AVFoundation
import CryptoKit

/** Copies Mechvibes packs from a ZIP file or a folder into the user's own packs. */
enum SoundPackImporter {
    enum Failure: Error {
        case notFound, noSounds, oggUnsupported

        var messageKey: String {
            switch self {
            case .notFound: "pack_error_not_found"
            case .noSounds: "pack_error_no_sounds"
            case .oggUnsupported: "pack_error_ogg"
            }
        }
    }

    /** Adds every pack found, so a folder of packs works too. Throws only when none could be added. */
    static func install(from source: URL) async throws -> [SoundPack] {
        let fileManager = FileManager.default
        let staging = fileManager.temporaryDirectory.appendingPathComponent("KeyCream-\(UUID().uuidString)")
        try fileManager.createDirectory(at: staging, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: staging) }

        var root = source
        if (try? source.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) != true {
            root = staging.appendingPathComponent("unzipped")
            // In the App Store copy only the app itself may read the chosen file, not the unzip tool it starts.
            let zip = staging.appendingPathComponent("pack.zip")
            try fileManager.copyItem(at: source, to: zip)
            try await unzip(zip, into: root)
        }

        var installed: [SoundPack] = []
        var failure: Error = Failure.notFound
        for folder in packFolders(in: root) {
            do {
                installed.append(try install(folder: folder, staging: staging))
            } catch {
                print("Couldn't add sound pack \(folder.lastPathComponent): \(error)")
                failure = error is DecodingError ? Failure.notFound : error
            }
        }
        if installed.isEmpty { throw failure }
        return installed
    }

    /** Takes only the config and the sounds it names, so nothing else in a download reaches the disk. */
    private static func install(folder: URL, staging: URL) throws -> SoundPack {
        let fileManager = FileManager.default
        let config = folder.appendingPathComponent("config.json")
        // Adding the same pack again replaces it, and the folder name can't come from the pack itself.
        let digest = SHA256.hash(data: try Data(contentsOf: config)).prefix(8).map { String(format: "%02x", $0) }.joined()
        let id = SoundPack.importedPrefix + digest
        let pack = try SoundPack(id: id, directory: folder)
        let staged = staging.appendingPathComponent(id)

        var unreadable: [String] = []
        var copied = 0
        for file in pack.config.files {
            guard let source = pack.url(for: file), fileManager.fileExists(atPath: source.path) else { continue }
            guard (try? AVAudioFile(forReading: source)) != nil else {
                unreadable.append(source.pathExtension.lowercased())
                continue
            }
            let target = staged.appendingPathComponent(file)
            guard !fileManager.fileExists(atPath: target.path) else { continue }
            try fileManager.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
            try fileManager.copyItem(at: source, to: target)
            copied += 1
        }
        guard copied > 0 else { throw unreadable.contains("ogg") ? Failure.oggUnsupported : Failure.noSounds }
        try fileManager.copyItem(at: config, to: staged.appendingPathComponent("config.json"))

        try fileManager.createDirectory(at: SoundPack.importedFolder, withIntermediateDirectories: true)
        let destination = SoundPack.importedFolder.appendingPathComponent(id)
        if fileManager.fileExists(atPath: destination.path) { try fileManager.removeItem(at: destination) }
        try fileManager.moveItem(at: staged, to: destination)
        return try SoundPack(id: id, directory: destination)
    }

    private static func packFolders(in root: URL) -> [URL] {
        guard let files = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil, options: .skipsHiddenFiles) else { return [] }
        var folders: [URL] = []
        for case let url as URL in files {
            // Finder adds this folder to the ZIP files it makes.
            if files.level > 3 || url.lastPathComponent == "__MACOSX" {
                files.skipDescendants()
            } else if url.lastPathComponent.lowercased() == "config.json" {
                folders.append(url.deletingLastPathComponent())
            }
        }
        return folders
    }

    private static func unzip(_ zip: URL, into folder: URL) async throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        process.arguments = ["-x", "-k", zip.path, folder.path]
        // A ZIP with one bad entry may still hold a whole pack, so what came out decides, not the exit status.
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            process.terminationHandler = { _ in continuation.resume() }
            do {
                try process.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
