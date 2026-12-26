//
//  NotificationWindowController.swift
//  Hint
//
//  Created by Christopher Smith on 1/7/17.
//  Copyright © 2017 Chris Smith. All rights reserved.
//

import Cocoa

class NotificationWindowController: NSWindowController {

    let windowMarginY: CGFloat = 30.0
    let windowMarginX: CGFloat = 7.0
    let animationDuration: Double = 0.5

    private enum Phase { case hidden, entering, visible, dismissing }
    private var phase = Phase.hidden
    private var timer: Timer?

    var animating: Bool { phase != .hidden }

    override func windowDidLoad() {
        super.windowDidLoad()
        guard let panel = window as? NSPanel else { return }
        panel.styleMask = [.nonactivatingPanel, .hudWindow]
        panel.becomesKeyOnlyIfNeeded = true
        panel.hidesOnDeactivate = false
        panel.isMovable = false
        panel.level = .popUpMenu
        panel.isOpaque = false
        panel.backgroundColor = NSColor(calibratedWhite: 0.15, alpha: 0.94)
    }

    func showWindowWithText(_ sender: Any?, quote: Quote, duration: Int) {
        guard !animating, let window = window, let screen = NSScreen.screens.first,
              let viewController = contentViewController as? NotificationViewController else { return }

        phase = .entering
        viewController.setQuote(quote)

        var frame = window.frame
        frame.origin.x = screen.frame.maxX
        frame.origin.y = min(screen.frame.maxY - windowMarginY, screen.visibleFrame.maxY) - frame.height
        window.setFrame(frame, display: true)
        window.orderFrontRegardless()

        // Count only the time the entire quote is on screen.
        frame.origin.x = screen.visibleFrame.maxX - frame.width - windowMarginX
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = animationDuration
            window.animator().setFrame(frame, display: true)
        }, completionHandler: {
            if self.phase == .dismissing {
                self.animateOut()
                return
            }

            self.phase = .visible
            guard duration > 0 else { return }
            let timer = Timer(timeInterval: TimeInterval(duration), target: self,
                              selector: #selector(self.expire(_:)), userInfo: nil, repeats: false)
            self.timer = timer
            RunLoop.main.add(timer, forMode: .common)
        })
    }

    @objc private func expire(_ timer: Timer) {
        guard timer === self.timer else { return }
        dismiss()
    }

    func dismiss() {
        switch phase {
        case .entering:
            // Let the slide-in finish before starting another animation.
            phase = .dismissing
        case .visible:
            phase = .dismissing
            timer?.invalidate()
            timer = nil
            animateOut()
        case .hidden, .dismissing:
            break
        }
    }

    private func animateOut() {
        guard let window = window else {
            phase = .hidden
            return
        }

        var frame = window.frame
        frame.origin.x = (window.screen?.frame.maxX ?? frame.maxX) + windowMarginX
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = animationDuration
            window.animator().setFrame(frame, display: true)
        }, completionHandler: {
            window.orderOut(nil)
            self.phase = .hidden
        })
    }
}
