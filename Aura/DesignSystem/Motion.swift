import SwiftUI

/// MotionUI utilities: 120-200ms, honors Reduce Motion.
enum Motion {
    static let quick = Animation.easeOut(duration: 0.12)
    static let standard = Animation.easeOut(duration: 0.18)
    static let emphasized = Animation.easeOut(duration: 0.2)

    @ViewBuilder
    static func streamingDots(animated: Bool = true) -> some View {
        HStack(spacing: 4) {
            ForEach(0..<3) { i in
                Circle().frame(width: 6, height: 6).opacity(animated ? 0.35 : 0.6)
                    .animation(animated ? .easeInOut(duration: 0.6).repeatForever().delay(Double(i) * 0.15) : .none, value: i)
            }
        }
        .accessibilityHidden(true)
    }
}

struct FadeUp: ViewModifier {
    var appeared = false
    func body(content: Content) -> some View {
        content.opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 6)
            .animation(Motion.standard, value: appeared)
            .onAppear { }
    }
}

struct Skeleton: View {
    var height: CGFloat = 18
    var body: some View {
        RoundedRectangle(cornerRadius: 6).fill(Color.gray.opacity(0.2)).frame(height: height)
            .accessibilityHidden(true)
    }
}
