import SwiftUI

private enum AuraSection: String, CaseIterable, Identifiable {
    case chat, voice, memory, documents, models, settings
    var id: Self { self }
    var title: String {
        switch self { case .chat: return "Chat"; case .voice: return "Voice"; case .memory: return "Memory"; case .documents: return "Documents"; case .models: return "Models"; case .settings: return "Settings" }
    }
    var icon: String {
        switch self { case .chat: return "bubble.left"; case .voice: return "waveform"; case .memory: return "brain"; case .documents: return "doc"; case .models: return "cpu"; case .settings: return "gearshape" }
    }
}
struct ContentView: View {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @State private var selection: AuraSection? = .chat
    var body: some View {
        Group {
            if !hasOnboarded { OnboardingView() }
            else {
                #if os(macOS)
                NavigationSplitView {
                    List(AuraSection.allCases, selection: $selection) { section in
                        NavigationLink(value: section) { Label(section.title, systemImage: section.icon) }
                    }.navigationTitle("Aura").navigationSplitViewColumnWidth(min: 170, ideal: 210)
                } detail: { destination(selection ?? .chat) }
                .frame(minWidth: 780, minHeight: 560)
                #else
                TabView {
                    ChatView().tabItem { Label("Chat", systemImage: "bubble.left") }
                    VoiceView().tabItem { Label("Voice", systemImage: "waveform") }
                    MemoryView().tabItem { Label("Memory", systemImage: "brain") }
                    DocumentsView().tabItem { Label("Docs", systemImage: "doc") }
                    ModelsView().tabItem { Label("Models", systemImage: "cpu") }
                    SettingsView().tabItem { Label("Settings", systemImage: "gearshape") }
                }
                #endif
            }
        }
    }
    @ViewBuilder private func destination(_ section: AuraSection) -> some View {
        switch section { case .chat: ChatView(); case .voice: VoiceView(); case .memory: MemoryView(); case .documents: DocumentsView(); case .models: ModelsView(); case .settings: SettingsView() }
    }
}
