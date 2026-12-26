#!/usr/bin/env bash
# Shared setup library. Sourcing this file only defines functions: no side effects.
# Used by ./setup.sh and by the `dotfiles` CLI (bin/.local/bin/dotfiles).

# ── Paths / platform ───────────────────────────────────────────────────
df_root() {   # repo root, computed from this file's location
  (cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
}

df_platform() {
  if [ "$(uname -s)" = Darwin ]; then echo macos
  elif [ -f /etc/arch-release ] || command -v pacman >/dev/null 2>&1; then echo arch
  elif [ -f /etc/debian_version ]; then echo debian
  else echo "df_platform: unsupported platform" >&2; return 1
  fi
}

df_packages() {   # stow packages for the current platform, in stow order
  case "$(df_platform)" in
    macos)  echo "zsh tmux ghostty zed git karabiner claude omp antigravity nvim bin cli herdr ssh" ;;
    arch)   echo "zsh tmux ghostty kitty zed git claude omp antigravity hypr nvim bin cli herdr ssh omarchy" ;;
    # Headless server subset — GUI packages (ghostty, kitty, zed, hypr, keyd, karabiner) are intentionally excluded.
    debian) echo "zsh tmux git claude omp antigravity nvim bin cli herdr ssh" ;;
    *) return 1 ;;
  esac
}

# ── Logging (colors only on a TTY) ─────────────────────────────────────
_df_c() { if [ -t 1 ]; then printf '\033[%sm' "$1"; fi; }
_df_ce() { if [ -t 2 ]; then printf '\033[%sm' "$1"; fi; }
df_step() { printf '%s==>%s %s\n' "$(_df_c '1;34')" "$(_df_c 0)" "$*"; }
df_info() { printf '  - %s\n' "$*"; }
df_warn() { printf '%s  ! %s%s\n' "$(_df_ce 33)" "$*" "$(_df_ce 0)" >&2; }

_df_dir() { DOTFILES_DIR="${DOTFILES_DIR:-$(df_root)}"; }

# ── Shared installers ──────────────────────────────────────────────────
df_install_ohmyzsh() {   # KEEP_ZSHRC so it never clobbers the stowed ~/.zshrc
  [ -d "$HOME/.oh-my-zsh" ] && return 0
  df_step "Installing Oh My Zsh..."
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
}

df_install_bun() {
  [ -d "$HOME/.bun" ] && return 0
  df_step "Installing bun..."
  curl -fsSL https://bun.sh/install | bash || df_warn "bun install skipped"
}

df_tmux_uses_tpm() { _df_dir; grep -qE '^[[:space:]]*set(-option)?[[:space:]]+-g[[:space:]]+@plugin' "$DOTFILES_DIR/tmux/.tmux.conf" 2>/dev/null; }

df_install_tpm() {   # only when tmux.conf declares @plugin lines
  df_tmux_uses_tpm || return 0
  [ -d "$HOME/.tmux/plugins/tpm" ] && return 0
  df_step "Installing TPM..."
  git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
}

