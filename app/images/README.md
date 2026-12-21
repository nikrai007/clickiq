# ClickIQ artwork

All production images live under this directory. Keep names short, lowercase and descriptive. Run `make images` from the repository root after changing artwork.

| File | Use |
| --- | --- |
| [HandShape.swift](mascot/shape/HandShape.swift) | Shared 28-point hand outline for the Mac pointer, menu bar and app icon. The hotspot is (3, 3). |
| [main.swift](icons/macos/main.swift) | Mac icon renderer. Bundling regenerates AppIcon.icns. |
| [clickiq.png](mascot/clickiq.png) | README preview of the Glass and Iris app icon. |
| [favicon.svg](mascot/favicon.svg) | Website favicon and Linux launcher. Keep its outline in sync with the Swift hand. |
| [setup.png](screenshots/setup.png) | Mac onboarding rendered by the packaged demo self-test. |
| [AppSymbol.swift](icons/system/AppSymbol.swift) | Native macOS symbol names. |
| [MenuBarIcon.swift](icons/system/MenuBarIcon.swift) | Menu bar and activity indicator. |
| [desktop-frame.jpg](fixtures/desktop-frame.jpg) | Rust test frame. |

Use sample data for screenshots. Keep manual test output outside this directory. The website can export the favicon during deployment. Do not commit an additional copy.
