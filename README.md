# Dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Packages

| Package | Description | Platforms |
|---------|-------------|-----------|
| `zsh` | Shell: oh-my-zsh, prompt with async git branch (`.zshtheme`), aliases, tools (mise, zoxide, fzf, direnv) | all |
| `tmux` | Tmux config + git status script (servers; herdr is the daily multiplexer) | all |
| `ghostty` | Ghostty terminal (Tokyo Night theme), default terminal | macOS, Arch |
| `kitty` | Kitty terminal (Omarchy theme include) | Arch |
| `zed` | Zed editor settings, keymaps, tasks | macOS, Arch |
| `git` | Git config + global ignore | all |
| `herdr` | herdr (TUI) config + herdr-app keys & settings. Les mods herdr-app d'Eduvia (`eduvia-servers`, …) vivent dans le repo eduvia : `tools/herdr/install.sh`. | all |
| `claude` | Global `CLAUDE.md` + Codex/OMP/Antigravity `AGENTS.md` + skills (`seafile`, `dolibarr`, …) + local MCP servers | all |
| `2stack` | How I work with agents, on every project: skills `brief` (restate and frame a task before starting), `prove` (use the change for real before calling it done), `doc` (Markdown to a clean PDF or slide deck, one theme per brand; slides follow the fixed-stage idea of [frontend-slides](https://github.com/zarazhangrui/frontend-slides)), `video` (short branded teasers with [HyperFrames](https://github.com/heygen-com/hyperframes), same themes) and `bro` (say it again simply, after [pstack](https://github.com/cursor/plugins/tree/main/pstack), MIT) | all |
| `omp` | OMP settings: `~/.omp/agent/config.yml` (+ `AGENTS.md` link); a profile's settings go in `omp/.omp/profiles/<name>/agent/`. **Never `models.yml`** (ignored by git and stow) | all |
| `antigravity` | `~/.gemini/config` links to the shared `AGENTS.md` and skills | all |
| `nvim` | LazyVim tuned for Eduvia (see `nvim/README.md`) | all |
| `bin` | Personal scripts in `~/.local/bin`, incl. the `dotfiles` CLI | all |
| `ssh` | `~/.ssh/config` (servers, GitHub over 443, remote-eduvia include) | all |
| `karabiner` | Karabiner-Elements key remappings | macOS |
| `hypr` | Hyprland personal configs — Lua overrides (bindings, input, look'n'feel, monitors, workspaces shared by all monitors) + `hyprsunset.conf`. Keybinding usage is counted locally: `hypr-keys`, `hypr-keys --unused` | Arch (Omarchy) |
| `omarchy` | Omarchy branding (screensaver) | Arch (Omarchy) |
| `keyd` | System-wide key remapping (Alt+HJKL → arrows). Not stowed — `setup/arch.sh` deploys `keyd/default.conf` to `/etc/keyd/` and enables the daemon. | Arch |

The per-platform list lives in `df_packages` (`setup/lib.sh`).

**Not in this repo, on purpose:** OMP's `models.yml`, in the default agent dir and in
every profile: `eduvia-ai` (and remote-eduvia) write API keys into it. `mcp.json` too
(`mcp-agents` regenerates it with headers resolved from `~/.secrets`). Codex keeps its
state in a real `~/.codex`; only `AGENTS.md` is linked there.

## New machine setup

```bash
git clone <repo-url> ~/.dotfiles
cd ~/.dotfiles
./setup.sh      # macOS, Arch/Omarchy or Debian: detected automatically
```

`setup.sh` sources `setup/lib.sh` (shared steps) and `setup/<platform>.sh` (packages and
platform-only steps), then ends with `dotfiles doctor`. Idempotent: safe to re-run.

On a **remote-eduvia container** (Eduvia dev box, detected via `/etc/remote-eduvia`),
`setup/debian.sh` leaves the platform-owned pieces alone, and `~/.zshrc.local`
sources `/etc/profile.d/remote-eduvia.sh` (PATH, `BROWSER=open`, `NODE_OPTIONS`…).
Agent SSH access from Arthur's machines: `ssh remote-arthur` (key in the container's
`authorized_keys`, jump via `secondary`).

## Skills (OMP) & Seafile drive

Custom OMP/Claude skills (`seafile`, `dolibarr`, …) live in the `claude` package at
`claude/.claude/skills/<name>/SKILL.md` and travel through git + stow. `setup.sh` links
them into OMP's native skill root:

- `stow claude` → `~/.claude/skills/<name>`
- `~/.omp/agent/skills` → `~/.claude/skills` (OMP native provider; no toggle needed)

OMP discovers skills **at startup** — restart OMP (or open a new session) after setup for
newly added skills to appear.

### Drive (Seafile)

Two access modes (see the `seafile` skill + `claude/.claude/skills/seafile/libraries.md`):

- **`secrets` library** — a small dedicated library holding every token/`.env` at its root.
  Auto-synced on **every** machine and exposed at `~/.secrets` (symlink → its checkout). This
  is where `~/.secrets/seafile.env` comes from.
- **Content libraries** (`Ma bibliothèque`, `Pro`, `Arthur`, …) — synced **on demand** into
  `~/Documents/<lib>`, only where you want them. When a lib isn't synced, the agent reads it
  via the Seahub API (no full sync needed).

**Fresh-machine bootstrap** (the one manual step — chicken-and-egg: the token lives *inside*
the `secrets` lib, so it can't be fetched from the drive before the drive is reachable).
Provide the token once via the environment, then re-run setup:

```bash
SEAFILE_URL=https://drive.nobrega.fr SEAFILE_TOKEN=<token> ./setup.sh
# get <token> from another machine (~/.secrets/seafile.env), a password manager, or:
#   curl -d 'username=<you>&password=<pw>' https://drive.nobrega.fr/api2/auth-token/
```

`setup.sh` then installs `seaf-cli` (AUR package `seafile` on Arch; manual on macOS),
initializes the client, syncs **only** the `secrets` lib, and points `~/.secrets` at it
(defensively — never clobbering a real `~/.secrets`, never a dangling link). Content
libraries are never auto-synced; sync one with `seaf-cli download … -d ~/Documents` (see
`libraries.md`).

## 2brain — persistent multi-agent memory

A cloud-synced memory shared across machines **and** agents (Claude Code, Codex, OMP; later
online agents via MCP). Any agent reads it at session start and feeds it as it works, so it
always knows Arthur's context (identity, projects, decisions, preferences) and has a place to
drop reports/temp files instead of polluting code repos.

- **Storage** : a dedicated Seafile library `2brain`, auto-synced on **every** machine like `secrets` and exposed at **`~/2brain`**. Writes propagate in seconds. History lives in a git repo kept outside the library (`~/.local/share/2brain.git`, auto-commits from one machine). Throwaway work goes to `~/2brain-scratch/` (local, never synced).
- **Canonical contract** : `~/2brain/START.md`. Per-agent files are thin pointers: the `2brain` block in `CLAUDE.md`, and the same in Codex/OMP `AGENTS.md`.
- **Structure (v2, 2026-11-28)** : notes are filed by *nature*, never by subject. Subjects are connected with `[[links]]`, and it opens as an Obsidian vault.
  - Core: `profile/` (always loaded), `index.md` (generated map).
  - Hubs: `projects/<slug>.md`, with deliverables in `projects/<slug>/reports/`.
  - Knowledge: `entities/` (one card per person, service, machine…), `notes/`, `sources/`, `decisions/`. Read or extend a card with `_meta/scripts/brain.py`.
  - Raw material: `raw/sessions/` (immutable episodes), `inbox/` (loose captures), `journal/` (written by the nightly dream).
  - Typed YAML frontmatter everywhere, templates in `_meta/templates/`.
- **Bootstrap** : `setup.sh` syncs the `2brain` lib (the token is already in `secrets`), lays down `~/2brain` + `~/2brain-scratch`, runs `qmd-setup` (local hybrid RAG index over `2brain` + Seafile Drive excluding `secrets/`), and runs `mcp-agents` (wires `qmd` MCP into Antigravity and every OMP profile under `~/.omp/agent/` and `~/.omp/profiles/*/`).
- **Design** : `~/2brain/projects/2brain/reports/2026-11-28-architecture-cible-v2.md` (v2). The v1 spec is `~/2brain/projects/2brain/reports/2026-08-14-architecture-v1.md`.

## Wallpaper Engine (live wallpapers, Omarchy)

`setup/arch.sh` installs the [`omarchy-wallpaper-engine`](https://github.com/dkgamer02ai/omarchy-wallpaper-engine)
plugin + the `linux-wallpaperengine-git` AUR renderer, enables the plugin and
adds the FPS watcher to Hyprland autostart. The plugin wires up the `omarchy-we`
CLI, the **menu → Style → Wallpaper Engine** row (the Omatrix dial) and a
theme-set hook. Two pieces live in this repo and travel via stow:

- `hypr/bindings.lua` — **SUPER+CTRL+SPACE** opens the Omatrix dial (overrides
  Omarchy's default *Background switcher* on that key).
- `bin/.local/bin/omarchy-we-fps-watch` — caps the live wallpaper at **30 fps**
  under the `power-saver` power profile, **60 fps** otherwise (relaunches the
  renderer on profile change, only while a wallpaper is running).

**Manual, per-machine** (not scriptable): install **Wallpaper Engine** on Steam
(app 431960) and subscribe to some *scene*/*video* wallpapers — they land in
`~/.local/share/Steam/steamapps/workshop/content/431960/`. Then
`omarchy-we list` / the dial will show them. `web` wallpapers render poorly on
Linux. Usage: `omarchy-we set <n|id|title>`, `next`/`prev`/`random`, `stop`.


## Day to day: `dotfiles`

```bash
dotfiles sync      # commit local edits, pull --rebase, push, restow, relink agents
dotfiles autosync  # status; `on [MIN]` / `off`: run `sync --auto` every MIN min (default 15)
dotfiles doctor    # stow links overwritten by apps, dangling links, agent links,
                   # secrets in tracked files, missing tools, zsh startup time
dotfiles status    # local changes, incoming and unpushed commits
dotfiles edit zsh  # open the repo, a package or a file in $EDITOR
dotfiles scan --all  # secret scan of every tracked file
```

**Autosync** (enabled by `setup.sh`): a systemd user timer on Linux, launchd on macOS,
crontab elsewhere, runs `dotfiles sync --auto` every 15 min and 2 min after boot. It
commits edits to *tracked* files (`sync(<host>): <files>`) once they have been left alone
for 2 minutes, so a file being edited is never caught halfway; new files still need a
`git add`. Then `pull --rebase`, push, restow. A conflict, a refused commit (secret scan)
or a network error aborts cleanly and sends a desktop notification. Log:
`~/.local/state/dotfiles/sync.log`.

A pre-commit hook (`.githooks/pre-commit`, enabled by `setup.sh` through
`core.hooksPath`) runs `dotfiles scan --staged` and blocks a commit whose added lines
look like a key or token. False positive: `git commit --no-verify`.

## Stow a single package

```bash
cd ~/.dotfiles
stow -v --target="$HOME" <package>
```

## Unstow (remove symlinks)

```bash
cd ~/.dotfiles
stow -v --target="$HOME" -D <package>
```
