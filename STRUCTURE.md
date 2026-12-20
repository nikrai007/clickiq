# Structure

Everything in this repository, and what belongs where. Read this before creating a file.

```
ClickIQ/
│
├── dev/                        # THE PROJECT. All code, all commits.
│   ├── app/                    # Flutter client — Windows, macOS, Android, web
│   └── api/                    # backend service
│
├── docs/                       # why things are the way they are
│   ├── decisions.md            # decisions + the reason + what we rejected
│   └── data-model.md           # jump fields, units, storage (when it exists)
│
├── toolkit/                    # everything we depend on, one row each
│   └── README.md               # tools, APIs, GitHub repos + notes
│
├── releases/                   # shipped builds, one folder per platform/version
│   ├── README.md               # release process + latest version per platform
│   ├── TEMPLATE.md             # release-notes template
│   ├── android/README.md       # build command; version folders appear on first release
│   ├── windows/README.md
│   ├── macos/README.md
│   └── ios/README.md           # deferred until signing is decided
│
├── reference/                  # PERSONAL. git-ignored. never committed.
│   ├── repos.md                # repos to study
│   ├── notes/                  # what we learned, per repo/feature
│   ├── tasks.md                # work queue
│   ├── agents.md               # which agent was used for what
│   └── upstream/               # cloned repos, read-only
│
├── AGENTS.md                   # rules + folder map for any coding agent
├── STRUCTURE.md                # this file
├── README.md
├── LICENSE
└── .gitignore
```

## Rules per folder

| Folder | Committed? | Who writes here |
| --- | --- | --- |
| `dev/` | yes | the only place code is written |
| `docs/` | yes | anyone; one topic per file |
| `toolkit/` | yes | update the moment a new tool/API/repo is adopted |
| `releases/` | notes + checksums only | release process, see `releases/README.md` |
| `reference/` | **no** | personal study only |

## Where does X go?

| I have... | It goes in |
| --- | --- |
| a new screen or feature | `dev/app/` |
| a new endpoint or table | `dev/api/` |
| a dependency or API key setup | `toolkit/README.md` |
| a decision ("we use Flutter because...") | `docs/decisions.md` |
| a build to publish | `releases/<platform>/<version>/` |
| something learned from another project | `reference/notes/` |
| an upstream project worth studying | `reference/repos.md` |
| a task for later | `reference/tasks.md` |
| a note about which agent did what | `reference/agents.md` |
