import SwiftUI

struct VoiceView: View {
    @State var state: VoiceState = .idle
    var body: some View {
        VStack(spacing:20) {
            Text("Voice").font(.largeTitle).bold()
            if state == .listening {
                WaveformView().frame(height:80)
                Text("Listening…").foregroundStyle(.secondary)
            } else {
                Text("Tap to speak").foregroundStyle(.secondary)
            }
            Button(state == .listening ? "Stop" : "Start") {
                Task {
                    let svc = VoiceServiceStub()
                    let ok = await svc.requestPermissions()
                    if !ok {
                        // text fallback
                        return
                    }
                    try? await svc.start()
                    state = .listening
                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                    _ = svc.stop()
                    state = .idle
                }
            }.buttonStyle(.borderedProminent)
            Text("Denied permission → text fallback").font(.caption).foregroundStyle(.secondary)
        }.padding().navigationTitle("Voice")
    }
}

struct WaveformView: View {
    var body: some View {
        HStack(spacing:2) { ForEach(0..<20, id:\.self){ i in RoundedRectangle(cornerRadius:2).fill(Color.accentColor).frame(height: CGFloat.random(in: 10...60)) } }
    }
}
