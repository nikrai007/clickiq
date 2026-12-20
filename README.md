# ClickIQ

Open-source skydiving logbook and jump-analysis app: Windows, macOS, Android, web, plus its API. Apache-2.0.

```
.
├── dev/         # the actual project — code, tests, Docker. All development happens here.
├── docs/        # decisions and notes about the project
├── toolkit/     # every tool, API and GitHub repo we use, in one place
├── releases/    # builds per platform (android, windows, macos, ios) and version
├── reference/   # personal study material — git-ignored, never committed
├── STRUCTURE.md # full folder map: what goes where
├── AGENTS.md    # rules for any coding agent
├── README.md
└── LICENSE
```

## Start

```bash
cd dev
```

Everything else in this repo is documentation and reference material.

## Ground rules

1. All code and commits live in `dev/`. Nothing outside this folder.
2. Never copy code from `reference/upstream/`. Read it, write a note in `reference/notes/`, then build our own.
3. `reference/` is personal and git-ignored — it never appears in a commit.
4. New tool or API in use → add it to `toolkit/README.md`.
5. Decisions worth remembering → `docs/decisions.md`.
6. Releases go in `releases/<platform>/<version>/`; binaries are attached to GitHub Releases, not committed.
