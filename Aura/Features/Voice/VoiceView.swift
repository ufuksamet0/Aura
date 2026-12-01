import SwiftUI

struct VoiceView: View {
    @State private var service = VoiceServiceImpl()
    @State private var listening = false
    @State private var transcript = ""
    @State private var errorMessage = ""
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: listening ? "waveform" : "mic").font(.system(size: 50)).accessibilityHidden(true)
                Text(listening ? "Listening on device…" : "Voice input").font(.title2)
                Text("Speech stays on your device. Stop recording to see the transcript.").multilineTextAlignment(.center).foregroundStyle(.secondary)
                TextEditor(text: $transcript).frame(minHeight: 120).accessibilityLabel("Transcript")
                Button(listening ? "Stop" : "Start Recording") {
                    if listening { transcript = service.stop(); listening = false }
                    else { Task { do { try await service.start(); listening = true; errorMessage = "" } catch { errorMessage = error.localizedDescription } } }
                }.buttonStyle(.borderedProminent)
                if !transcript.isEmpty { ShareLink(item: transcript); Button("Read Aloud") { service.speak(text: transcript) } }
                if !errorMessage.isEmpty { Text(errorMessage).foregroundStyle(.red) }
            }.padding().navigationTitle("Voice").onDisappear { _ = service.stop(); listening = false }
        }
    }
}
