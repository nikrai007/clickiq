import ClickIQClient
import SwiftUI

struct PointerSettings: View {
    private var appearance = PointerAppearance()
    @ViewState private var hovering = false
    @ViewState private var pressedAt = Date.distantPast
    @ViewState private var preview = BuddyState.idle

    var body: some View {
        Form {
            Section(header: FormHeader("Live preview")) {
                HStack(spacing: 22) {
                    TimelineView(.animation(minimumInterval: 1 / 30)) { context in
                        let elapsed = context.date.timeIntervalSince(pressedAt)
                        let t = context.date.timeIntervalSinceReferenceDate
                        BuddyView(state: preview, micLevel: 0.5 + 0.4 * sin(t * 5), time: t,
                                  breath: Theme.Motion.reduce ? 0 : (1 - cos(t * (2 * .pi / Theme.Buddy.breathPeriod))) / 2,
                                  burst: preview == .done ? elapsed : nil, hovering: hovering,
                                  pressing: elapsed < 0.14)
                            .scaleEffect(appearance.scale)
                            .overlay {
                                if elapsed < 0.6 {
                                    ClickRing(elapsed: elapsed)
                                        .offset(x: -11 * appearance.scale, y: -11 * appearance.scale)
                                }
                            }
                    }
                    .frame(width: 68, height: 64)
                    Picker("State", selection: $preview) {
                        ForEach(BuddyState.allCases, id: \.self) { state in
                            Text(state == .idle ? "Idle" : state.word).tag(state)
                        }
                    }
                    Button("Test click") { pressedAt = Date() }
                        .onHover { hovering = $0 }
                }
            }
            Section(header: FormHeader("Appearance")) {
                Picker("Style", selection: appearance.$finish) {
                    ForEach(PointerFinish.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }.pickerStyle(.segmented)
                Picker("Color", selection: appearance.$palette) {
                    ForEach(PointerPalette.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                HStack {
                    ColorPicker("Custom color", selection: Binding(get: { appearance.color }, set: appearance.setCustom),
                                supportsOpacity: false)
                    if appearance.palette == .custom {
                        Text(String(format: "#%06X", appearance.customRGB)).monospaced()
                    }
                }
                HStack {
                    Slider(value: appearance.$size, in: PointerDefaults.sizes, step: 1) { Text("Size") }
                    Text("\(Int(28 * appearance.scale)) pt").monospacedDigit()
                }
                Button("Reset to defaults") {
                    appearance.finish = PointerAppearance.defaultFinish
                    appearance.palette = PointerAppearance.defaultPalette
                    appearance.customRGB = PointerDefaults.customRGB
                    appearance.size = PointerDefaults.size
                }
            }
        }
    }
}
