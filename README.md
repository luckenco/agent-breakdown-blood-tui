<p align="center">
  <img alt="bleed: see where your agents bleed. every token on the receipt." src="assets/og.png" width="100%">
</p>

<p align="center">
  <a href="#install"><img alt="macOS and Linux" src="https://img.shields.io/badge/macOS%20%26%20Linux-arm64%20%C2%B7%20x86__64-dc1f3a?style=flat-square&labelColor=0a0a0a"></a>
  <a href="https://blood-lang.org"><img alt="Written in Blood" src="https://img.shields.io/badge/written%20in-Blood-dc1f3a?style=flat-square&labelColor=0a0a0a"></a>
  <img alt="Warm scan: 6.5 ms" src="https://img.shields.io/badge/warm%20scan-6.5%20ms-dc1f3a?style=flat-square&labelColor=0a0a0a">
  <img alt="Binary: 6.1 MB standalone" src="https://img.shields.io/badge/binary-6.1%20MB%20standalone-dc1f3a?style=flat-square&labelColor=0a0a0a">
</p>

<p align="center">
  <a href="#install"><b>Install</b></a> ·
  <a href="#usage"><b>Usage</b></a> ·
  <a href="#harnesses"><b>Harnesses</b></a> ·
  <a href="#speed"><b>Speed</b></a> ·
  <a href="#more"><b>More</b></a>
</p>

<p align="center">
  A fast coding-agent trace breakdown for your terminal.<br>
  It reads six local harnesses and puts every token, session, and API-equivalent dollar on one receipt.
</p>

<p align="center">
  <img alt="bleed 90d -m cost: full-screen Blood TUI with crimson KPI stamp, calendar heatmap, daily trend, share bar, and breakdown table" src="assets/tui-main.png" width="100%">
</p>

<table>
  <tr>
    <td width="50%"><img alt="bleed -g model: per-model breakdown view" src="assets/tui-models.png"></td>
    <td width="50%"><img alt="bleed Day Inspector modal showing single-day harness and cost breakdown" src="assets/tui-day.png"></td>
  </tr>
</table>

<p align="center"><sub>Screens captured from <code>bleed</code> with made-up sessions.</sub></p>

## Install

