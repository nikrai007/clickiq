# macOS

Build: `flutter build macos --release`. Ship as a `.dmg` or zipped `.app`.

Unsigned builds trigger Gatekeeper warnings; record the "right-click → Open" step in the release notes until signing is set up.

Each version gets a folder `vX.Y.Z/` holding `release-notes.md` and `SHA256SUMS.txt`. The build goes on the GitHub Release.
