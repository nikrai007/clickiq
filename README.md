<p align="center">
  <img src="app/images/mascot/clickiq.png" width="112" height="112" alt="ClickIQ glass hand">
</p>

<h1 align="center">ClickIQ</h1>

<p align="center"><strong>Describe a task. Preview the steps. Choose how much control to give.</strong></p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="#choose-a-mode">Modes</a> ·
  <a href="#connect-a-model">Models</a> ·
  <a href="#privacy-and-permissions">Privacy</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

ClickIQ is an open-source desktop assistant for tasks you can describe in words. Type a request or use push-to-talk. You can review a proposed action, ask ClickIQ to point out a control, or let it interact with an app. Start with the scripted demo to explore the interface without an API key.

**Version 0.1.0 · Development preview · [MIT](LICENSE)**

<p align="center">
  <img src="app/images/screenshots/setup.png" width="720" alt="ClickIQ on macOS showing the provider picker and Demo model during setup">
</p>

## Platform support

| Platform | Available today |
| --- | --- |
| macOS 14+ on Apple silicon | SwiftUI desktop app, menu bar, optional Dock icon, pointer overlay and voice controls |
| Windows | Rust command-line preview, MSI tooling and a PowerShell/WPF personalization dialog |
| Linux | Rust command-line preview, AppImage tooling and a GTK 3 personalization dialog |
| Android and iOS | Planned. No mobile builds yet. |

