import AppKit
import SwiftUI

// MARK: - Model

struct GlassPreset: Identifiable, Equatable {
    var id = UUID()
    var name: String
    var tint: NSColor
    var tintOpacity: Double
    var materialOpacity: Double
    var blur: Double
    var cornerRadius: Double
    var borderOpacity: Double
    var highlightOpacity: Double
    var shadowOpacity: Double
    var saturation: Double
}

final class GlassSettings: ObservableObject {
    @Published var presetName: String = "iOS 26 Clear"
    @Published var tint: Color = Color.white
    @Published var tintOpacity: Double = 0.16
    @Published var materialOpacity: Double = 0.62
    @Published var blur: Double = 22
    @Published var cornerRadius: Double = 24
    @Published var borderOpacity: Double = 0.35
    @Published var highlightOpacity: Double = 0.55
    @Published var shadowOpacity: Double = 0.20
    @Published var saturation: Double = 1.15

    @Published var showTopBarOverlay: Bool = false
    @Published var showDockOverlay: Bool = false
    @Published var overlayScreenName: String = NSScreen.main?.localizedName ?? "Main"

    static let presets: [GlassPreset] = [
        GlassPreset(name: "iOS 26 Clear", tint: .white, tintOpacity: 0.16, materialOpacity: 0.62, blur: 22, cornerRadius: 24, borderOpacity: 0.35, highlightOpacity: 0.55, shadowOpacity: 0.20, saturation: 1.15),
        GlassPreset(name: "Frosted Bright", tint: NSColor(calibratedWhite: 1.0, alpha: 1), tintOpacity: 0.24, materialOpacity: 0.75, blur: 28, cornerRadius: 26, borderOpacity: 0.28, highlightOpacity: 0.40, shadowOpacity: 0.18, saturation: 1.05),
        GlassPreset(name: "Ocean Tint", tint: NSColor.systemTeal, tintOpacity: 0.20, materialOpacity: 0.58, blur: 24, cornerRadius: 24, borderOpacity: 0.32, highlightOpacity: 0.50, shadowOpacity: 0.22, saturation: 1.2),
        GlassPreset(name: "Graphite", tint: NSColor.windowBackgroundColor, tintOpacity: 0.18, materialOpacity: 0.68, blur: 26, cornerRadius: 24, borderOpacity: 0.20, highlightOpacity: 0.28, shadowOpacity: 0.28, saturation: 0.95),
    ]

    func apply(_ p: GlassPreset) {
        presetName = p.name
        tint = Color(nsColor: p.tint)
        tintOpacity = p.tintOpacity
        materialOpacity = p.materialOpacity
        blur = p.blur
        cornerRadius = p.cornerRadius
        borderOpacity = p.borderOpacity
        highlightOpacity = p.highlightOpacity
        shadowOpacity = p.shadowOpacity
        saturation = p.saturation
    }

    func saveToDefaults() {
        let d = UserDefaults.standard
        d.set(presetName, forKey: "presetName")
        d.set(tintOpacity, forKey: "tintOpacity")
        d.set(materialOpacity, forKey: "materialOpacity")
        d.set(blur, forKey: "blur")
        d.set(cornerRadius, forKey: "cornerRadius")
        d.set(borderOpacity, forKey: "borderOpacity")
        d.set(highlightOpacity, forKey: "highlightOpacity")
        d.set(shadowOpacity, forKey: "shadowOpacity")
        d.set(saturation, forKey: "saturation")
        // color saved best-effort via preset name; custom picker color not persisted on macOS 12 build
    }

    func loadFromDefaults() {
        let d = UserDefaults.standard
        if let name = d.string(forKey: "presetName") { presetName = name }
        if d.object(forKey: "tintOpacity") != nil { tintOpacity = d.double(forKey: "tintOpacity") }
        if d.object(forKey: "materialOpacity") != nil { materialOpacity = d.double(forKey: "materialOpacity") }
        if d.object(forKey: "blur") != nil { blur = d.double(forKey: "blur") }
        if d.object(forKey: "cornerRadius") != nil { cornerRadius = d.double(forKey: "cornerRadius") }
        if d.object(forKey: "borderOpacity") != nil { borderOpacity = d.double(forKey: "borderOpacity") }
        if d.object(forKey: "highlightOpacity") != nil { highlightOpacity = d.double(forKey: "highlightOpacity") }
        if d.object(forKey: "shadowOpacity") != nil { shadowOpacity = d.double(forKey: "shadowOpacity") }
        if d.object(forKey: "saturation") != nil { saturation = d.double(forKey: "saturation") }
        if d.object(forKey: "tintR") != nil {
            tint = Color(red: d.double(forKey: "tintR"), green: d.double(forKey: "tintG"), blue: d.double(forKey: "tintB"))
        }
    }
}

// MARK: - Visual

struct VisualEffectBG: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .hudWindow
    var blending: NSVisualEffectView.BlendingMode = .withinWindow
    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView()
        v.material = material
        v.blendingMode = blending
        v.state = .active
        return v
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blending
    }
}

