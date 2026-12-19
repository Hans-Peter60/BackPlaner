//
//  FocusedFieldScroller.swift
//  BackPlaner
//

import SwiftUI
import UIKit

extension View {

    /// Scrolls the field being typed in clear of the keyboard.
    ///
    /// The recipe forms hold whole blocks — all components with their
    /// ingredients — in one tall row. The system's keyboard avoidance only
    /// moves such a row as a whole, and `ScrollViewProxy.scrollTo` cannot reach
    /// a field inside it, so a field low in the block was typed into behind
    /// the keyboard. This looks up the focused text field or text view once
    /// the keyboard is up (or focus moves on) and scrolls its nearest scroll
    /// view just far enough to show it above the keyboard. A field already in
    /// sight is left alone, so rows that position themselves (the instruction
    /// rows) keep their place.
    func scrollsFocusedFieldIntoView() -> some View {
        modifier(FocusedFieldScroller())
    }
}

private struct FocusedFieldScroller: ViewModifier {

    /// The keyboard's frame in screen coordinates while it is up.
    @State private var keyboardFrame: CGRect?

    func body(content: Content) -> some View {
        content
            .task {
                for await note in NotificationCenter.default.notifications(named: UIResponder.keyboardDidShowNotification) {
                    keyboardFrame = (note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue
                    revealFocusedField()
                }
            }
            .task {
                for await _ in NotificationCenter.default.notifications(named: UIResponder.keyboardWillHideNotification) {
                    keyboardFrame = nil
                }
            }
            .task {
                for await _ in NotificationCenter.default.notifications(named: UITextField.textDidBeginEditingNotification) {
                    await revealAfterFocusMove()
                }
            }
            .task {
                for await _ in NotificationCenter.default.notifications(named: UITextView.textDidBeginEditingNotification) {
                    await revealAfterFocusMove()
                }
            }
    }

    /// Focus moved while the keyboard may already be up: no keyboard
    /// notification follows then. Waits for the form's own adjustments (and
    /// a keyboard that is still rising) before looking.
    private func revealAfterFocusMove() async {
        try? await Task.sleep(for: .milliseconds(450))
        revealFocusedField()
    }

    private func revealFocusedField() {
        guard let keyboardFrame,
              let field = FirstResponder.current as? UIView,
              let window = field.window,
              let scrollView = field.enclosingScrollView
        else { return }

        let margin: CGFloat = 16
        let fieldInWindow = field.convert(field.bounds, to: window)
        let keyboardTop = window.convert(keyboardFrame, from: nil).minY
        let scrollInWindow = scrollView.convert(scrollView.bounds, to: window)
        let visibleTop = scrollInWindow.minY + scrollView.adjustedContentInset.top
        let visibleBottom = min(keyboardTop, scrollInWindow.maxY - scrollView.adjustedContentInset.bottom)

        var delta: CGFloat = 0
        if fieldInWindow.maxY + margin > visibleBottom {
            delta = fieldInWindow.maxY + margin - visibleBottom
        } else if fieldInWindow.minY - margin < visibleTop {
            delta = fieldInWindow.minY - margin - visibleTop
        }
        guard abs(delta) > 1 else { return }

        let minOffset = -scrollView.adjustedContentInset.top
        let maxOffset = max(minOffset, scrollView.contentSize.height + scrollView.adjustedContentInset.bottom - scrollView.bounds.height)
        let target = min(max(scrollView.contentOffset.y + delta, minOffset), maxOffset)
        scrollView.setContentOffset(CGPoint(x: scrollView.contentOffset.x, y: target), animated: true)
    }
}

private extension UIView {

    /// The nearest scroll view around this view, not counting the view itself
    /// (a text view is a scroll view of its own).
    var enclosingScrollView: UIScrollView? {
        var view = superview
        while let current = view {
            if let scrollView = current as? UIScrollView, !(current is UITextView) {
                return scrollView
            }
            view = current.superview
        }
        return nil
    }
}

/// Finds the current first responder: an action sent to nil reaches it first.
private enum FirstResponder {

    private static weak var found: UIResponder?

    @MainActor static var current: UIResponder? {
        found = nil
        UIApplication.shared.sendAction(#selector(UIResponder.bpReportFirstResponder), to: nil, from: nil, for: nil)
        return found
    }

    fileprivate static func report(_ responder: UIResponder) {
        found = responder
    }
}

private extension UIResponder {
    @objc func bpReportFirstResponder() {
        FirstResponder.report(self)
    }
}
