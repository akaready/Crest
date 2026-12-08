import AppKit
import SwiftUI

/// Reports how far the view it backs has to move down for its center to lie on
/// the window's own buttons' vertical center, so a strip standing beside them
/// can stand on their line rather than a guess at it. The buttons keep
/// AppKit's own place, which follows the title bar, so the line is read from
/// them.
struct BrowserWindowControlsCenterReader: NSViewRepresentable {
    /// Points to move the backed view's content down, or up when negative.
    @Binding var offset: CGFloat

    func makeNSView(context: Context) -> ReaderView {
        ReaderView()
    }

    func updateNSView(_ nsView: ReaderView, context: Context) {
        nsView.report = { newOffset in
            guard abs(newOffset - offset) > 0.25 else { return }
            offset = newOffset
        }
        nsView.measure()
    }

    @MainActor
    final class ReaderView: NSView {
        // MARK: - Variables

        var report: ((CGFloat) -> Void)?
        private var observers: [NSObjectProtocol] = []

        // MARK: - Actions - Window

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            observers.forEach(NotificationCenter.default.removeObserver)
            observers = []
            guard let window else { return }
            var sources: [(Notification.Name, AnyObject)] = [
                (NSWindow.didResizeNotification, window),
                (NSWindow.didEnterFullScreenNotification, window),
                (NSWindow.didExitFullScreenNotification, window),
            ]
            if let button = window.standardWindowButton(.closeButton) {
                sources.append((NSView.frameDidChangeNotification, button))
            }
            observers = sources.map { name, object in
                NotificationCenter.default.addObserver(forName: name, object: object, queue: .main) { [weak self] _ in
                    MainActor.assumeIsolated { self?.measure() }
                }
            }
            measure()
        }

        override func layout() {
            super.layout()
            measure()
        }

        // MARK: - Actions - Measuring

        func measure() {
            var offset: CGFloat = 0
            if let window, !window.styleMask.contains(.fullScreen),
                let button = window.standardWindowButton(.closeButton), let parent = button.superview
            {
                // Window space runs upward, the strip's offset downward.
                offset = convert(bounds, to: nil).midY - parent.convert(button.frame, to: nil).midY
            }
            // Never while SwiftUI is laying out or updating the view.
            DispatchQueue.main.async { [report] in report?(offset) }
        }
    }
}
