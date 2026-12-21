<p align="center">
  <img src="app/images/mascot/clickiq.png" width="112" height="112" alt="ClickIQ glass hand">
</p>

<h1 align="center">ClickIQ</h1>

<p align="center"><strong>Ask ClickIQ to point out a button, preview a task or operate an app.</strong></p>

<p align="center">
  <a href="https://github.com/nikrai007/clickiq/actions/workflows/ci.yml"><img src="https://github.com/nikrai007/clickiq/actions/workflows/ci.yml/badge.svg?branch=main" alt="Continuous integration on main"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-19734D" alt="License MIT"></a>
  <a href="#build-the-mac-app"><img src="https://img.shields.io/badge/macOS-14%2B-222333?logo=apple" alt="macOS 14 or later"></a>
  <a href="#windows-and-linux"><img src="https://img.shields.io/badge/Windows-CLI_preview-076CC1" alt="Windows CLI preview"></a>
  <a href="#windows-and-linux"><img src="https://img.shields.io/badge/Linux-CLI_preview-525265?logo=linux&logoColor=white" alt="Linux CLI preview"></a>
  <br><strong>ClickIQ 0.1.0 · Open source · Development preview</strong>
</p>

<p align="center">
  <a href="https://github.com/nikrai007/clickiq/raw/refs/heads/main/app/images/promo/clickiq-promo.mp4">
    <img src="app/images/promo/clickiq-preview.gif" width="840" alt="ClickIQ practice demo. The hand follows a voice request, types Jev into Directory, clicks Search and finds one match.">
  </a>
  <br>
  <a href="https://github.com/nikrai007/clickiq/raw/refs/heads/main/app/images/promo/clickiq-promo.mp4"><strong>▶ Download the 25-second demo with sound</strong></a> · MP4 · 1080p · 5 MB
</p>

<p align="center">
  <a href="#how-it-works">How it works</a> ·
  <a href="#pointer-states">Pointer states</a> ·
  <a href="#quick-start">Quick start</a> ·
  <a href="#choose-a-mode">Modes</a> ·
  <a href="#command-line">CLI</a> ·
  <a href="#connect-a-model">Models</a> ·
  <a href="#make-it-yours">Personalization</a> ·
  <a href="#privacy-and-permissions">Privacy</a> ·
  <a href="#faq">FAQ</a>
</p>

ClickIQ is an open-source desktop assistant you control by typing or talking. Imagine you need to export a document from an unfamiliar app. Ask **“Where is Export?”** in Guide mode and follow the pointer. Want to see the whole sequence first? Switch to Dry run and ask **“How would you export this document as a PDF?”**

<table>
<tr>
<td width="38%" align="center">
<a href="app/images/screenshots/task-progress.png"><img src="app/images/screenshots/task-progress.png" width="278" alt="Sample Mac menu bar panel showing completed search steps, the pending Search action and Stop"></a>
</td>
<td valign="top">

### Follow a task from the menu bar

**“Search the directory for Jev.”**

The sample panel shows what ClickIQ heard, which steps have finished and what it wants to do next.

- **Check the request.** Catch a misheard name before it becomes a search.
- **Follow the steps.** The field is selected and the name is entered. Pressing Search is still pending.
- **Stay in control.** Stop the task if the target looks wrong. Check the result before moving on.

This is a sample task with fictional data. The Demo model previews steps without operating your apps.

