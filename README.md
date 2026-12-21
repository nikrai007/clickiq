<p align="center">
  <img src="app/images/mascot/clickiq.png" width="112" height="112" alt="ClickIQ glass hand">
</p>

<h1 align="center">ClickIQ</h1>

<p align="center"><strong>Ask ClickIQ to point out a button, preview a task or operate an app.</strong></p>

<p align="center">
  <a href="https://github.com/nikrai007/clickiq/actions/workflows/ci.yml"><img src="https://github.com/nikrai007/clickiq/actions/workflows/ci.yml/badge.svg?branch=main" alt="Continuous integration on main"></a>
  <br>
  <strong>0.1.0 · Development preview</strong> · <a href="LICENSE">MIT</a>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> ·
  <a href="#choose-a-mode">Modes</a> ·
  <a href="#command-line">CLI</a> ·
  <a href="#connect-a-model">Models</a> ·
  <a href="#make-it-yours">Personalization</a> ·
  <a href="#privacy-and-permissions">Privacy</a> ·
  <a href="#faq">FAQ</a>
</p>

ClickIQ is an open-source desktop assistant you control by typing or talking. Imagine you need to export a document from an unfamiliar app. Ask **“Where is Export?”** in Guide mode and follow the pointer. Want to see the whole sequence first? Switch to Dry run and ask **“How would you export this document as a PDF?”**

<p align="center">
  <a href="app/images/screenshots/setup.png"><img src="app/images/screenshots/setup.png" width="720" alt="ClickIQ setup on macOS with the Demo model selected and provider options visible"></a>
  <br>
  <em>First launch on macOS. Choose Demo model to explore without an API key.</em>
</p>

| I want to… | Start here |
| --- | --- |
| Try ClickIQ without granting control | [Run the scripted demo](#try-the-terminal-demo) |
| Use voice or follow the on-screen pointer | [Set up the Mac app](#build-the-mac-app) |
| Try the Windows or Linux preview | [Build a desktop client](#windows-and-linux) |
| Connect a local server or team gateway | [Add a custom provider](#bring-your-own-endpoint) |
| Understand what reaches a provider | [Review data and permissions](#privacy-and-permissions) |
| Contribute a change | [Explore the architecture](#how-it-works) · [Run checks](#development) |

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

## Command line

After `make brain-only`, run these commands from the repository root. They use the same Python environment as `make demo`.

```sh
# Inspect the available commands and run options
.venv/bin/python -m clickiq.cli --help
.venv/bin/python -m clickiq.cli run --help

# Check permissions and provider configuration
.venv/bin/python -m clickiq.cli doctor

# Reproduce the scripted demo with the input policy made explicit
.venv/bin/python -m clickiq.cli run --provider fake:demo --decider local --dry-run --text "show me a dry run"
```

The CLI defaults to `--dry-run`. Use `--max-turns` to bound a session. The `--live` flag enables real mouse and keyboard input. Only enable it after checking the target window and the plan.

> [!NOTE]
> `doctor --ping` sends a test request to each provider with a configured key. Use plain `doctor` first when troubleshooting credentials.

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

On macOS, right-click the menu bar hand and open **Settings → Personalization**.

- **Customize Pointer** offers Glass, Matte, Solid and Outline with presets, a custom colour and adjustable size. The default is Glass with Iris.
- **Customize Theme** offers Frosted Iris, Neon Aurora and Midnight Crystal. The default is Frosted Iris with Georgia. Light and dark appearance follow macOS.

**Settings → General** controls the Dock, menu bar, background behaviour and opening at login. One icon stays accessible. The activity indicator can appear while the microphone or a task is active.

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

```mermaid
flowchart LR
    A[Desktop client] -->|Task and context| B[Local service]
    B -->|Request| C[Selected model]
    C -->|Proposed step| B
    B --> D{Mode and safety checks}
    D -->|Preview or guide| E[Show the user]
    D -->|Allowed action| F[Desktop input]
    D -->|Blocked| G[Stop or ask]
    F -->|Result| A
```

The desktop client and local service share a [WebSocket protocol](protocol/README.md). The client supplies the selected context and reports the result of each action. The planner can use that feedback to decide the next step. For the exact events and payloads, see the [versioned JSON schema](protocol/clickiq-protocol.v1.json).

### Repository map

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

## FAQ

<details>
<summary><strong>Can I try ClickIQ without a subscription?</strong></summary>

Yes. Run `make demo` or choose **Demo model** during Mac setup. The demo follows a script. To interpret your own requests, connect a model such as a compatible local model through Ollama.

</details>

<details>
<summary><strong>Does Dry run keep everything on my computer?</strong></summary>

Dry run controls whether ClickIQ sends input to apps. Your choice of planner, safety checker and voice service determines where data goes. Review all three before opening sensitive content.

</details>

<details>
<summary><strong>Can I use a gateway that does not list its models?</strong></summary>

Enter the model ID manually in the custom provider profile. Check that the gateway accepts the selected API format and supports images for screen tasks. Model discovery and inference are separate requests.

</details>

<details>
<summary><strong>How do I stop a task on macOS?</strong></summary>

Press **Escape twice**. Check the target app for changes already made before retrying in Dry run.

</details>

## Troubleshooting

- **No Dock icon** — The Mac app starts in the menu bar. Reopen ClickIQ from Finder to bring up the command box.
- **Model list unavailable** — Verify the URL and authentication format, then try a manual model ID.
- **Permission lost after rebuilding** — Check the installed copy in System Settings → Privacy & Security. Avoid running multiple copies.
- **Unexpected behaviour** — Stop the task, switch to Dry run and reproduce with a non-sensitive example.

## Contributing and license

Read [CONTRIBUTING.md](CONTRIBUTING.md) before sending a change. Include the platform, steps to reproduce and tests you ran in [issues](https://github.com/nikrai007/clickiq/issues) and pull requests.

Copyright © 2026 ClickIQ contributors. Distributed under the [MIT License](LICENSE). See [third-party notices](https://github.com/nikrai007/clickiq/blob/7f4506fb2d24c0a7053ef23356689ac54578156f/THIRD_PARTY_NOTICES.md) for the original copyright and permission notice covering inherited code.
