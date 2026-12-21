import AppIcons
import ClickIQClient
import SwiftUI

struct PersonalizationView: View {
    enum Tab: String, CaseIterable {
        case pointer = "Customize Pointer", theme = "Customize Theme"
    }

    @Binding var tab: Tab
    private let preferences = Personalization.shared

    var body: some View {
        VStack(spacing: 0) {
            OBSegments(label: "Personalization", options: Tab.allCases.map { ($0, $0.rawValue) }, selection: $tab)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20).padding(.top, 12)
            switch tab {
            case .pointer: PointerSettings()
            case .theme: themeControls
            }
        }
    }

    private var themeControls: some View {
        @Bindable var settings = preferences
        return Form {
            Section(header: FormHeader("Color theme")) {
                HStack(spacing: 8) {
                    ForEach(InterfaceTheme.allCases, id: \.self) { theme in
                        themeButton(theme)
                    }
                }
                .padding(.vertical, 4)
                Text("Follows your Mac’s Light or Dark appearance.").font(T.callout).foregroundStyle(P.ink2)
            }
            Section(header: FormHeader("Interface text")) {
                Picker("Font", selection: $settings.font) {
                    ForEach(InterfaceFont.allCases, id: \.self) { font in
                        Text(font.rawValue).font(Font(font.native(size: 13))).tag(font)
                    }
                }
                HStack(spacing: 14) {
                    Text("Aa").font(T.text(size: 30)).foregroundStyle(P.canopy)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Ask ClickIQ to do something").font(T.headline)
                        Text("Voice, settings and task history").font(T.callout).foregroundStyle(P.ink2)
                    }
                }.padding(.vertical, 4)
            }
            Button("Reset theme and font") { preferences.reset() }
        }
    }

    private func themeButton(_ theme: InterfaceTheme) -> some View {
        let selected = preferences.theme == theme
        let colors = theme.colors
        let accent = Color(nsColor: NSColor(hex: colors.button))
        return Button {
            preferences.theme = theme
        } label: {
            VStack(spacing: 7) {
                ZStack(alignment: .leading) {
                    LinearGradient(colors: [Color(nsColor: NSColor(hex: colors.light)),
                                            Color(nsColor: NSColor(hex: colors.highlight)), accent],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    HStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 3).fill(accent).frame(width: 16)
                        VStack(spacing: 5) {
                            Capsule().fill(accent.opacity(0.85))
                            Capsule().fill(accent.opacity(0.3))
                        }.padding(.vertical, 4)
                    }
                    .padding(6).frame(width: 76, height: 40)
                    .background(.white.opacity(0.8), in: RoundedRectangle(cornerRadius: 8))
                    .padding(.leading, 10)
                    if selected {
                        Image(systemName: AppSymbol.checkmarkCircleFill)
                            .symbolRenderingMode(.palette).foregroundStyle(.white, accent)
                            .font(.system(size: 17)).frame(maxWidth: .infinity, alignment: .trailing).padding(.trailing, 6)
                    }
                }.frame(height: 66).clipShape(RoundedRectangle(cornerRadius: 9))
                Text(theme.rawValue).font(T.label).lineLimit(1).minimumScaleFactor(0.85)
            }
            .padding(5)
            .background(selected ? P.canopySoft : Color.clear, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(selected ? P.canopy : P.hairline, lineWidth: selected ? 2 : 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(theme.rawValue)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
