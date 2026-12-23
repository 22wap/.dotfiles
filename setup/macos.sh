#!/usr/bin/env bash
# macOS steps (sourced by setup.sh after setup/lib.sh).

platform_install() {
  if ! command -v brew &>/dev/null; then
    df_step "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  # Put brew on PATH for the rest of this script — macOS (/opt/homebrew or /usr/local)
  # and Linux (/home/linuxbrew/.linuxbrew). The stowed zsh config (.zprofile/.zshrc)
  # does the same for every future shell, so there is nothing to append to ~/.zshrc.
  if ! command -v brew &>/dev/null; then
    local b
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
      [ -x "$b" ] && { eval "$("$b" shellenv)"; break; }
    done
  fi

  df_step "Installing packages..."
  brew install stow eza bat fzf zoxide mise direnv zsh-syntax-highlighting zsh-autosuggestions neovim ripgrep fd lazygit tree-sitter jq tea atuin git-delta yazi tealdeer
}

platform_seafcli_install() {   # no unattended install: point to the manual one
  df_warn "seaf-cli not found — for local sync install it manually:"
  df_warn "  brew install --cask seafile-client   # or the Seafile-cli AppImage"
  df_warn "  (drive API access via the token works without it.)"
  return 1
}
