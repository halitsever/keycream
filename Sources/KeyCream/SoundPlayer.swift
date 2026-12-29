import AVFoundation
import AudioToolbox

/** Plays the sound assigned to each key from a Mechvibes pack loaded into memory. */
final class SoundPlayer {
    private struct PreparedSound {
        let buffer: AVAudioPCMBuffer
        let gain: Float
    }

    private let engine = AVAudioEngine()
    private let format: AVAudioFormat
    /** Several nodes so fast typing overlaps instead of cutting the previous click. */
    private var players: [AVAudioPlayerNode] = []
    /** Each player's sound gain, kept so a volume change also reaches sounds still playing. */
    private var playerGains: [Float] = []
    private var nextPlayer = 0
    /** Sounds by scan code. A key with several plays a random one each time. */
    private var sounds: [String: [PreparedSound]] = [:]
    private var fallback: [PreparedSound] = []
    private var configObserver: NSObjectProtocol?

    /** Player volume goes above 1 when a quiet file needs boosting, so the user level is applied per play. */
    var volume: Float = 1.0 {
        didSet {
            for (index, player) in players.enumerated() where player.isPlaying {
                player.volume = playerGains[index] * volume
            }
        }
    }

    /** Pans each key to its side of the keyboard and varies the pitch of every press a little. */
    var isNatural = false

    /** How far the outermost keys are panned. Less than 1, so they are still heard in both ears. */
    private static let panWidth: Float = 0.5
    /** Either way, so a repeated key doesn't sound like a copy of itself. */
    private static let pitchVariation = 0.025

    /** nil plays through the system default output. */
    private(set) var outputDevice: AudioObjectID?