# ── Stow ───────────────────────────────────────────────────────────────
df_stow() {   # idempotent restow of every package; pass -v for verbose stow
  _df_dir
  local verbose=() pkg
  [ "${1:-}" = -v ] && verbose=(-v)
  # Real folders so stow links only individual files, keeping machine-local
  # state out of the repo: Codex runtime state (only AGENTS.md is linked),
  # herdr-app mods/layouts, .gemini/config, OMP's agent dirs (sessions, dbs, models.yml).
  mkdir -p "$HOME/.codex" "$HOME/.config/herdr-app/mods" "$HOME/.config/herdr-app/layouts" "$HOME/.gemini/config"
  mkdir -p "$HOME/.omp/agent" "$HOME/.local/bin" "$HOME/.claude/skills" "$HOME/.config/herdr"
  local d
  for d in "$DOTFILES_DIR"/omp/.omp/profiles/*/agent; do
    [ -d "$d" ] && mkdir -p "$HOME/.omp/profiles/$(basename "$(dirname "$d")")/agent"
  done
  mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
  for pkg in $(df_packages); do
    df_info "$pkg"
    stow ${verbose[@]+"${verbose[@]}"} --dir="$DOTFILES_DIR" --target="$HOME" --restow "$pkg"
  done
}

# ── 2stack (skills shared across projects, its own public repo) ─────────
# Clone in ~/.2stack, fast-forwarded by `dotfiles sync`. Never auto-committed: work there is
# committed on purpose. Links go to ~/.claude/skills, next to the stowed ones.
STACK_DIR="$HOME/.2stack"
df_2stack() {
  if [ ! -d "$STACK_DIR/.git" ]; then
    df_step "Installing 2stack..."
    git clone --quiet https://github.com/22wap/2stack "$STACK_DIR" || { df_warn "2stack clone skipped (network?)"; return 0; }
    # Read over https everywhere; push over ssh from the machines that can.
    git -C "$STACK_DIR" remote set-url --push origin git@github.com:22wap/2stack.git
  elif ! git -C "$STACK_DIR" pull --ff-only --quiet 2>/dev/null; then
    df_warn "2stack not updated: network, or local work to push in ~/.2stack"
  fi
  "$STACK_DIR/install.sh" "$HOME/.claude/skills"
}

# ── Agent links (non-stow) ─────────────────────────────────────────────
# Skills travel via git (stow → ~/.claude/skills), exposed to OMP's native
# provider through ~/.omp/agent/skills. AGENTS.md and config.yml come from the
# `omp` package; models.yml (default agent dir and every profile) is machine-local.
df_link_agents() {
  local s="$HOME/.omp/agent/skills"
  mkdir -p "$HOME/.omp/agent" "$HOME/.claude/skills"
  # Older setups left a real dir here (e.g. only the gdp link): merge it into ~/.claude/skills.
  if [ -d "$s" ] && [ ! -L "$s" ]; then
    find "$s" -mindepth 1 -maxdepth 1 -exec mv -n {} "$HOME/.claude/skills/" \;
    rmdir "$s" 2>/dev/null || { df_warn "~/.omp/agent/skills still holds files that clash with ~/.claude/skills"; return 0; }
  fi
  ln -sfn "$HOME/.claude/skills" "$s"
}

# ── Seafile drive (secrets lib only; content on demand) ────────────────
# A dedicated small `secrets` library holds every token/.env at its root. It is
# the ONLY library auto-synced (everywhere, with 2brain) and is exposed at
# ~/.secrets (symlink to its checkout). Content libraries (Ma bibliothèque,
# Pro, …) are synced on demand into ~/Documents/<lib> — see the seafile skill
# and claude/.claude/skills/seafile/libraries.md.
# Fresh-machine bootstrap (the token lives inside the secrets lib, so provide
# it once via the environment), then re-run — afterwards ~/.secrets resolves:
#   SEAFILE_URL=https://drive.nobrega.fr SEAFILE_TOKEN=<token> ./setup.sh
# Platform hooks (defined by setup/<platform>.sh, optional):
#   platform_seafcli_install  — try to install seaf-cli when missing
#   platform_seaf_start       — start the daemon (default: seaf-cli start)
SEAFILE_CLIENT_DIR="$HOME/seafile-client"
SEAFILE_CHECKOUT_DIR="$SEAFILE_CLIENT_DIR/seafile"

_df_seaf_start() {
  if declare -F platform_seaf_start >/dev/null; then platform_seaf_start
  else seaf-cli start >/dev/null 2>&1 || true; fi
}

_df_seaf_download() {   # $1 = library name; syncs it into $SEAFILE_CHECKOUT_DIR/<name>
  local lib="$1" hdr user id
  hdr="Authorization: Token $SEAFILE_TOKEN"
  user="$(curl -fsS --max-time 20 -H "$hdr" "$SEAFILE_URL/api2/account/info/" 2>/dev/null | jq -r '.email // empty' 2>/dev/null || true)"
  id="$(curl -fsS --max-time 20 -H "$hdr" "$SEAFILE_URL/api2/repos/" 2>/dev/null | jq -r --arg n "$lib" '[.[]|select(.name==$n)][0].id // empty' 2>/dev/null || true)"
  if [ -n "$user" ] && [ -n "$id" ]; then
    df_info "syncing $lib library"
    seaf-cli download -l "$id" -s "$SEAFILE_URL" -d "$SEAFILE_CHECKOUT_DIR" -u "$user" -T "$SEAFILE_TOKEN" >/dev/null 2>&1 || true
    for _ in $(seq 1 15); do [ -d "$SEAFILE_CHECKOUT_DIR/$lib" ] && break; sleep 1; done
  else
    df_warn "Could not resolve the $lib lib via Seahub; check token/URL."
  fi
}

_df_link_checkout() {   # $1 = checkout dir, $2 = link; never clobber a real dir, never dangle
  [ -d "$1" ] || return 0
  if [ ! -e "$2" ] || [ -L "$2" ]; then
    ln -sfn "$1" "$2"
  else
    df_warn "$2 is a real dir; move its files into the '$(basename "$1")' lib, then:"
    df_warn "    rm -rf '$2' && ln -sfn '$1' '$2'"
  fi
}

df_seafile() {
  df_step "Seafile secrets bootstrap..."
  local secrets_dir="$SEAFILE_CHECKOUT_DIR/secrets" brain_dir="$SEAFILE_CHECKOUT_DIR/2brain"
  # Token from the environment (bootstrap) or the already-synced secrets file.
  if [ -z "${SEAFILE_TOKEN:-}" ] && [ -r "$HOME/.secrets/seafile.env" ]; then
    # shellcheck disable=SC1091
    set -a; . "$HOME/.secrets/seafile.env"; set +a
  fi

  if [ -n "${SEAFILE_TOKEN:-}" ] && [ -n "${SEAFILE_URL:-}" ]; then
    if ! command -v seaf-cli >/dev/null 2>&1 && declare -F platform_seafcli_install >/dev/null; then
      platform_seafcli_install || true
    fi
    if command -v seaf-cli >/dev/null 2>&1; then
      if [ ! -d "$secrets_dir" ]; then
        mkdir -p "$SEAFILE_CHECKOUT_DIR"
        [ -d "$HOME/.ccnet" ] || seaf-cli init -d "$SEAFILE_CLIENT_DIR" >/dev/null 2>&1 || true
        _df_seaf_start
        sleep 2
        _df_seaf_download secrets
      fi
      # 2brain: mémoire persistante multi-agents (synchronisée partout, comme secrets)
      if [ ! -d "$brain_dir" ]; then
        df_step "Syncing 2brain memory library..."
        _df_seaf_start
        _df_seaf_download 2brain
      fi
    fi
  else
    df_info "No Seafile token — drive & token-based skills inactive."
    df_info "Bootstrap once (out-of-band), then re-run:"
    echo "      SEAFILE_URL=https://drive.nobrega.fr SEAFILE_TOKEN=<token> ./setup.sh"
    echo "      # <token>: curl -d 'username=<you>&password=<pw>' https://drive.nobrega.fr/api2/auth-token/"
  fi

  # ~/.secrets and ~/2brain → the synced checkouts (single source, propagated via drive).
  _df_link_checkout "$secrets_dir" "$HOME/.secrets"
  _df_link_checkout "$brain_dir" "$HOME/2brain"
  mkdir -p "$HOME/2brain-scratch"   # local, jamais synchronisé (travail jetable des agents)
}

# ── Repo helper scripts ────────────────────────────────────────────────
_df_run_bin() {   # $1 = script in bin/.local/bin, $2 = step label
  _df_dir
  local f="$DOTFILES_DIR/bin/.local/bin/$1"
  [ -x "$f" ] || return 0
  df_step "$2"
  "$f" || true
}

# qmd (RAG hybride local pour 2brain + Drive Seafile hors secrets) avant mcp-agents.
df_qmd_setup()   { _df_run_bin qmd-setup "Setting up qmd (local RAG index)..."; }
# MCP servers for OMP and Antigravity (reads ~/.secrets for HTTP headers).
df_mcp_agents()  { _df_run_bin mcp-agents "Registering MCP servers (OMP & Antigravity)..."; }
# Wire `tea` to git.eduvia.dev from ~/.secrets/gitea.env (no-op until synced).
df_gitea_login() { _df_run_bin gitea-login "Configuring Gitea (tea) login..."; }

# ── Misc ───────────────────────────────────────────────────────────────
df_chsh() {   # set zsh as login shell; headless Debian has no password prompt → sudo
  local zsh; zsh="$(command -v zsh)" || return 0
  [ "${SHELL:-}" = "$zsh" ] && return 0
  df_step "Setting zsh as default shell..."
  if [ "$(df_platform)" = debian ]; then sudo chsh -s "$zsh" "$USER"; else chsh -s "$zsh"; fi
}

df_hooks() { _df_dir; git -C "$DOTFILES_DIR" config core.hooksPath .githooks; }

# Two-way sync every 15 min (systemd user timer / launchd / crontab): `dotfiles autosync`.
df_autosync() {
  _df_dir
  local f="$DOTFILES_DIR/bin/.local/bin/dotfiles"
  [ -x "$f" ] || return 0
  df_step "Enabling dotfiles autosync..."
  "$f" autosync on || df_warn "autosync not enabled: run dotfiles autosync on"
}

df_doctor() {
  _df_dir
  local f="$DOTFILES_DIR/bin/.local/bin/dotfiles"
  [ -x "$f" ] || return 0
  df_step "Running dotfiles doctor..."
  "$f" doctor || true
}
