# AGENTS.md

Read `STRUCTURE.md` first — it maps every folder and says where each kind of file goes. Then only open the files you need.

## What this is

**ClickIQ** — an open-source skydiving logbook and jump-analysis app (Windows, macOS, Android, web) with its own API. Freefall is only a reference project, not our name. Not an AI/agent project. No agent, prompt or LLM code belongs here.

## Folders

| Folder | What it is | Edit? |
| --- | --- | --- |
| `dev/` | The project. App, API, tests, Docker, CI. All code and all commits happen here. | yes |
| `docs/` | Why things are the way they are: decisions, data model, plans. | yes |
| `toolkit/` | One place listing every tool, API and GitHub repo we use, with links and notes. Update it whenever we adopt something new. | yes |
| `releases/` | Shipped builds by platform and version: `android/`, `windows/`, `macos/`, `ios/`. Notes + checksums in Git; binaries on GitHub Releases. | yes |
| `reference/` | **Personal, git-ignored.** Imported repos to study, our notes, task queue, agent touch points. Never committed. | yes, but never commit |

## Rules

1. **Stay inside this repository.** No writes to `~`, `/tmp`, `/opt`, no global installs. Caches, SDKs and temp files go in `dev/` (`.cache/`, `.tmp/`) and are git-ignored.
2. **Never copy upstream code** into `dev/`. Read → note in `reference/notes/` → re-implement → credit the source. GPL/AGPL upstreams are read-only.
3. **`reference/` never reaches Git.** It is ignored on purpose and stays local.
4. **Keep it small.** No dependency, service, config file or CI job without a reason written down in `docs/` or `toolkit/`.
5. **No agent/AI scaffolding** in `dev/`.
6. Store metres and seconds, timestamps in UTC. Feet are display-only.
7. Conventional Commits, e.g. `feat(app): log a jump offline`.

## Before you finish

- Tests pass (`cd dev && make test` once the Makefile exists).
- Nothing was written outside the repo.
- No upstream code was copied.
- You added nothing the task did not ask for.
