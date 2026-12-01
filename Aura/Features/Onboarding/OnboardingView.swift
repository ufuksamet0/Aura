import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    var body: some View {
        VStack(spacing:20) {
            Text("Welcome to Aura").font(.largeTitle).bold()
            Text("Privacy-first assistant. On-device by default.").multilineTextAlignment(.center).foregroundStyle(.secondary)
            VStack(alignment:.leading, spacing:12){
                Label("Runs locally when possible", systemImage: "cpu")
                Label("Cloud only with your consent", systemImage: "lock.shield")
                Label("Your data stays on device", systemImage: "internaldrive")
            }.padding()
            Button("Continue") { hasOnboarded = true }.buttonStyle(.borderedProminent).controlSize(.large)
            Text("Works in airplane mode on compatible devices.").font(.caption).foregroundStyle(.secondary)
        }.padding()
    }
}
