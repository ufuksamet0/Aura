import Foundation
import AVFoundation
import Speech

enum VoiceState { case idle, listening, transcribing, speaking }

@MainActor
final class VoiceServiceImpl {
    private(set) var state: VoiceState = .idle
    private let engine = AVAudioEngine()
    private let recognizer = SFSpeechRecognizer()
    private let synthesizer = AVSpeechSynthesizer()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var recognition: SFSpeechRecognitionTask?
    private var transcript = ""
    func requestPermissions() async -> Bool {
        let speech = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0 == .authorized) }
        }
        #if os(iOS)
        let microphone = await AVAudioApplication.requestRecordPermission()
        #else
        let microphone = await AVCaptureDevice.requestAccess(for: .audio)
        #endif
        return speech && microphone
    }
    func start() async throws {
        guard await requestPermissions() else { throw RuntimeError.unavailable("Microphone or speech permission denied. Use text chat instead.") }
        guard let recognizer, recognizer.isAvailable, recognizer.supportsOnDeviceRecognition else { throw RuntimeError.unavailable("On-device speech recognition is unavailable for this language.") }
        _ = stop()
        #if os(iOS)
        try AVAudioSession.sharedInstance().setCategory(.record, mode: .measurement, options: .duckOthers)
        try AVAudioSession.sharedInstance().setActive(true)
        #endif
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = true
        self.request = request; transcript = ""
        recognition = recognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor in
                if let result { self?.transcript = result.bestTranscription.formattedString }
                if error != nil { _ = self?.stop() }
            }
        }
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in request.append(buffer) }
        engine.prepare()
        do { try engine.start(); state = .listening }
        catch { input.removeTap(onBus: 0); recognition?.cancel(); throw error }
    }
    func stop() -> String {
        if engine.isRunning { engine.stop(); engine.inputNode.removeTap(onBus: 0) }
        request?.endAudio(); recognition?.cancel(); recognition = nil; request = nil
        state = .idle
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        #endif
        return transcript
    }
    func speak(text: String) {
        synthesizer.stopSpeaking(at: .immediate)
        synthesizer.speak(AVSpeechUtterance(string: text))
    }
}
