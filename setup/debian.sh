#!/usr/bin/env bash
# Debian (headless, incl. remote-eduvia containers) steps (sourced by setup.sh after setup/lib.sh).

# remote-eduvia container (Eduvia dev box): the platform owns the shell env
# (/etc/profile.d/remote-eduvia.sh) and the per-dev AI key in ~/.omp/agent/models.yml
# (machine-local, never touched by setup).
REMOTE_EDUVIA=false
[ -d /etc/remote-eduvia ] && REMOTE_EDUVIA=true

platform_install() {
  # CORE must succeed; EXTRAS are best-effort (name/availability varies by release).
  local core=(stow zsh tmux git curl ca-certificates unzip jq neovim poppler-utils ffmpeg)
  local extras=(zsh-syntax-highlighting zsh-autosuggestions eza bat fzf zoxide ripgrep fd-find btop inotify-tools direnv git-delta tealdeer seafile-cli)
  local p

  df_step "Installing apt packages (core)..."
  sudo apt-get update -qq
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${core[@]}"

  df_step "Installing apt packages (extras, best-effort)..."
  for p in "${extras[@]}"; do
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$p" \
      || df_info "skip: $p not available"
  done

  # Debian ships bat as `batcat` and fd as `fdfind` — expose the canonical names on PATH.
  mkdir -p "$HOME/.local/bin"
  if command -v batcat >/dev/null 2>&1 && [ ! -e "$HOME/.local/bin/bat" ]; then ln -s "$(command -v batcat)" "$HOME/.local/bin/bat"; fi
  if command -v fdfind >/dev/null 2>&1 && [ ! -e "$HOME/.local/bin/fd" ]; then ln -s "$(command -v fdfind)" "$HOME/.local/bin/fd"; fi

  _debian_install_tea
  _debian_install_mise
}

# mise (node/ruby/java runtimes; ~/.zshapps activates it) — official installer to ~/.local/bin.
_debian_install_mise() {
  command -v mise >/dev/null 2>&1 || [ -x "$HOME/.local/bin/mise" ] && return 0
  df_step "Installing mise..."
  curl -fsSL https://mise.run | sh || df_warn "mise install failed"
}

# tea (Gitea CLI) — no apt package; install the official static binary to ~/.local/bin.
_debian_install_tea() {
  command -v tea >/dev/null 2>&1 && return 0
  df_step "Installing tea (Gitea CLI)..."
  local arch ver
  arch="$(dpkg --print-architecture 2>/dev/null || uname -m)"
  case "$arch" in
    amd64|x86_64)  arch=amd64 ;;
    arm64|aarch64) arch=arm64 ;;
    *)             arch=amd64 ;;
  esac
  ver="$(curl -fsS -m 20 'https://gitea.com/api/v1/repos/gitea/tea/releases?limit=1' | jq -r '.[0].tag_name' 2>/dev/null | sed 's/^v//')"
  if [ -n "${ver:-}" ] && [ "$ver" != "null" ] && \
     curl -fsSL -m 60 "https://dl.gitea.com/tea/${ver}/tea-${ver}-linux-${arch}" -o "$HOME/.local/bin/tea"; then
    chmod +x "$HOME/.local/bin/tea"
  else
    df_warn "tea install failed — grab a binary from https://dl.gitea.com/tea/ manually."
    rm -f "$HOME/.local/bin/tea"
  fi
}

# Free the ~/.zshrc / ~/.gitconfig slots if non-symlink templates snuck in.
platform_pre_stow() {
  local f
  for f in .zshrc .gitconfig; do
    if [ -f "$HOME/$f" ] && [ ! -L "$HOME/$f" ]; then
      mv "$HOME/$f" "$HOME/$f.pre-stow.bak"
    fi
  done
}

platform_post_stow() {
  if $REMOTE_EDUVIA; then
    df_step "remote-eduvia container: platform env + Eduvia git identity..."
    cat >"$HOME/.zshrc.local" <<'ZSHRC'
# remote-eduvia: env owned by the platform (PATH, BROWSER=open, EDITOR, NODE_OPTIONS, restore.env)
[ -r /etc/profile.d/remote-eduvia.sh ] && . /etc/profile.d/remote-eduvia.sh
ZSHRC
    if [ -d "$HOME/eduvia/.git" ]; then git -C "$HOME/eduvia" config user.email arthur@eduvia.app; fi
    # Eduvia identity for every repo here, outside the shared ~/.gitconfig (included from it).
    git config --file "$HOME/.gitconfig.local" user.name "Arthur Nobrega"
    git config --file "$HOME/.gitconfig.local" user.email arthur@eduvia.app
    # No GitHub push credentials in the container: autosync only pulls.
    git -C "$DOTFILES_DIR" config dotfiles.sync pull-only
  fi
  # gdp skill (GDP Eduvia): in the eduvia repo (.claude/skills/gdp), or in older checkouts
  # eduplanner/docs/agents/gdp; link it globally from whichever exists.
  local src
  for src in "$HOME/Documents/eduvia/.claude/skills/gdp" "$HOME/eduvia/.claude/skills/gdp" \
             "$HOME/Documents/eduvia/eduplanner/docs/agents/gdp" "$HOME/eduvia/eduplanner/docs/agents/gdp"; do
    if [ -d "$src" ]; then ln -sfn "$src" "$HOME/.claude/skills/gdp"; break; fi
  done
}

platform_seafcli_install() {
  df_warn "seaf-cli not found — for local sync: sudo apt-get install -y seafile-cli"
  df_warn "  (drive API access via the token works without it.)"
  return 1
}

# Keep the Seafile daemon running across reboots (user unit; needs lingering for headless boxes).
platform_post_seafile() {
  [ -d "$HOME/.ccnet" ] && command -v seaf-cli >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1 || return 0
  mkdir -p "$HOME/.config/systemd/user"
  cat >"$HOME/.config/systemd/user/seafile.service" <<'UNIT'
[Unit]
Description=Seafile sync daemon (secrets, 2brain)
After=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/bin/seaf-cli start
ExecStop=/usr/bin/seaf-cli stop

[Install]
WantedBy=default.target
UNIT
  systemctl --user daemon-reload
  systemctl --user enable seafile.service >/dev/null 2>&1 || true
  sudo loginctl enable-linger "$USER" >/dev/null 2>&1 || true
}
