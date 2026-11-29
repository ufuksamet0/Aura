import SwiftUI

enum Tokens {
    static let accent = Color(red: 0.39, green: 0.45, blue: 0.545) // #64748B
    static let bg = Color(red: 0.97, green: 0.98, blue: 0.988) // #F8FAFC
    static let surface = Color.white
    static let text = Color(red: 0.058, green: 0.09, blue: 0.165) // #0F172A
    static let muted = Color(red: 0.39, green: 0.45, blue: 0.545)
    static let border = Color(red: 0.89, green: 0.91, blue: 0.94)
    static let success = Color(red: 0.082, green: 0.502, blue: 0.239)
}

struct Card: ViewModifier {
    func body(content: Content) -> some View {
        content.padding().background(Tokens.surface).clipShape(RoundedRectangle(cornerRadius: 12)).overlay(RoundedRectangle(cornerRadius: 12).stroke(Tokens.border))
    }
}
