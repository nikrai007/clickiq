# Contributing to ClickIQ

Start from main. Keep a change focused and describe how to reproduce the issue. Use a synthetic task and a disposable window when testing desktop input. Use conventional commits such as `fix(app): keep the setup footer visible`.

## Checks

- Run `make images` for artwork and README changes.
- Run `make test-python` for service changes, `make test-swift` for the Mac app and `make test-clients` for Rust clients.
- Edit `shared/personalization.json` and run `python3 scripts/personalization.py` to regenerate the Swift catalog. Verify with `python3 scripts/personalization.py --check`.
- Describe manual checks and any platforms you could not test. For UI changes check light and dark mode, keyboard navigation and VoiceOver.

## What belongs in Git

Commit source, manifests, pinned dependencies, tests, synthetic fixtures, reviewed documentation and original artwork. Keep application images in [app/images](app/images/README.md). Include the required notices with distributed code.

Keep credentials, device profiles, local logs, manual screenshots, private references, caches and generated bundles out of Git. Put installers on GitHub Releases. Inspect `git diff --cached` before committing. Report vulnerabilities using [SECURITY.md](SECURITY.md).
