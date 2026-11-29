import AVFoundation
import Speech

enum VoiceState { case idle, listening, transcribing, speaking }

protocol VoiceService {
    var state: VoiceState { get }
    func requestPermissions() async -> Bool
    func start() async throws
    func stop() -> String
    func transcribe(audio: Data) async -> String
    func speak(text: String) async
}

final class VoiceServiceStub: VoiceService {
    var state: VoiceState = .idle
    func requestPermissions() async -> Bool { false } // simulator: denied
    func start() async throws { state = .listening }
    func stop() -> String { state = .idle; return "transcribed stub" }
    func transcribe(audio: Data) async -> String { "transcribed: \(audio.count) bytes" }
    func speak(text: String) async { state = .speaking; try? await Task.sleep(nanoseconds: 500_000_000); state = .idle }
}
