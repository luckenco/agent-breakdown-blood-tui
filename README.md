# agent-breakdown-blood-tui

A standalone, pure-Blood (`0.0.19`) terminal dashboard for analyzing AI coding agent usage across all 6 local harnesses (`pi`, `codex`, `antigravity`, `claude`, `omp`, `opencode`) plus archived `~/traces`.

Built with Blood's first-party native TUI stack (**`pkg/tui`** + **`pkg/terminal`**, zero `pkg/ui` GPU/Metal windowing dependencies, zero C sources). The compiled arm64 release binary links only `/usr/lib/libSystem.B.dylib`.

## Features

- **Full-screen interactive TUI (`tui.run`)**:
  - Truecolor dark dashboard with live resize and responsive layout budgets from wide terminals (`120×38`) down to compact (`80×24`) and ultra-compact (`40×14`, `20×8`, `10×5`) viewports with zero widget overlap.
  - **Header bar**: clickable scope badge, range tabs (`7d | 30d | 90d | 1y`), metric tabs (`tok | sess | msg | cost` with automatic fallback display e.g. `cost→tok`), and group toggle (`by:harness | by:model`).
  - **4 KPI cards**: `TOKENS`, `SESSIONS`, `MESSAGES`, `API-EQUIV COST` with metric-specific accents and `/ day` rates.
  - **Calendar heatmap**: full 7-row truecolor block grid on wide screens, 4-row half-block (`▀`/`▄`) grid on compact screens, calendar-anchored month headers (`JAN..DEC`), weekday labels, `Less … More` legend, pan-to-cursor week slicing on `1y`, subdued tint for active model-less days, and coordinate-aware cell click hit-testing (using pixel mouse `sub_y` for top/bottom half-block selection when supported, defaulting to the upper day on cell-only terminals).
  - **Peak-preserving sparkline**: daily (`7d`/`30d`/`90d`) and weekly (`1y`) bar chart using vertical eighth-blocks (`▁▂▃▄▅▆▇█`), compact Y-axis peak labels, selection highlight, and bar-level click hit-testing.
  - **Hamilton stacked share bar**: overflow-safe largest-remainder allocation with exact 128-bit integer group attribution, unified denominator including unattributed remainder, and display-width-safe legend (`+N more` / `+unattr`).
  - **Interactive breakdown table & modals**: keyboard + mouse wheel + click navigation, nested harness→model drill-down with `Esc` history stack, **Day Inspector** (`d` or click any heatmap cell / sparkline bar), **Model Detail** (with embedded daily trend sparkline), **Help** overlay (`?`), and live disk/cache refresh (`r`) preserving the selected calendar date across midnight rollovers.
- **Fast CLI snapshot mode**: `--once` / `--ascii` (and automatic non-TTY piped fallback) prints a compact ANSI summary, heatmap, and breakdown table.
- **6-harness data engine + v5 disk cache**:
  - Parses Pi, Codex (`state_5.sqlite` + `.jsonl`/`.jsonl.zst` rollouts + prompt history), Antigravity (`~/.gemini/antigravity-cli/brain`), Claude Code, OMP, OpenCode (`opencode.db`), and `~/traces`.
  - Tiered API-equivalent cost estimation overlaid with `@earendil-works/pi-ai` pricing catalogs.
  - Incremental mtime/size/timezone/pricing-invalidated cache stored at `~/.cache/agent-breakdown-blood-tui/cache-v1.json` (respects `XDG_CACHE_HOME`).

## Build & Test

Requires Blood `0.0.19` (`~/.blood/bin/blood`):

```sh
blood check
BLOOD_NO_VERDICT_CACHE=1 blood test --release
blood build --release -o ./agent-breakdown-blood-tui
```

## Usage

```sh
./agent-breakdown-blood-tui [7d|30d|90d|1y] [options]
```

### CLI Options

| Flag | Description |
| --- | --- |
| `7d \| 30d \| 90d \| 1y` | Initial time window (default: `30d`) |
| `--harness <list>` | Filter harnesses (`all`, `pi`, `codex`, `antigravity`/`agy`, `claude`, `omp`, `opencode`; comma-separated) |
| `-g, --group <harness\|model>` | Grouping mode (default: `harness` for `all`/multi, `model` for single harness) |
| `-m, --metric <tokens\|sessions\|messages\|cost>` | Initial metric (default: `tokens`) |
| `--once` | Print non-interactive ANSI snapshot and exit |
| `--ascii` | Print ANSI block snapshot and exit |
| `--sessions-dir <dir>` | Override Pi sessions directory and filter to Pi-only mode (bypasses disk cache reuse) |
| `--no-cache` | Bypass disk cache and re-scan all sources |
| `-h, --help` | Print CLI help and exit |

### Interactive Keybindings & Mouse

| Input | Action |
| --- | --- |
| `1` `2` `3` `4` or `←`/`→` or `h`/`l` | Switch time range (`7d`, `30d`, `90d`, `1y`) |
| `Tab` / `Shift+Tab` or `m` | Cycle metric (`tokens`, `sessions`, `messages`, `cost`) |
| `g` | Toggle grouping (`by:harness` / `by:model`) |
| `f` / `a` | Cycle harness filter / reset to `all` |
| `↑`/`↓`, `j`/`k`, `PgUp`/`PgDn`, `Home`/`End`, mouse wheel | Navigate breakdown table |
| `Enter` / click row | Drill into harness models, or open Model Detail modal |
| `Esc` | Close open modal, or drill back up the history stack |
| Click modal backdrop | Close open modal |
| `[` / `]` | Step Day Inspector cursor day-by-day |
| `d` / click heatmap cell or sparkline bar | Open Day Inspector for that date (half-block lower day requires pixel mouse reporting) |
| `r` | Reload live session data from disk & cache |
| `?` | Open Keyboard Shortcuts modal (or close any open modal) |
| `q` / `Ctrl-C` | Quit cleanly (restoring alt-screen & cursor) |

## Benchmarks

Measured on Apple Silicon (`30d --once --ascii`, 6 harnesses, ~5,000+ session/rollout files including zstd archives) vs the Node.js reference (`agent-breakdown.mjs`):

| Implementation / Mode | Wall Time | Speedup vs JS |
| --- | --- | --- |
| `agent-breakdown.mjs` (Node.js baseline) | `6.609s` | `1.0×` |
| `agent-breakdown-blood-tui` cold (`--no-cache`) | `1.135s` | **`5.8×`** |
| `agent-breakdown-blood-tui` cold (initial cache write) | `1.356s` | **`4.9×`** |
| `agent-breakdown-blood-tui` warm (median of 5 runs) | **`0.048s`** | **`137×`** |

Release binary: `4.7 MB` arm64 executable linking only `/usr/lib/libSystem.B.dylib`.
