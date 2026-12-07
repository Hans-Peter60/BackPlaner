//
//  BakeModeChimePlayer.swift
//  BackPlaner
//
//  The sound the bake mode makes when a step comes due (which step:
//  BakeModeChime in the package). A short two-note chime, synthesized
//  rather than shipped as a file, played in the playback category so it is
//  heard with the phone on silent: whoever opened the bake mode wants to
//  hear it, and the reminder's own sound goes under there.
//

import AVFoundation
import BakePlannerCore
import os

@MainActor
final class BakeModeChimePlayer {

    /// When the chime last sounded. A reminder banner arriving just after
    /// belongs to the same step and plays without its own sound (see
    /// AppDelegate's `willPresent`); any other notification keeps it.
    private static var lastChime: Date?

    static func hasJustChimed(now: Date = Date()) -> Bool {
        guard let lastChime else { return false }
        return abs(now.timeIntervalSince(lastChime)) < 60
    }

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private lazy var buffer: AVAudioPCMBuffer? = Self.makeChime(format: engine.mainMixerNode.outputFormat(forBus: 0))

    init() {
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: engine.mainMixerNode.outputFormat(forBus: 0))
    }

    /// Plays the chime once. `managesAudioSession` is false while the
    /// hands-free mode holds the session for the microphone; the chime then
    /// plays in it as it is.
    func play(managesAudioSession: Bool) {
        let session = AVAudioSession.sharedInstance()
        if managesAudioSession {
            do {
                try session.setCategory(.playback, mode: .default, options: [.duckOthers])
                try session.setActive(true)
            } catch {
                AppLog.notifications.error("Chime audio session failed: \(error)")
            }
        }
        Self.lastChime = Date()
        guard let buffer else { return }
        do {
            if !engine.isRunning { try engine.start() }
        } catch {
            AppLog.notifications.error("Chime engine failed: \(error)")
            return
        }
        player.scheduleBuffer(buffer, at: nil, options: .interrupts) { [weak self] in
            Task { @MainActor in self?.finished(managesAudioSession: managesAudioSession) }
        }
        player.play()
    }

    func stop() {
        player.stop()
        engine.stop()
    }

    private func finished(managesAudioSession: Bool) {
        engine.pause()
        if managesAudioSession {
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    /// Two bell-like notes, E6 then C6, each with a quick attack and an
    /// exponential fade, the second ringing out a little longer.
    private static func makeChime(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let rate = format.sampleRate
        let notes: [(frequency: Double, start: Double, length: Double)] = [
            (1318.5, 0.0, 0.45),
            (1046.5, 0.32, 0.9),
        ]
        let total = notes.map { $0.start + $0.length }.max() ?? 1
        let frameCount = AVAudioFrameCount(total * rate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channels = buffer.floatChannelData else { return nil }
        buffer.frameLength = frameCount

        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / rate
            var sample = 0.0
            for note in notes where t >= note.start && t < note.start + note.length {
                let local = t - note.start
                let attack = min(1, local / 0.005)
                let decay = exp(-local * 5 / note.length)
                // A touch of the octave above gives it the colour of a bell.
                sample += attack * decay * (sin(2 * .pi * note.frequency * local)
                                            + 0.3 * sin(4 * .pi * note.frequency * local))
            }
            let value = Float(sample * 0.35)
            for channel in 0..<Int(format.channelCount) {
                channels[channel][frame] = value
            }
        }
        return buffer
    }
}
