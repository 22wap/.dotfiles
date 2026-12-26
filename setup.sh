#!/usr/bin/env bash
# Single dotfiles setup entry point (macOS, Arch/Omarchy, Debian).
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: ./setup.sh [--help]

Installs packages, stows the dotfiles for this platform (macOS, Arch/Omarchy
or Debian), links agent config, bootstraps Seafile secrets + 2brain and runs
the platform-specific steps. Idempotent: safe to re-run.

Fresh machine (Seafile token not synced yet), bootstrap once:
  SEAFILE_URL=https://drive.nobrega.fr SEAFILE_TOKEN=<token> ./setup.sh

Run as your normal user; sudo is invoked only where needed.
USAGE
}

case "${1:-}" in
  -h|--help) usage; exit 0 ;;
  "") ;;
  *) usage >&2; exit 2 ;;
esac

if [ "$EUID" -eq 0 ]; then
  echo "ERROR: do not run this script as root. Run it as your normal user; sudo will be invoked only where needed." >&2
  exit 1
fi

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
export DOTFILES_DIR
# shellcheck source=setup/lib.sh
. "$DOTFILES_DIR/setup/lib.sh"
PLATFORM="$(df_platform)"
# shellcheck source=/dev/null
. "$DOTFILES_DIR/setup/$PLATFORM.sh"

_hook() { if declare -F "$1" >/dev/null; then "$1"; fi; }

df_step "Dotfiles setup ($PLATFORM) from $DOTFILES_DIR"

platform_install
df_install_ohmyzsh
df_install_bun
df_install_tpm

_hook platform_pre_stow
df_step "Stowing dotfiles..."
df_stow -v
_hook platform_post_stow

df_step "Linking agent config (OMP skills, AGENTS.md)..."
df_2stack
df_link_agents

df_seafile
_hook platform_post_seafile
df_qmd_setup
df_mcp_agents
df_gitea_login

_hook platform_finish
df_chsh
df_hooks
df_autosync

echo ""
df_step "Done! Restart your shell or run: exec zsh"
if df_tmux_uses_tpm; then df_step "For tmux plugins, open tmux and press: prefix + I"; fi
df_doctor
