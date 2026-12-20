# Decisions

Newest first. One entry per decision that would be annoying to reverse. Keep it to a few lines.

---

## 2026-12-20 — One Flutter app for all platforms

Windows, macOS, Android and web from one Flutter codebase. iOS skipped for now: signing and App Store overhead, and nothing in the design blocks adding it later.

## 2026-12-20 — Separate API, offline-first app

The app stores jumps locally and syncs to the API. This keeps logging usable at the dropzone with no signal. Postgres on the server, SQLite on the device.

## 2026-12-20 — Metres and seconds

Store metres and seconds, timestamps in UTC. Feet are a display conversion only.

## 2026-12-20 — Upstream code is read, not copied

Existing open-source skydiving projects live in `reference/upstream/` for study. We write our own implementation and record what we learned in `reference/notes/`. GPL projects stay reference-only.

## 2026-12-20 — Apache-2.0

Permissive, fine for an open-source app that may later be offered as a hosted service.
