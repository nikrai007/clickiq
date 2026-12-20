# Releases

Builds are published one folder per platform, one folder per version.

```
releases/
├── android/
│   └── v0.1.0/        release-notes.md, SHA256SUMS.txt   (apk on GitHub Releases)
├── windows/
│   └── v0.1.0/        release-notes.md, SHA256SUMS.txt   (zip on GitHub Releases)
├── macos/
│   └── v0.1.0/        release-notes.md, SHA256SUMS.txt   (dmg on GitHub Releases)
└── ios/               not built yet — see ios/README.md
```

Version folders are created when that platform's first build ships. Nothing here is a binary; Git holds only notes and checksums.

## What goes in a version folder

| File | Committed | What it is |
| --- | --- | --- |
| `release-notes.md` | yes | what changed, API version it targets |
| `SHA256SUMS.txt` | yes | checksums of the build |
| the build itself (`.apk`, `.zip`, `.dmg`) | no | attached to the GitHub Release, not committed |

Binaries stay out of Git: every version would add tens of megabytes forever. GitHub Releases is where people download them. If a build ever must live in the repo, add it with Git LFS and note it here.

## Version numbering

`vMAJOR.MINOR.PATCH`, same version on every platform — it is one app. Pre-releases: `v0.2.0-rc.1`.

## Cutting a release

1. Merge everything into `main`, tests green.
2. Build per platform.
3. Create `releases/<platform>/vX.Y.Z/`, add `release-notes.md` (from `TEMPLATE.md`) and `SHA256SUMS.txt`.
4. Tag `vX.Y.Z`, create the GitHub Release, attach the binaries.
5. Update the table below.

## Latest

| Platform | Version | Date | Notes |
| --- | --- | --- | --- |
| Android | - | - | - |
| Windows | - | - | - |
| macOS | - | - | - |
| iOS | - | - | not built yet |
