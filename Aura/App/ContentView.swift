import SwiftUI

struct ContentView: View {
    @AppStorage("hasOnboarded") var hasOnboarded = false
    var body: some View {
        Group {
            if !hasOnboarded {
                OnboardingView()
            } else {
                TabView {
                    ChatView().tabItem { Label("Chat", systemImage: "bubble.left") }
                    VoiceView().tabItem { Label("Voice", systemImage: "waveform") }
                    MemoryView().tabItem { Label("Memory", systemImage: "brain") }
                    DocumentsView().tabItem { Label("Docs", systemImage: "doc") }
                    ModelsView().tabItem { Label("Models", systemImage: "cpu") }
                    SettingsView().tabItem { Label("Settings", systemImage: "gearshape") }
                }
            }
        }
    }
}
