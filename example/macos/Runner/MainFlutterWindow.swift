import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    // Glass Calendar draws to the top of its window, under the system's buttons.
    if Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String == "Glass Calendar" {
      self.title = "Glass Calendar"
      self.titleVisibility = .hidden
      self.titlebarAppearsTransparent = true
      self.styleMask.insert(.fullSizeContentView)
      self.minSize = NSSize(width: 720, height: 520)
      self.setContentSize(NSSize(width: 1180, height: 780))
      self.center()
    }

    super.awakeFromNib()
  }
}
