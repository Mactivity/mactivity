import SwiftUI

extension View {
    /// A row that opens something when clicked. One behaviour for all of them: the pointer
    /// becomes a hand and the row lights up under it, VoiceOver reads it as a button, and with
    /// keyboard navigation on it takes focus and Return or Space opens it.
    ///
    /// `highlight: false` is for a row that already has a surface of its own (a banner).
    func clickable(highlight: Bool = true, _ action: @escaping () -> Void) -> some View {
        modifier(Clickable(highlight: highlight, action: action))
    }
}

private struct Clickable: ViewModifier {
    let highlight: Bool
    let action: () -> Void
    @State private var hovering = false
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        content
            .contentShape(.rect)
            .background {
                if highlight, hovering, isEnabled {
                    // Wider than the row, so the fill doesn't touch its text.
                    RoundedRectangle(cornerRadius: Tokens.Radius.selection, style: .continuous)
                        .fill(Tokens.Surfaces.hover)
                        .padding(.horizontal, -Tokens.Spacing.xxs)
                        .padding(.vertical, -Tokens.Spacing.lineGap)
                }
            }
            .onHover { hovering = $0 }
            .onTapGesture(perform: action)
            .focusable(interactions: .activate)
            .onKeyPress(keys: [.return, .space]) { _ in
                action()
                return .handled
            }
            .pointerStyle(.link)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction(.default, action)
    }
}