struct GlassBar: View {
    @ObservedObject var s: GlassSettings
    var height: CGFloat
    var iconCount: Int = 6
    var isDock: Bool = false

    var body: some View {
        ZStack {
            // blur/material layer
            VisualEffectBG(material: .hudWindow, blending: .withinWindow)
                .opacity(s.materialOpacity)

            // tint + glass body
            RoundedRectangle(cornerRadius: s.cornerRadius, style: .continuous)
                .fill(
                    LinearGradient(colors: [
                        s.tint.opacity(s.tintOpacity + 0.08),
                        s.tint.opacity(max(0.02, s.tintOpacity - 0.05)),
                        Color.white.opacity(0.06)
                    ], startPoint: .topLeading, endPoint: .bottomTrailing)
                )

            // top highlight
            RoundedRectangle(cornerRadius: s.cornerRadius, style: .continuous)
                .stroke(
                    LinearGradient(colors: [
                        Color.white.opacity(s.highlightOpacity),
                        Color.white.opacity(0.08),
                        Color.white.opacity(0.18)
                    ], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1
                )

            // inner soft edge
            RoundedRectangle(cornerRadius: max(0, s.cornerRadius - 1), style: .continuous)
                .stroke(Color.white.opacity(s.borderOpacity * 0.35), lineWidth: 1)
                .padding(1)

            content
                .padding(.horizontal, isDock ? 18 : 14)
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: s.cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: s.cornerRadius, style: .continuous)
                .stroke(Color.black.opacity(0.10), lineWidth: 0.5)
        )
        .shadow(color: Color.black.opacity(s.shadowOpacity), radius: 18, x: 0, y: 8)
        .shadow(color: s.tint.opacity(min(0.35, s.tintOpacity)), radius: 10, x: 0, y: 2)
    }

    @ViewBuilder
    private var content: some View {
        if isDock {
            HStack(spacing: 14) {
                ForEach(0..<iconCount, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(colors: [Color.white.opacity(0.35), Color.blue.opacity(0.25 + Double(i % 3) * 0.08)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.35), lineWidth: 0.8))
                        .frame(width: 44, height: 44)
                        .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
                }
            }
        } else {
            HStack(spacing: 10) {
                Text("").font(.system(size: 14, weight: .semibold))
                Text("LiquidGlassStudio").font(.system(size: 13, weight: .medium))
                Spacer()
                Image(systemName: "wifi")
                Image(systemName: "battery.100")
                Text(Date(), style: .time).monospacedDigit()
            }
            .foregroundColor(Color.primary.opacity(0.85))
            .font(.system(size: 12))
        }
    }
}

struct PreviewCanvas: View {
    @ObservedObject var s: GlassSettings
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.35, green: 0.58, blue: 0.95), Color(red: 0.83, green: 0.52, blue: 0.80), Color(red: 0.98, green: 0.72, blue: 0.56)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .overlay(
                    ZStack {
                        Circle().fill(Color.white.opacity(0.25)).frame(width: 220).blur(radius: 10).offset(x: -180, y: -100)
                        Circle().fill(Color.cyan.opacity(0.20)).frame(width: 260).blur(radius: 20).offset(x: 180, y: 120)
                        RoundedRectangle(cornerRadius: 30).fill(Color.white.opacity(0.10)).frame(width: 280, height: 140).rotationEffect(.degrees(-12)).offset(x: 120, y: -90)
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            VStack {
                GlassBar(s: s, height: 34, isDock: false)
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                Spacer()
                GlassBar(s: s, height: 74, iconCount: 7, isDock: true)
                    .padding(.horizontal, 120)
                    .padding(.bottom, 20)
            }
            .padding(8)
        }
        .frame(height: 320)
    }
}

struct ContentView: View {
    @ObservedObject var s: GlassSettings
    var onApplyOverlay: () -> Void
    var onCloseOverlay: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("LiquidGlassStudio").font(.system(size: 24, weight: .bold))
                    Text("Chỉnh hiệu ứng Liquid Glass (preview cho Dock/Menu bar) trên macOS 12").font(.system(size: 12)).foregroundColor(.secondary)
                }
                Spacer()
                Button("Lưu preset") { s.saveToDefaults() }
            }

            PreviewCanvas(s: s)

            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    Group {
                        slider("Tint opacity", value: $s.tintOpacity, range: 0...0.5)
                        slider("Material opacity", value: $s.materialOpacity, range: 0.1...1.0)
                        slider("Blur", value: $s.blur, range: 0...40)
                        slider("Corner radius", value: $s.cornerRadius, range: 8...40)
                        slider("Border/Edge", value: $s.borderOpacity, range: 0...0.8)
                        slider("Highlight", value: $s.highlightOpacity, range: 0...1.0)
                        slider("Shadow", value: $s.shadowOpacity, range: 0...0.6)
                    }
                    ColorPicker("Tint color", selection: $s.tint, supportsOpacity: false)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Presets (iOS/macOS style)").font(.headline)
                    ForEach(GlassSettings.presets) { p in
                        Button(p.name) { s.apply(p) }
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Divider().padding(.vertical, 4)
                    Text("Overlay demo (B2)").font(.headline)
                    Toggle("Hiện Top Bar overlay", isOn: $s.showTopBarOverlay)
                    Toggle("Hiện Dock overlay", isOn: $s.showDockOverlay)
                    HStack {
                        Button("Áp dụng overlay") { onApplyOverlay() }
                        Button("Tắt overlay") { onCloseOverlay() }
                    }
                    Text("Lưu ý: đây là lớp overlay demo (an toàn), không thay đổi Dock/Menu bar thật của macOS 12.")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(width: 260, alignment: .leading)
            }
        }
        .padding(18)
        .frame(width: 980, height: 700)
    }

    private func slider(_ title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: "%.2f", value.wrappedValue)).foregroundColor(.secondary).monospacedDigit()
            }
            Slider(value: value, in: range)
        }
        .font(.system(size: 12))
    }
}