[Try the demo](#quick-start) · [Compare modes](#choose-a-mode) · [Review privacy](#privacy-and-permissions)

</td>
</tr>
</table>

| I want to… | Start here |
| --- | --- |
| Try ClickIQ without granting control | [Run the scripted demo](#try-the-terminal-demo) |
| Use voice or follow the on-screen pointer | [Set up the Mac app](#build-the-mac-app) |
| Try the Windows or Linux preview | [Build a desktop client](#windows-and-linux) |
| Connect a local server or team gateway | [Add a custom provider](#bring-your-own-endpoint) |
| Understand what reaches a provider | [Review data and permissions](#privacy-and-permissions) |
| Contribute a change | [Explore the architecture](#architecture) · [Run checks](#development) |

## How it works

Start with **Practice: Directory** in Mac setup. Choose **Show me** to watch a search inside the practice window. You can follow the pointer and the proposed actions without opening your contacts or sharing a real directory.

<p align="center">
  <a href="app/images/screenshots/onboarding-dry-run.png"><img src="app/images/screenshots/onboarding-dry-run.png" width="600" alt="Try it safely screen with a practice directory, Show me, dry run and the double Escape shortcut"></a>
</p>

### From a request to a result

Here is how the same search can play out with a connected model. The exact steps depend on the app, the model and your input mode.

| Stage | What happens | What you can check |
| --- | --- | --- |
| 1 · Ask | Type “Search the directory for Jev” or hold the configured talk shortcut and speak. | Check the name and the active app. |
| 2 · Observe | The client gathers context from the selected screen or app. | Pick one app in Private mode when the rest of the desktop is irrelevant. |
| 3 · Plan | The planner identifies the search field and proposes a step. | In Dry run, inspect the plan without sending input. |
| 4 · Target | The pointer moves towards the control. | In Guide, you click the field yourself. |
| 5 · Act | In an action mode, ClickIQ can enter the name and propose pressing Search. | If a confirmation appears, check the target and the text. Stop if either is wrong. |
| 6 · Check | The next observation lets the planner check the resulting list. | Confirm that the matching record appeared. A click by itself does not establish success. |

> [!TIP]
> On macOS, press **Escape twice** to stop a task. Stopping prevents further steps. It cannot undo a change an app has already accepted.

## Pointer states

<a href="app/images/screenshots/pointer-states.png"><img src="app/images/screenshots/pointer-states.png" width="820" alt="ClickIQ hand in eight states from idle through green completion, with amber waiting and paused indicators and a red error"></a>

These are enlarged stills from the Mac pointer renderer. The table describes the motion you would see during a session.

| State | Visual cue | What it means |
| --- | --- | --- |
| **Idle** | Hand in your chosen finish and colour | Ready for a request. It can follow your cursor when idle. |
| **Listening** | Rings respond to microphone level | Speak your request. The rings show input level, not transcription accuracy. |
| **Thinking** | A highlight sweeps across the hand | The planner is choosing a step. |
| **Working** | The hand glows as it travels towards a target | Follow the target and the task label. |
| **Waiting** | Amber pause mark | Look for a question or pending confirmation. |
| **Paused** | Amber hand held in place | The task is on hold. Read the status before resuming. |
| **Error** | Red hand with an exclamation mark | Read the message and check the target before retrying. |
| **Done** | Green check with a brief expanding ring | The task has reported completion. Inspect the result. |

**Hover and press** are separate from task status. When the hand follows your cursor and detects a supported clickable control, rays appear near the fingertip. Pressing also makes the hand dip when motion is enabled. The rays alone do not mean a click was sent.

[Pointer drawing](app/Sources/ClickIQClient/UI/BuddyViews.swift) · [Target detection](app/Sources/ClickIQClient/UI/Overlay.swift) · [State colours](app/Sources/ClickIQClient/UI/PointerAppearance.swift)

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

<p align="center">
  <a href="app/images/screenshots/setup.png"><img src="app/images/screenshots/setup.png" width="720" alt="ClickIQ setup on macOS with the Demo model selected and provider options visible"></a>
  <br>
  <em>First launch on macOS. Choose Demo model to explore without an API key.</em>
</p>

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

### Fine-tune the Mac controls

<a href="app/images/screenshots/general-settings.png"><img src="app/images/screenshots/general-settings.png" width="540" alt="General settings showing input mode, speed, idle cursor following, screen drawing and pointer speed"></a>

In **Settings → General**, choose how quickly ClickIQ proceeds between steps. If a page takes time to settle after a search, try **Careful**. Pointer speed controls how quickly the hand travels. You can also turn off idle following while keeping the hand available during tasks.

Screen drawings can highlight a field or show numbered steps. Check whether the model can see those drawings in later screenshots before enabling that option.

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

| Your setup | Where to start |
| --- | --- |
| Explore the controls | Choose **Demo model**. No key is needed. |
| Use a hosted model | Select a built-in provider and a model with image input for screen tasks. |
| Run a model on your machine | Choose Ollama or add a compatible loopback endpoint. Review speech and safety services separately. |
| Use a company gateway | Save a named provider profile with its API format, base URL and model ID. |

### Bring your own endpoint

Choose **+ Add Custom Provider** during setup or in Models. Give the profile a recognizable name.

| Field | Example |
| --- | --- |
| API format | OpenAI Chat Completions or Anthropic Messages |
| Base URL | `https://gateway.example/v1` or `http://127.0.0.1:8000/v1` |
| API key | Enter in the secure field. A local OpenAI-compatible server may allow an empty key. |
| Model ID | Use the exact identifier from your server. |

Include the API version path if the server expects it. ClickIQ adds the endpoint suffix. **Fetch Models** and **Test Connection** query `/models`. A successful check confirms access to that endpoint only. If the gateway omits model discovery, enter the ID manually. Select **Save and Use** to activate the profile. Use the app's automatic local service startup for custom profiles.

#### Example · Connect a local vision server

1. Start your compatible server. For this example it exposes OpenAI Chat Completions under `http://127.0.0.1:8000/v1`.
2. Name the profile **Local vision**. Paste the base URL, leaving off `/chat/completions`.
3. Choose **Fetch Models** and select an image-capable ID. If discovery is disabled, copy the exact ID from the server configuration.
4. Choose **Save and Use**. Open a non-sensitive test window in **Dry run** and ask “Where is the search field?” Check whether the answer matches the visible window.
5. To switch back later, open **Models** and choose **Use** beside a saved profile. Check the destination before entering a key after editing a URL or changing formats.

Use HTTPS for remote services. The loopback example assumes a server on the same machine. [See the provider editor and validation rules](app/Sources/ClickIQApp/CustomProvider.swift).

## Make it yours

On macOS, right-click the menu bar hand and open **Settings → Personalization**.

### Customize Pointer

<a href="app/images/screenshots/pointer-finishes.png"><img src="app/images/screenshots/pointer-finishes.png" width="820" alt="Hover previews of Glass in Iris, Matte in Matte Black, Solid in Iris and Outline in Iris"></a>

**Glass + Iris at 28 pt** is the default. Finish and colour are separate choices. Pair Matte with Matte Black for a dark hand or keep the same Iris colour while comparing Solid and Outline.

<a href="app/images/screenshots/customize-pointer.png"><img src="app/images/screenshots/customize-pointer.png" width="540" alt="Customize Pointer settings with live preview, state picker, Test click, style, colour and size"></a>

1. Pick **Glass**, **Matte**, **Solid** or **Outline**.
2. Choose a preset or use **Custom color**. Adjust the size from **21 to 42 pt**.
3. Use the **State** picker to preview Thinking or Done. Choose **Test click** to inspect the press effect.
4. Use **Reset to defaults** to return to Glass and Iris.

### Customize Theme

<a href="app/images/screenshots/theme-palettes.png"><img src="app/images/screenshots/theme-palettes.png" width="820" alt="Light and dark colour samples for Frosted Iris, Neon Aurora and Midnight Crystal"></a>

| Theme | Light accent | Dark accent | Character |
| --- | --- | --- | --- |
| **Frosted Iris** · default | `#6035B9` | `#C8B4FF` | Lavender surfaces and violet controls |
| **Neon Aurora** | `#006C70` | `#71F4DE` | Deep teal with mint highlights |
| **Midnight Crystal** | `#414E96` | `#B4C9FF` | Cool blue and slate surfaces |

<p align="center">
  <a href="app/images/screenshots/theme-iris.png"><img src="app/images/screenshots/theme-iris.png" width="48%" alt="Frosted Iris with Georgia in light appearance"></a>
  <a href="app/images/screenshots/theme-aurora.png"><img src="app/images/screenshots/theme-aurora.png" width="48%" alt="Neon Aurora with Avenir Next in dark appearance"></a>
</p>

The Mac app follows the system light or dark appearance. Under **Interface text**, preview **Georgia** (default), **System**, **Avenir Next** or **Helvetica Neue**. You can change the font without changing your pointer.

[Shared defaults and palette values](shared/personalization.json) · [Mac settings](app/Sources/ClickIQApp/PersonalizationView.swift) · [Windows settings](clients/windows/src/personalization.ps1) · [Linux settings](clients/linux/src/personalization.py)

### Launch and visibility

**Settings → General** controls the Dock, menu bar, background behaviour and opening at login. One icon stays accessible. The activity indicator can appear while the microphone or a task is active.

## Privacy and permissions

<a href="app/images/screenshots/onboarding-disclosure.png"><img src="app/images/screenshots/onboarding-disclosure.png" width="540" alt="Demo privacy disclosure showing on-device processing and the choice between whole screen and one app"></a>

The example above shows the **Demo** configuration. Review the recipients again after changing providers or enabling voice.

The desktop client communicates with a local service using a WebSocket. The service can call a remote provider. Running the service locally does not by itself keep your data on the device.

| Permission or data | What to review |
| --- | --- |
| Screen Recording | Screen images and visible text can reach the selected model. Prefer a single app in Private mode. |
| Accessibility | Allows interaction with controls and input. Grant it only when you need those capabilities. |
| Microphone | Voice can go to the selected transcription or live service. Check voice settings before speaking. |
| Provider credentials | The Mac app uses Keychain. Only enter a key for an endpoint you trust. |
| Safety checks and history | Check the recipients shown during setup. Review locally retained history and logs before sharing diagnostics. |

Dry run prevents input from being posted. A hosted planner can still receive data. Avoid screens containing passwords, private correspondence or payment details. See [Security](SECURITY.md) for reporting concerns privately.

## Architecture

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

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) before sending a change. Include the platform, steps to reproduce and tests you ran in [issues](https://github.com/nikrai007/clickiq/issues) and pull requests.

## License

[![MIT License](https://img.shields.io/badge/License-MIT-19734D?style=for-the-badge)](LICENSE)

**ClickIQ is open source under the [MIT License](LICENSE).** You can use, modify and redistribute it, including commercially. Include the copyright and permission notices in copies or substantial portions of the software.

Copyright © 2026 ClickIQ contributors. See [third-party notices](https://github.com/nikrai007/clickiq/blob/7f4506fb2d24c0a7053ef23356689ac54578156f/THIRD_PARTY_NOTICES.md) for the original copyright and permission notice covering inherited code.
