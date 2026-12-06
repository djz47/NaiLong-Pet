import AppKit
import QuartzCore

final class PetView: NSView {
    enum Mood { case idle, laugh, walk, wave, happy, held, sleep }
    var basic: [NSImage] = [], laughs: [NSImage] = [], idle: NSImage!
    var mood: Mood = .idle, began = CACurrentMediaTime(), until = CACurrentMediaTime() + 4
    var bubble = "点点肚子，笑给你看！", bubbleUntil = CACurrentMediaTime() + 5
    var bubbles = UserDefaults.standard.object(forKey: "showBubbles") as? Bool ?? true
    var roaming = false, scale: CGFloat = 1, direction: CGFloat = -1
    var dragging = false, dragOffset = NSPoint.zero, timer: Timer?
    var tracking: NSTrackingArea?
    override var acceptsFirstResponder: Bool { true }
    override func viewDidMoveToWindow() { super.viewDidMoveToWindow(); timer?.invalidate(); timer = Timer.scheduledTimer(withTimeInterval: 1.0/30, repeats: true) { [weak self] _ in self?.tick() } }
    override func updateTrackingAreas() { if let t = tracking { removeTrackingArea(t) }; tracking = NSTrackingArea(rect: bounds, options: [.activeAlways, .mouseEnteredAndExited], owner: self); addTrackingArea(tracking!); super.updateTrackingAreas() }
    func image(_ name: String) -> NSImage { NSImage(contentsOfFile: Bundle.main.resourcePath! + "/assets/" + name)! }
    func load() {
        let atlas = image("nailong-atlas.png"), s = atlas.size
        for row in 0..<3 { for col in 0..<4 { let frame = NSRect(x: CGFloat(col)*s.width/4, y: CGFloat(2-row)*s.height/3, width: s.width/4, height: s.height/3); let part = NSImage(size: frame.size); part.lockFocus(); atlas.draw(at: .zero, from: frame, operation: .copy, fraction: 1); part.unlockFocus(); basic.append(part) } }
        idle = image("idle-source.png")
        let urls = (try? FileManager.default.contentsOfDirectory(at: URL(fileURLWithPath: Bundle.main.resourcePath! + "/assets/laugh"), includingPropertiesForKeys: nil)) ?? []
        laughs = urls.filter { $0.lastPathComponent.hasPrefix("frame-") && $0.pathExtension == "png" }.sorted { $0.lastPathComponent < $1.lastPathComponent }.compactMap(NSImage.init(contentsOf:))
    }
    func act(_ m: Mood, _ duration: Double, _ text: String?) { mood=m; began=CACurrentMediaTime(); until=began+duration; bubble=text ?? ""; bubbleUntil=began+min(duration,3.2); needsDisplay=true }
    func tick() { let now=CACurrentMediaTime(); if !dragging && now >= until && mood != .sleep { if roaming && mood == .idle { direction = Bool.random() ? 1 : -1; act(.walk, Double.random(in: 3...6), nil) } else { act(.idle, Double.random(in: 4...8), nil) } }; if mood == .walk, let w=window, let screen=w.screen { var p=w.frame.origin; p.x += direction * 1.3; if p.x < screen.visibleFrame.minX || p.x+w.frame.width > screen.visibleFrame.maxX { direction = -direction }; w.setFrameOrigin(p) }; needsDisplay=true }
    override func draw(_ dirtyRect: NSRect) {
        guard let ctx=NSGraphicsContext.current?.cgContext else{return}; let now=CACurrentMediaTime(); let show=bubbles && now < bubbleUntil && !bubble.isEmpty
        if show { let text=NSAttributedString(string:bubble, attributes:[.font:NSFont.systemFont(ofSize:13),.foregroundColor:NSColor(calibratedRed:0.4,green:0.27,blue:0.1,alpha:1)]); let maxW=bounds.width-30; let rect=text.boundingRect(with:NSSize(width:maxW,height:200),options:[.usesLineFragmentOrigin,.usesFontLeading]); let box=NSRect(x:(bounds.width-min(maxW,rect.width+24))/2,y:bounds.height-rect.height-34,width:min(maxW,rect.width+24),height:rect.height+16); NSColor(calibratedRed:1,green:0.98,blue:0.88,alpha:0.98).setFill(); NSBezierPath(roundedRect:box,xRadius:14,yRadius:14).fill(); text.draw(in:box.insetBy(dx:12,dy:8)) }
        let frame:NSImage; switch mood { case .laugh: frame=laughs.isEmpty ? idle : laughs[min(laughs.count-1,Int((now-began)*20))]; case .walk: frame=basic[4+Int((now-began)*8)%4]; case .wave: frame=basic[8]; case .happy: frame=basic[9]; case .held: frame=basic[10]; case .sleep: frame=basic[11]; default: frame=idle }
        let size=CGFloat(frame.size.height), h=bounds.height-12, ratio=h/size, dw=frame.size.width*ratio, dh=size*ratio; let dest=NSRect(x:(bounds.width-dw)/2,y:4,width:dw,height:dh)
        if mood == .walk && direction > 0 { ctx.saveGState(); ctx.translateBy(x:bounds.width,y:0); ctx.scaleBy(x:-1,y:1); frame.draw(in:dest); ctx.restoreGState() } else { frame.draw(in:dest) }
    }
    override func mouseDown(with e:NSEvent) { dragging=false; let p=NSEvent.mouseLocation; let o=window?.frame.origin ?? .zero; dragOffset=NSPoint(x:p.x-o.x,y:p.y-o.y) }
    override func mouseDragged(with e:NSEvent) { guard let w=window else{return}; dragging=true; let p=NSEvent.mouseLocation; w.setFrameOrigin(NSPoint(x:p.x-dragOffset.x,y:p.y-dragOffset.y)); mood = .held; needsDisplay=true }
    override func mouseUp(with e:NSEvent) { if dragging { dragging=false; act(.wave,2,"在这里陪你～") } else { act(.laugh,Double(max(1,laughs.count))/20,"哈哈哈哈哈哈！") } }
    override func rightMouseDown(with e:NSEvent) { let m=NSMenu(); func item(_ title:String,_ action:Selector) { let i=NSMenuItem(title:title,action:action,keyEquivalent:""); i.target=self; m.addItem(i) }; item("捧腹大笑",#selector(laugh)); item("打个招呼",#selector(wave)); item("耍个宝",#selector(happy)); m.addItem(.separator()); let roam=NSMenuItem(title:"自由散步",action:#selector(toggleRoam),keyEquivalent:""); roam.target=self; roam.state=roaming ? .on:.off; m.addItem(roam); item(mood == .sleep ? "醒醒啦":"睡一会儿",#selector(sleep)); let sizes=NSMenuItem(title:"大小",action:nil,keyEquivalent:""); let sub=NSMenu(); for (label,value) in [("小只",0.75),("标准",1.0),("大只",1.35)] { let i=NSMenuItem(title:label,action:#selector(setSize(_:)),keyEquivalent:""); i.target=self; i.representedObject=value; sub.addItem(i) }; m.setSubmenu(sub,for:sizes); m.addItem(sizes); let bi=NSMenuItem(title:"显示文字气泡",action:#selector(toggleBubbles),keyEquivalent:""); bi.target=self; bi.state=bubbles ? .on:.off; m.addItem(bi); item("回到屏幕右下角",#selector(home)); m.addItem(.separator()); item("退出奶龙",#selector(quit)); m.popUp(positioning:nil,at:convert(e.locationInWindow,from:nil),in:self) }
    @objc func laugh() {
        act(.laugh, Double(max(1, laughs.count)) / 20, "哈哈哈哈哈哈！")
    }

    @objc func wave() {
        act(.wave, 2.5, "嗨，今天也要开心！")
    }

    @objc func happy() {
        act(.happy, 2.5, "略略略～")
    }

    @objc func sleep() {
        if mood == .sleep { wave() } else { act(.sleep, 1e9, "Z z z…") }
    }

    @objc func toggleRoam() {
        roaming.toggle()
        act(.idle, 4, roaming ? "出去溜达一下～" : "乖乖待在这里。")
    }

    @objc func toggleBubbles() {
        bubbles.toggle()
        UserDefaults.standard.set(bubbles, forKey: "showBubbles")
        needsDisplay = true
    }

    @objc func setSize(_ sender: NSMenuItem) {
        guard let n = sender.representedObject as? Double, let w = window else { return }
        scale = n
        let bottom = w.frame.minY
        w.setContentSize(NSSize(width: 260 * n, height: 310 * n))
        w.setFrameOrigin(NSPoint(x: w.frame.minX, y: bottom))
        needsDisplay = true
    }

    @objc func home() {
        guard let w = window, let s = w.screen ?? NSScreen.main else { return }
        w.setFrameOrigin(NSPoint(x: s.visibleFrame.maxX - w.frame.width - 28, y: s.visibleFrame.minY))
    }

    @objc func quit() {
        NSApp.terminate(nil)
    }
}

final class App: NSObject, NSApplicationDelegate {
    var window:NSWindow!, pet:PetView!
    func applicationDidFinishLaunching(_ notification:Notification){let app=NSApplication.shared; app.setActivationPolicy(.accessory); pet=PetView(frame:NSRect(x:0,y:0,width:260,height:310)); pet.load(); window=NSWindow(contentRect:pet.frame,styleMask:.borderless, backing:.buffered,defer:false); window.contentView=pet; window.isOpaque=false; window.backgroundColor = .clear; window.hasShadow=false; window.level = .floating; window.ignoresMouseEvents=false; window.collectionBehavior=[.canJoinAllSpaces,.stationary,.ignoresCycle]; window.orderFrontRegardless(); pet.home(); NSApp.mainMenu=NSMenu() }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool { true }
}