// MARK: - Overlay windows (demo)

final class OverlayController {
    private var topPanel: NSPanel?
    private var dockPanel: NSPanel?
    private var topHost: NSHostingView<AnyView>?
    private var dockHost: NSHostingView<AnyView>?
    weak var settings: GlassSettings?

    func apply(settings: GlassSettings) {
        self.settings = settings
        if settings.showTopBarOverlay { showTop(settings) } else { hideTop() }
        if settings.showDockOverlay { showDock(settings) } else { hideDock() }
    }

    func closeAll() {
        hideTop(); hideDock()
    }

    private func screen() -> NSScreen { NSScreen.main ?? NSScreen.screens.first! }

    private func showTop(_ s: GlassSettings) {
        let scr = screen()
        let frame = scr.frame
        let h: CGFloat = 34
        let rect = NSRect(x: frame.minX + 8, y: frame.maxY - h - 6, width: frame.width - 16, height: h)
        let panel = topPanel ?? makePanel()
        topPanel = panel
        let view = AnyView(GlassBar(s: s, height: h, isDock: false).padding(0))
        if let host = topHost {
            host.rootView = view
        } else {
            let host = NSHostingView(rootView: view)
            topHost = host
            panel.contentView = host
        }
        panel.setFrame(rect, display: true)
        panel.orderFrontRegardless()
    }

    private func showDock(_ s: GlassSettings) {
        let scr = screen()
        let frame = scr.frame
        let w = min(frame.width * 0.42, 620.0)
        let h: CGFloat = 78
        let rect = NSRect(x: frame.midX - w/2, y: frame.minY + 10, width: w, height: h)
        let panel = dockPanel ?? makePanel()
        dockPanel = panel
        let view = AnyView(GlassBar(s: s, height: h, iconCount: 7, isDock: true))
        if let host = dockHost {
            host.rootView = view
        } else {
            let host = NSHostingView(rootView: view)
            dockHost = host
            panel.contentView = host
        }
        panel.setFrame(rect, display: true)
        panel.orderFrontRegardless()
    }

    private func hideTop() { topPanel?.orderOut(nil) }
    private func hideDock() { dockPanel?.orderOut(nil) }

    private func makePanel() -> NSPanel {
        let p = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = false
        p.level = .statusBar
        p.ignoresMouseEvents = true
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        return p
    }
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate {
    let settings = GlassSettings()
    let overlay = OverlayController()
    var statusItem: NSStatusItem!
    var window: NSWindow!

    func applicationDidFinishLaunching(_ notification: Notification) {
        settings.loadFromDefaults()
        setupMenu()
        setupWindow()
        NSApp.setActivationPolicy(.accessory)
    }

    private func setupMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "◧"
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Mở LiquidGlassStudio", action: #selector(openWindow), keyEquivalent: ","))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Bật/Tắt Top Bar Overlay", action: #selector(toggleTop), keyEquivalent: "t"))
        menu.addItem(NSMenuItem(title: "Bật/Tắt Dock Overlay", action: #selector(toggleDock), keyEquivalent: "d"))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Thoát", action: #selector(quit), keyEquivalent: "q"))
        statusItem.menu = menu
    }

    private func setupWindow() {
        let root = ContentView(
            s: settings,
            onApplyOverlay: { [weak self] in
                guard let self else { return }
                self.overlay.apply(settings: self.settings)
                self.settings.saveToDefaults()
            },
            onCloseOverlay: { [weak self] in
                guard let self else { return }
                self.settings.showTopBarOverlay = false
                self.settings.showDockOverlay = false
                self.overlay.closeAll()
                self.settings.saveToDefaults()
            }
        )
        let host = NSHostingView(rootView: root)
        let w = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 980, height: 700),
                         styleMask: [.titled, .closable, .miniaturizable],
                         backing: .buffered, defer: false)
        w.title = "LiquidGlassStudio"
        w.center()
        w.contentView = host
        w.isReleasedWhenClosed = false
        window = w
        w.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func openWindow() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    @objc private func toggleTop() {
        settings.showTopBarOverlay.toggle(); overlay.apply(settings: settings); settings.saveToDefaults()
    }
    @objc private func toggleDock() {
        settings.showDockOverlay.toggle(); overlay.apply(settings: settings); settings.saveToDefaults()
    }
    @objc private func quit() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
