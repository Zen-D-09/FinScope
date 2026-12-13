import Cocoa
import WebKit

let app = NSApplication.shared
let testing = CommandLine.arguments.contains("--verify")
class Controller: NSObject, NSApplicationDelegate, WKScriptMessageHandler, WKNavigationDelegate {
  var win: NSWindow!
  var web: WKWebView!
  func applicationDidFinishLaunching(_ n: Notification) {
    let bar = NSMenu()
    let main = bar.addItem(withTitle: "FinScope", action: nil, keyEquivalent: "")
    main.submenu = NSMenu()
    main.submenu?.addItem(
      withTitle: "隐藏 FinScope", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
    main.submenu?.addItem(
      withTitle: "退出 FinScope", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    let edit = bar.addItem(withTitle: "编辑", action: nil, keyEquivalent: "")
    edit.submenu = NSMenu(title: "编辑")
    for (a, b, c) in [
      ("复制", "copy:", "c"), ("粘贴", "paste:", "v"), ("剪切", "cut:", "x"), ("全选", "selectAll:", "a"),
    ] { edit.submenu?.addItem(withTitle: a, action: Selector(b), keyEquivalent: c) }
    let menu = bar.addItem(withTitle: "研究", action: nil, keyEquivalent: "")
    menu.submenu = NSMenu(title: "研究")
    for (i, x) in ["研究总览", "风险预警", "选股回测", "模型说明", "导出 CSV", "关闭窗口"].enumerated() {
      let item = menu.submenu!.addItem(
        withTitle: x, action: #selector(handle(_:)),
        keyEquivalent: ["1", "2", "3", "i", "s", "w"][i])
      item.tag = i
      item.target = self
    }
    app.mainMenu = bar
    let c = WKWebViewConfiguration()
    c.userContentController.add(self, name: "csv")
    web = WKWebView(frame: .zero, configuration: c)
    let size = NSScreen.main!.visibleFrame
    win = NSWindow(
      contentRect: NSMakeRect(
        0, 0, testing ? 1280 : min(1320, size.width - 36),
        testing ? 930 : min(916, size.height - 65)),
      styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false
    )
    win.title = "FinScope   ·   新能源研究工作台    A2-2"
    win.contentView = web
    win.minSize = NSSize(width: 880, height: 610)
    win.center()
    web.navigationDelegate = self
    let file = Bundle.main.url(forResource: "index", withExtension: "html")!
    web.loadFileURL(file, allowingReadAccessTo: file)
    if !testing { win.makeKeyAndOrderFront(nil) }
  }
  @objc func handle(_ sender: NSMenuItem) {
    if sender.tag == 5 {
      win.close()
      return
    }
    web.evaluateJavaScript(["go(0)", "go(1)", "go(2)", "method()", "save()"][sender.tag])
  }
  func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
  func userContentController(_ u: WKUserContentController, didReceive message: WKScriptMessage) {
    guard let s = message.body as? String else { return }
    if testing {
      try! ("\u{feff}" + s).write(toFile: "verify.csv", atomically: true, encoding: .utf8)
      return
    }
    let panel = NSSavePanel()
    panel.nameFieldStringValue = "FinScope-A股回测.csv"
    panel.beginSheetModal(for: win) { result in
      if result == .OK, let url = panel.url {
        do { try ("\u{feff}" + s).write(to: url, atomically: true, encoding: .utf8) } catch {
          NSApp.presentError(error)
        }
      }
    }
  }
  func webView(_ w: WKWebView, didFinish navigation: WKNavigation!) {
    if !testing { return }
    w.evaluateJavaScript(
      """
      (()=>{let result=[document.body.innerText.slice(0,550)];go(1);info(8);result.push($('detail').innerText);$('detail').close();go(2);save();result.push($('history').querySelectorAll('tbody tr').length);$('ml').value=0;run();result.push(path.at(-1).s);go(0);ai=65;render();return result})()
      """
    ) { value, error in
      print(value as Any, error as Any)
      w.takeSnapshot(with: nil) { image, err in
        if let data = image?.tiffRepresentation, let rep = NSBitmapImageRep(data: data) {
          try! rep.representation(using: .png, properties: [:])!.write(
            to: URL(fileURLWithPath: "mac.png"))
        }
        exit(error == nil && err == nil ? 0 : 1)
      }
    }
  }
}
let delegate = Controller()
app.delegate = delegate
app.setActivationPolicy(testing ? .accessory : .regular)
app.run()