    init(playerCount: Int = 10) throws {
        format = engine.mainMixerNode.outputFormat(forBus: 0)
        for _ in 0..<playerCount {
            let player = AVAudioPlayerNode()
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            players.append(player)
        }
        playerGains = Array(repeating: 1, count: playerCount)
        try engine.start()

        configObserver = NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main
        ) { [weak self] _ in
            self?.routeOutput()
            self?.restartEngine()
        }
    }

    deinit {
        if let configObserver { NotificationCenter.default.removeObserver(configObserver) }
        engine.stop()
    }

    /** Replaces the current sounds only when the whole pack loads, so a broken pack keeps the old one playing. */
    func load(_ pack: SoundPack) throws {
        let config = pack.config
        var sources: [String: AVAudioPCMBuffer] = [:]
        var prepared: [SoundPackConfig.Clip: PreparedSound] = [:]
        var firstError: Error?
        // Packs people make often name a missing file or two. Only the keys that use one stay silent.
        for file in config.files {
            do {
                guard let url = pack.url(for: file) else { throw Self.error("\(file) is outside the pack") }
                sources[file] = try Self.loadBuffer(url)
            } catch {
                print("Skipping \(file) in \(config.name): \(error)")
                firstError = firstError ?? error
            }
        }
        func sounds(for clips: [SoundPackConfig.Clip]) throws -> [PreparedSound] {
            try clips.compactMap { clip in
                if let sound = prepared[clip] { return sound }
                guard let source = sources[clip.file], let raw = Self.part(clip.span, of: source) else { return nil }
                let sound = try Self.prepare(raw, format: format, packVolume: Float(config.recommendedVolume))
                prepared[clip] = sound
                return sound
            }
        }
        let loaded = try config.clips.mapValues(sounds(for:)).filter { !$0.value.isEmpty }
        let loadedFallback = try sounds(for: config.fallback)

        guard !loaded.isEmpty || !loadedFallback.isEmpty else {
            throw firstError ?? Self.error("\(config.name) has no playable sounds")
        }
        self.sounds = loaded
        fallback = loadedFallback
        print("Loaded \(config.name): \(loaded.count) keys")
    }

    func play(code: String) {
        let choices = sounds[code] ?? KeyCodeMap.alternative(to: code).flatMap { sounds[$0] } ?? fallback
        guard let sound = choices.randomElement() else { return }
        if !engine.isRunning { restartEngine() }

        let player = players[nextPlayer]
        playerGains[nextPlayer] = sound.gain
        nextPlayer = (nextPlayer + 1) % players.count
        player.stop()
        player.volume = sound.gain * volume
        player.pan = isNatural ? KeyCodeMap.position(of: code) * Self.panWidth : 0
        let speed = isNatural ? Double.random(in: 1 - Self.pitchVariation...1 + Self.pitchVariation) : 1
        player.scheduleBuffer(Self.resampled(sound.buffer, speed: speed) ?? sound.buffer, at: nil)
        player.play()
    }

    /** nil plays through the system default. Call it again when the default changes, since the engine keeps the device it was given. */
    func setOutputDevice(_ device: AudioObjectID?) {
        outputDevice = device
        routeOutput()
    }

    /** Moves the engine only when it plays somewhere else, since moving it cuts off sounds in progress. */
    private func routeOutput() {
        guard let unit = engine.outputNode.audioUnit else { return }
        var target = outputDevice ?? OutputDevices.defaultDeviceID
        guard target != kAudioObjectUnknown, target != Self.currentDevice(of: unit) else { return }
        engine.stop()
        let status = AudioUnitSetProperty(
            unit, kAudioOutputUnitProperty_CurrentDevice, kAudioUnitScope_Global, 0,
            &target, UInt32(MemoryLayout<AudioObjectID>.size)
        )
        if status != noErr { print("Output device change failed: \(status)") }
        restartEngine()
    }

    private static func currentDevice(of unit: AudioUnit) -> AudioObjectID {
        var device = AudioObjectID(kAudioObjectUnknown)
        var size = UInt32(MemoryLayout<AudioObjectID>.size)
        AudioUnitGetProperty(unit, kAudioOutputUnitProperty_CurrentDevice, kAudioUnitScope_Global, 0, &device, &size)
        return device
    }

    /** The engine stops itself when the output device changes, e.g. headphones plugged in. */
    private func restartEngine() {
        guard !engine.isRunning else { return }
        do {
            try engine.start()
        } catch {
            print("Audio engine restart failed: \(error)")
        }
    }

    /** A few percent faster plays higher, slower plays lower. Cubic, since a straight line between samples dulls the click. */
    private static func resampled(_ buffer: AVAudioPCMBuffer, speed: Double) -> AVAudioPCMBuffer? {
        let count = Int(buffer.frameLength)
        let length = Int(Double(count) / speed)
        guard speed != 1, count > 3, let source = buffer.floatChannelData,
              let output = AVAudioPCMBuffer(pcmFormat: buffer.format, frameCapacity: AVAudioFrameCount(length)),
              let destination = output.floatChannelData else { return nil }
        output.frameLength = AVAudioFrameCount(length)
        for channel in 0..<Int(buffer.format.channelCount) {
            let input = source[channel], result = destination[channel]
            for i in 0..<length {
                let position = Double(i) * speed
                let index = min(Int(position), count - 1)
                let t = Float(position - Double(index))
                let a = input[max(index - 1, 0)], b = input[index]
                let c = input[min(index + 1, count - 1)], d = input[min(index + 2, count - 1)]
                result[i] = b + 0.5 * t * (c - a + t * (2 * a - 5 * b + 4 * c - d + t * (3 * (b - c) + d - a)))
            }
        }
        return output
    }

    // MARK: - Loading

    /** nil plays the whole recording. A part that runs past the end stops there. */
    private static func part(_ span: SoundPackConfig.Span?, of source: AVAudioPCMBuffer) -> AVAudioPCMBuffer? {
        // prepare() may change the buffer it gets, and other clips read from this one.
        guard let span else { return copy(source, from: 0, length: Int(source.frameLength)) }
        let total = Double(source.frameLength)
        let start = source.format.sampleRate * span.startMs / 1000
        let end = min(source.format.sampleRate * span.endMs / 1000, total)
        guard start >= 0, start < total, end > start else { return nil }
        return copy(source, from: Int(start), length: Int(end) - Int(start))
    }

    private static func prepare(_ raw: AVAudioPCMBuffer, format: AVAudioFormat, packVolume: Float) throws -> PreparedSound {
        let converted = try convert(raw, to: format)
        applyProcessing(to: converted)
        let buffer = trimLeadingSilence(converted) ?? converted
        let (rms, peak) = loudness(of: buffer)
        guard rms > 1e-4, peak > 1e-4 else {
            return PreparedSound(buffer: buffer, gain: packVolume)
        }
        // Bring every key to the same RMS without pushing peaks past 0.92.
        let gain = min(max(min(0.04 / rms, 0.92 / peak), 0.05), 8.0)
        return PreparedSound(buffer: buffer, gain: gain * packVolume)
    }

    private static func loadBuffer(_ url: URL) throws -> AVAudioPCMBuffer {
        let file = try AVAudioFile(forReading: url)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length)) else {
            throw error("Cannot allocate buffer for \(url.lastPathComponent)")
        }
        try file.read(into: buffer)
        return buffer
    }

    private static func convert(_ buffer: AVAudioPCMBuffer, to format: AVAudioFormat) throws -> AVAudioPCMBuffer {
        if buffer.format == format { return buffer }
        guard let converter = AVAudioConverter(from: buffer.format, to: format) else {
            throw error("Cannot convert \(buffer.format) to \(format)")
        }
        let ratio = format.sampleRate / buffer.format.sampleRate
        let capacity = AVAudioFrameCount(Double(buffer.frameLength) * ratio) + 1024
        guard let output = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: capacity) else {
            throw error("Cannot allocate conversion buffer")
        }
        var consumed = false
        var conversionError: NSError?
        converter.convert(to: output, error: &conversionError) { _, status in
            if consumed {
                status.pointee = .endOfStream
                return nil
            }
            consumed = true
            status.pointee = .haveData
            return buffer
        }
        if let conversionError { throw conversionError }
        return output
    }

    /** DC-blocking high-pass, soft knee above 0.5, then a slight boost that sharpens the attack. */
    private static func applyProcessing(to buffer: AVAudioPCMBuffer) {
        guard let channels = buffer.floatChannelData else { return }
        for channel in 0..<Int(buffer.format.channelCount) {
            let samples = channels[channel]
            var previousInput: Float = 0
            var filtered: Float = 0
            var previousOutput: Float = 0
            for i in 0..<Int(buffer.frameLength) {
                let input = samples[i]
                filtered = (filtered + input - previousInput) * 0.98
                previousInput = input

                var shaped = filtered
                let magnitude = abs(filtered)
                if magnitude > 0.5 {
                    let knee = (magnitude - 0.5) / 3 + 0.5
                    shaped = filtered >= 0 ? knee : -knee
                }
                shaped *= 1.1
                previousOutput = shaped + (shaped + previousOutput * -0.3) * 0.15
                samples[i] = previousOutput
            }
        }
    }

    /** Starts 32 frames before the first sample above 0.003 so the click plays without delay. */
    private static func trimLeadingSilence(_ buffer: AVAudioPCMBuffer) -> AVAudioPCMBuffer? {
        guard let channels = buffer.floatChannelData else { return nil }
        let channelCount = Int(buffer.format.channelCount)
        let frameCount = Int(buffer.frameLength)
        for frame in 0..<frameCount {
            var level: Float = 0
            for channel in 0..<channelCount {
                level = max(level, abs(channels[channel][frame]))
            }
            guard level >= 0.003 else { continue }
            if frame <= 32 { return buffer }
            return copy(buffer, from: frame - 32, length: frameCount - frame + 32)
        }
        return nil
    }

    private static func copy(_ buffer: AVAudioPCMBuffer, from start: Int, length: Int) -> AVAudioPCMBuffer? {
        guard length > 0, start + length <= Int(buffer.frameLength),
              let source = buffer.floatChannelData,
              let output = AVAudioPCMBuffer(pcmFormat: buffer.format, frameCapacity: AVAudioFrameCount(length)),
              let destination = output.floatChannelData else { return nil }
        output.frameLength = AVAudioFrameCount(length)
        for channel in 0..<Int(buffer.format.channelCount) {
            destination[channel].update(from: source[channel] + start, count: length)
        }
        return output
    }

    /** RMS weighted toward fast changes, so the sharp click counts more than its quiet tail. */
    private static func loudness(of buffer: AVAudioPCMBuffer) -> (rms: Float, peak: Float) {
        guard let channels = buffer.floatChannelData else { return (0, 0) }
        var weightedSum: Float = 0
        var weightTotal: Float = 0
        var peak: Float = 0
        for channel in 0..<Int(buffer.format.channelCount) {
            var previous: Float = 0
            for i in 0..<Int(buffer.frameLength) {
                let sample = channels[channel][i]
                let weight = abs(sample - previous) * 0.5 + 1
                weightedSum += sample * sample * weight
                weightTotal += weight
                peak = max(peak, abs(sample))
                previous = sample
            }
        }
        guard weightTotal > 0 else { return (0, peak) }
        return (sqrt(weightedSum / weightTotal), peak)
    }

    private static func error(_ message: String) -> NSError {
        NSError(domain: "KeyCream", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
