import SwiftUI
import SwiftData

struct ChatView: View {
    @Environment(\.modelContext) var context
    @Query(sort: \Conversation.createdAt, order: .reverse) var conversations: [Conversation]
    @State var prompt = ""
    @State var isStreaming = false
    @State var streamingText = ""
    @State var selected: Conversation?
    @State var useCloud = false

    var body: some View {
        NavigationStack {
            VStack {
                if let c = selected {
                    ScrollView {
                        ForEach(c.messages) { m in
                            HStack {
                                if m.role == "user" { Spacer() }
                                Text(m.content).padding(10).background(m.role=="user" ? Color.blue.opacity(0.2) : Color.gray.opacity(0.2)).clipShape(RoundedRectangle(cornerRadius: 10))
                                if m.role == "assistant" { Spacer() }
                            }.padding(.horizontal)
                        }
                        if isStreaming { Text(streamingText).padding().frame(maxWidth:.infinity, alignment:.leading) }
                    }
                } else {
                    ContentUnavailableView("No conversation", systemImage: "bubble.left", description: Text("Start a new chat"))
                }
                HStack {
                    TextField("Message", text: $prompt).textFieldStyle(.roundedBorder)
                    Button("Send") { Task { await send() } }.disabled(prompt.isEmpty || isStreaming)
                    if isStreaming { Button("Cancel") { isStreaming = false } }
                }.padding()
                Toggle("Cloud fallback", isOn: $useCloud).padding(.horizontal)
                if useCloud { Text("Cloud indicator").font(.caption).foregroundStyle(.orange) }
            }.navigationTitle("Chat")
            .toolbar {
                Button("New") {
                    let c = Conversation(); context.insert(c); selected = c
                }
            }
        }
    }
    func send() async {
        guard let conv = selected ?? conversations.first else { return }
        let userMsg = Message(role: "user", content: prompt)
        conv.messages.append(userMsg)
        let p = prompt; prompt = ""; isStreaming = true; streamingText = ""
        let runtime = LocalRuntime()
        let model = ModelRecord(name: "demo", quantization: "q4", sizeMB: 100, checksum: "sha256:abc")
        try? await runtime.load(model: model)
        let stream = runtime.generate(prompt: p, model: model)
        var full = ""
        do {
            for try await tok in stream {
                if !isStreaming { runtime.cancel(); break }
                full += tok; streamingText = full
            }
            let assistant = Message(role: "assistant", content: full, isCloud: useCloud)
            conv.messages.append(assistant)
        } catch { let err = Message(role: "assistant", content: "Cancelled"); conv.messages.append(err) }
        isStreaming = false
    }
}