This repository publishes source. Check [GitHub Releases](https://github.com/nikrai007/clickiq/releases) for available installers. A build you sign locally is intended for testing on your own Mac.

## Quick start

### Try the terminal demo

Use Python 3.11 or newer and Make. Run these commands in a terminal on macOS or Linux.

```sh
git clone https://github.com/nikrai007/clickiq.git
cd clickiq
make brain-only
make demo
```

The demo uses a scripted planner and a local safety checker. It prints a plan without posting clicks or keystrokes. It does not measure how a live model would perform.

### Build the Mac app

Install the Command Line Tools with Swift 6 and use the same checkout.

```sh
make app-adhoc
make open
```

1. Select **Demo model** on the Agent page and click **Continue**.
2. Read what ClickIQ can share. Review each permission separately. You can return to setup from **Settings → General**.
3. Open the command box from the hand in the menu bar. Try “scroll down” in a disposable window.
4. Right-click the menu bar icon for **Settings**. Enable **Show in Dock** under **General** if you prefer launching from the Dock.

Ad-hoc rebuilds can require fresh macOS permissions. For repeat development, review the local signing steps in [the installer](scripts/install.sh) before running `make app`. Use `make app-debug` for development and `make dmg` for a bundled installer. The DMG build downloads its pinned runtime and wheels.

### Windows and Linux

See the [client guide](clients/README.md) and [Windows instructions](clients/windows/README.md) for building and testing the Rust clients. After building, run `clickiq-windows.exe --personalization` or `clickiq-linux --personalization`. Linux graphical settings require Python 3 with GTK 3 and PyGObject. Use `--personalization --show` to inspect preferences without a graphical session. Desktop feature coverage differs by platform.

## Choose a mode

| Mode | Example request | What to expect |
| --- | --- | --- |
| Dry run | “Show me how you would search for a file.” | Inspect the proposed steps without sending input. |
| Guide | “Where is the export button?” | Follow the pointer and perform the action yourself. |
| Background | “Scroll through this document.” | ClickIQ attempts supported actions in the target app. Compatibility varies. |
| Drive | “Open the search box.” | ClickIQ can use the shared pointer and keyboard with permission. |

Start with a non-sensitive app. **Press Escape twice to stop a task on macOS.** Verify the target and the proposed action before allowing changes. A model can misunderstand an instruction or select the wrong control.

## Connect a model

Open **Settings → Models** on macOS. Built-in choices include OpenAI, Anthropic, Gemini, OpenRouter, DeepSeek and Ollama. For screen tasks, select a model that accepts images.

### Bring your own endpoint

Choose **+ Add Custom Provider** during setup or in Models. Give the profile a recognizable name.

| Field | Example |
| --- | --- |
| API format | OpenAI Chat Completions or Anthropic Messages |
| Base URL | `https://gateway.example/v1` or `http://127.0.0.1:8000/v1` |
| API key | Enter in the secure field. A local OpenAI-compatible server may allow an empty key. |
| Model ID | Use the exact identifier from your server. |

Include the API version path if the server expects it. ClickIQ adds the endpoint suffix. **Fetch Models** and **Test Connection** query `/models`. A successful check confirms access to that endpoint only. If the gateway omits model discovery, enter the ID manually. Select **Save and Use** to activate the profile. Use the app's automatic local service startup for custom profiles.

## Make it yours

On macOS, open **Settings → Personalization**.

- **Customize Pointer** offers Glass, Matte, Solid and Outline with presets, a custom colour and adjustable size. The default is Glass with Iris.
- **Customize Theme** offers Frosted Iris, Neon Aurora and Midnight Crystal. The default is Frosted Iris with Georgia. Light and dark appearance follow macOS.
- **General** controls the Dock, menu bar, background behaviour and opening at login. One icon stays accessible. The activity indicator can appear while the microphone or a task is active.

## Privacy and permissions

The desktop client communicates with a local service using a WebSocket. The service can call a remote provider. Running the service locally does not by itself keep your data on the device.

| Permission or data | What to review |
| --- | --- |
| Screen Recording | Screen images and visible text can reach the selected model. Prefer a single app in Private mode. |
| Accessibility | Allows interaction with controls and input. Grant it only when you need those capabilities. |
| Microphone | Voice can go to the selected transcription or live service. Check voice settings before speaking. |
| Provider credentials | The Mac app uses Keychain. Only enter a key for an endpoint you trust. |
| Safety checks and history | Check the recipients shown during setup. Review locally retained history and logs before sharing diagnostics. |

Dry run prevents input from being posted. A hosted planner can still receive data. Avoid screens containing passwords, private correspondence or payment details. See [Security](SECURITY.md) for reporting concerns privately.

## How it works

The client captures the selected context and sends a request to the service. The planner returns actions. ClickIQ checks each proposed action against the selected mode and applicable safeguards before execution. The client reports the result for the next step.

| Directory | Responsibility |
| --- | --- |
| [app](app/) | Swift application, UI, shared artwork and native tests |
| [clients](clients/) | Rust protocol, shared client logic and platform adapters |
| [src/clickiq](src/clickiq/) | Python service, providers, audio and safety checks |
| [protocol](protocol/) | Session schema and examples |
| [shared](shared/) | Personalization catalog |
| [tests](tests/) | Automated checks and synthetic fixtures |

## Development

```sh
make images
make test-python
make test-swift
make test-clients
```

Run Swift checks on a Mac and install Rust for client tests. See the [Makefile](Makefile) for platform-specific targets. Historical benchmark fixtures support regression work. They are not performance guarantees for this preview.

### Troubleshooting

- **No Dock icon** — The Mac app starts in the menu bar. Reopen ClickIQ from Finder to bring up the command box.
- **Model list unavailable** — Verify the URL and authentication format, then try a manual model ID.
- **Permission lost after rebuilding** — Check the installed copy in System Settings → Privacy & Security. Avoid running multiple copies.
- **Unexpected behaviour** — Stop the task, switch to Dry run and reproduce with a non-sensitive example.

## Contributing and license

Read [CONTRIBUTING.md](CONTRIBUTING.md) before sending a change. Include the platform, steps to reproduce and tests you ran in [issues](https://github.com/nikrai007/clickiq/issues) and pull requests.

Copyright © 2026 ClickIQ contributors. Distributed under the [MIT License](LICENSE). See [third-party notices](THIRD_PARTY_NOTICES.md) for the original copyright and permission notice covering inherited code.
