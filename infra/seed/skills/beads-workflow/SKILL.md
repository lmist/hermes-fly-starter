---
name: beads-workflow
description: "Use when tracking work with bd (beads) on this box."
version: 1.0.0
author: hermes-fly-starter
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [beads, bd, task-tracking, dolt, workflow]
    category: productivity
    related_skills: []
---

# Beads (bd) Workflow

## When to Use

- Tracking multi-step work on this box (missions, blocked items, tooling fixes) — bd is the structured task memory here.
- Picking work back up after a handoff or compaction: `bd ready` is the first stop.
- Ending a session with work still open: leave a bead whose description names the exact next move.

Convention: bd (gastownhall/beads) is the structured task memory on this box. Real multi-step work gets beads — one bead per actual work item, closed when done with a reason. No zombie issues, no placeholder beads.

## Setup

- Binary: `/opt/data/.local/bin/bd` (install from the gastownhall/beads GitHub release). Not on the default PATH, so call it by absolute path.
- Workspace: `/opt/data/.beads` (dolt embedded mode, issue prefix `data-`).
- Telemetry: off (`bd metrics off`).

## Commands

```bash
bd where                                   # workspace resolution
bd ready                                   # claimable work (no active blockers)
bd create "title" -d "desc" -l a,b [--context "..."]   # → prints data-<hash>
bd show data-xxx
bd update data-xxx                         # claim, status; deps: --deps 'blocked-by:data-yyy'
bd close data-xxx --reason "why"
```

## Pitfalls

- `bd close` takes `--reason` — there is no `-n` shorthand.
- `bd init --stealth` for a clean init (no AGENTS.md / IDE recipe writes); there is no recipe for Hermes, so don't install a foreign one.
- dolt embedded writes its journal under `<workspace>/.beads/embeddeddolt` on the project's volume: init/create fails with "no space left on device" when that volume has no headroom. A failed init leaves a partial `.beads/` — `rm -rf .beads` before retrying.
- This box: /opt/data is a small volume (often near full); the root FS has several GB free. Stage large artifacts on /tmp.
- If the shell's cwd is deleted mid-session, every command fails at cd — pass an explicit workdir to the terminal tool.
