import AppKit

// Input callbacks are not exercised by this off-screen panel test.
final class SquirrelInputController {
  func page(up: Bool) -> Bool { false }
  func moveCaret(forward: Bool) -> Bool { false }
  func selectCandidate(_ i: Int) -> Bool { false }
}

@main
struct TestPanel {
  @MainActor static func main() {
    _ = NSApplication.shared
    let panel = SquirrelPanel(position: NSRect(x: 0, y: 0, width: 320, height: 80))
    precondition(!panel.isVisible)
    let layers = panel.contentView!.subviews
    let background = layers[0]
    let overlay = layers[1] as! SquirrelView
    precondition(background.layer?.mask === overlay.shape)
    precondition(overlay.textView === layers[2])
    if #available(macOS 26.0, *) {
      precondition(background is NSGlassEffectView)
      precondition((background as! NSGlassEffectView).style == .clear)
      print("PASS NSGlassEffectView.clear, shared mask, separate candidate and text layers")
    } else {
      precondition(background is NSVisualEffectView)
      print("PASS NSVisualEffectView fallback")
    }
  }
}