| With | Run |
|---|---|
| <img alt="nix" src="https://img.shields.io/badge/nix-0a0a0a?style=flat-square&logo=nixos&logoColor=dc1f3a"> | `nix profile install github:luckenco/bleed` |
| <img alt="nix run" src="https://img.shields.io/badge/nix%20run-0a0a0a?style=flat-square&logo=nixos&logoColor=dc1f3a"> | `nix run github:luckenco/bleed -- 30d` |
| <img alt="releases" src="https://img.shields.io/badge/releases-0a0a0a?style=flat-square&logo=github&logoColor=dc1f3a"> | Download prebuilt `macos-arm64`, `macos-x86_64`, `linux-x86_64`, or `linux-arm64` archives from the [releases page](https://github.com/luckenco/bleed/releases) |

macOS releases (`arm64` and `x86_64`) are Developer ID signed and Apple notarized — they run under Gatekeeper out of the box without quarantine workarounds. Each archive contains a single standalone `bleed` binary with no extra runtime assets.

<details>
<summary><b>Install or upgrade from GitHub Releases</b></summary>

<br>

Pick a release tag (e.g. `v0.1.0`), verify the archive against `SHA256SUMS`, and install to `~/.local/bin/bleed`:

```sh
TAG=v0.1.0
VERSION="${TAG#v}"
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64)  TARGET=macos-arm64 ;;
  Darwin-x86_64) TARGET=macos-x86_64 ;;
  Linux-x86_64)  TARGET=linux-x86_64 ;;
  Linux-aarch64) TARGET=linux-arm64 ;;
esac
ARCHIVE="bleed-${VERSION}-${TARGET}.tar.gz"
BASE="https://github.com/luckenco/bleed/releases/download/${TAG}"

DL_DIR="$(mktemp -d)"
curl -fsSLO --output-dir "$DL_DIR" "${BASE}/${ARCHIVE}"
curl -fsSLO --output-dir "$DL_DIR" "${BASE}/SHA256SUMS"
(cd "$DL_DIR" && grep -F "  ${ARCHIVE}" SHA256SUMS | (command -v sha256sum >/dev/null && sha256sum -c - || shasum -a 256 -c -))

mkdir -p ~/.local/bin
tar -xzf "${DL_DIR}/${ARCHIVE}" -C ~/.local/bin bleed
rm -rf "$DL_DIR"
bleed --help
```

To **upgrade**:
- **GitHub Releases:** re-run the snippet above with the new `TAG`.
- **Nix:** `nix profile upgrade bleed`

</details>

<details>
<summary><b>Build it yourself</b></summary>

<br>

Requires [Blood](https://blood-lang.org/) `0.0.28` (`~/.blood/bin/blood`):

```sh
git clone https://github.com/luckenco/bleed
cd bleed
blood check
BLOOD_NO_VERDICT_CACHE=1 blood test
blood build --release -o ./bleed
./bleed
```

</details>

## Usage

Run `bleed` for the interactive TUI, or pass a window and flags:

```sh
bleed [7d|30d|90d|1y] [options]
```

| | Command | What it shows |
|:-:|---|---|
| <img alt="" src=".github/icons/tui.svg" width="24"> | `bleed` | Interactive `30d` dashboard across all 6 harnesses |
| <img alt="" src=".github/icons/receipt.svg" width="24"> | `bleed 30d -m cost` | Opens directly on API-equivalent dollar bleed |
| <img alt="" src=".github/icons/heatmap.svg" width="24"> | `bleed 1y` | Full-year calendar heatmap and weekly trend |
| <img alt="" src=".github/icons/drill.svg" width="24"> | `bleed -g model` | Breakdown grouped by model instead of harness |
| <img alt="" src=".github/icons/trend.svg" width="24"> | `bleed --harness claude,codex` | Filter to one or more harnesses |
| <img alt="" src=".github/icons/pulse.svg" width="24"> | `bleed --once` | Compact non-interactive ANSI snapshot (auto-used when piped) |

<details>
<summary><b>CLI options</b></summary>

<br>

| Flag | Description |
|---|---|
| `7d \| 30d \| 90d \| 1y` | Initial time window (default: `30d`) |
| `--harness <list>` | Filter harnesses (`all`, `pi`, `codex`, `antigravity`/`agy`, `claude`, `omp`, `opencode`; comma-separated) |
| `-g, --group <harness\|model>` | Grouping mode (default: `harness` for `all`/multi, `model` for single harness) |
| `-m, --metric <tokens\|sessions\|messages\|cost>` | Initial metric (default: `tokens`) |
| `--once` | Print non-interactive ANSI snapshot and exit |
| `--ascii` | Print ANSI block snapshot and exit |
| `--sessions-dir <dir>` | Override Pi sessions directory and filter to Pi-only mode (bypasses disk cache reuse) |
| `--theme <blood\|classic>` | Select color theme for this run (`blood` default, or `classic` multi-color per harness; also `BLEED_THEME`) |
| `--no-cache` | Bypass disk cache and re-scan all sources |
| `-h, --help` | Print CLI help and exit |

</details>

<details>
<summary><b>Keys and mouse</b></summary>

<br>

| Input | Action |
|---|---|
| <kbd>1</kbd> <kbd>2</kbd> <kbd>3</kbd> <kbd>4</kbd> or <kbd>←</kbd> <kbd>→</kbd> / <kbd>h</kbd> <kbd>l</kbd> | Switch window (`7d`, `30d`, `90d`, `1y`) |
| <kbd>Tab</kbd> / <kbd>Shift+Tab</kbd> or <kbd>m</kbd> | Cycle metric (`tok`, `sess`, `msg`, `cost`) |
| <kbd>g</kbd> | Toggle grouping (`by:harness` / `by:model`) |
| <kbd>f</kbd> / <kbd>a</kbd> | Cycle harness filter / reset to `all` |
| <kbd>↑</kbd> <kbd>↓</kbd>, <kbd>j</kbd> <kbd>k</kbd>, <kbd>PgUp</kbd>/<kbd>PgDn</kbd>, wheel | Navigate breakdown table |
| <kbd>Enter</kbd> or click row | Drill into harness models, or open Model Detail |
| <kbd>Esc</kbd> or click backdrop | Close modal, or drill back up the history stack |
| <kbd>[</kbd> / <kbd>]</kbd> | Step Day Inspector cursor day-by-day |
| <kbd>d</kbd> or click heatmap / sparkline | Open Day Inspector for that date |
| <kbd>r</kbd> | Reload live traces from disk & cache |
| <kbd>t</kbd> | Toggle color theme (`blood` / `classic`) and save to `~/.config/bleed/theme` *(hidden from the footer bar)* |
| <kbd>?</kbd> | Toggle keyboard shortcuts overlay |
| <kbd>q</kbd> / <kbd>Ctrl+C</kbd> | Quit cleanly |

</details>

## Harnesses

`bleed` scans local trace files read-only — it never phones home or modifies session data:

- **Pi** (`~/.pi/agent/sessions`, `~/traces/pi/sessions`)
- **Codex** (`state_5.sqlite`, `.jsonl` / `.jsonl.zst` rollouts, prompt history)
- **Antigravity** (`~/.gemini/antigravity-cli/brain`)
- **Claude Code** (`~/.claude/projects`, `~/traces/claude/projects`)
- **OMP** (`~/.omp/agent/sessions`, `~/traces/omp/sessions`)
- **OpenCode** (`opencode.db`)

Costs are API-equivalent estimates overlaid with `@earendil-works/pi-ai` pricing catalogs. Incremental checksummed binary caches live under `~/.cache/bleed/` (respects `XDG_CACHE_HOME`) and invalidate automatically when leaf mtimes, sizes, timezone, or pricing hashes change.

## Speed

Measured on Apple Silicon (`--once --ascii`, 6 harnesses, including zstd-compressed archives):

| Mode | Wall Time |
|---|--:|
| Cold `30d` | `~278 ms` |
| Cold `1y` | `~282 ms` |
| Warm `30d` | **`~6.6 ms`** |
| Warm `1y` | **`~6.5 ms`** |

Built with Blood's first-party native TUI stack (`pkg/tui` + `pkg/terminal`, zero GPU/Metal windowing deps, zero C sources). On macOS (`arm64` and `x86_64`), the release binary links only `/usr/lib/libSystem.B.dylib`.

## More

<details>
<summary><b>The look</b></summary>

<br>

Follows [blood-lang.org](https://blood-lang.org/) and [hemorrhage](https://github.com/consolelabs/hemorrhage): near-black (`#0a0a0a`), bone (`#e3e1dd`), and one red (`#dc1f3a`).

- **Stamps:** active window, active metric, active headline total, and the `enter ↵` action sit on `#dc1f3a` crimson.
- **Blood follows the spend:** the #1 harness or model takes crimson across the heatmap, trend bars, and Hamilton share bar; any row accounting for more than half (`>50%`) of the total highlights its figure and share in red.
- **Classic multi-color theme:** press <kbd>t</kbd> inside the TUI to switch between `blood` and `classic` (distinct per-harness hues) — your choice is remembered in `~/.config/bleed/theme` (respects `XDG_CONFIG_HOME`) and can be overridden per run with `--theme <blood|classic>` or `BLEED_THEME`.
- **Responsive down to tiny panes:** full 7-row truecolor heatmap on wide terminals (`120×38`), 4-row half-block (`▀`/`▄`) grid on compact terminals (`80×24`), down to ultra-compact `40×14` / `20×8` / `10×5` viewports with zero widget overlap.

</details>

<p align="center">
  <br>
  <img alt="bleed" src="assets/icon.svg" width="32">
</p>
