#!/usr/bin/env bash
# Arch / Omarchy steps (sourced by setup.sh after setup/lib.sh).

# ── Omarchy 4 awareness ───────────────────────────────────────────────
# On Omarchy we drive installs through `omarchy pkg`, which missing-checks
# then wraps pacman (repos) / yay (AUR). On plain Arch we fall back directly.
if command -v omarchy >/dev/null 2>&1; then IS_OMARCHY=1; else IS_OMARCHY=0; fi

pkg_install() {   # official-repo packages
  if [ "$IS_OMARCHY" = 1 ]; then omarchy pkg add "$@"; else sudo pacman -S --needed --noconfirm "$@"; fi
}

aur_install() {   # AUR packages
  if [ "$IS_OMARCHY" = 1 ]; then omarchy pkg aur add "$@"
  elif command -v yay >/dev/null 2>&1; then yay -S --needed --noconfirm "$@"
  elif command -v paru >/dev/null 2>&1; then paru -S --needed --noconfirm "$@"
  else return 1; fi
}

platform_install() {
  if [ "$IS_OMARCHY" = 1 ]; then
    df_step "Omarchy detected ($(omarchy version 2>/dev/null | head -1)) — installs via 'omarchy pkg'"
  fi
  local pacman_pkgs=(
    stow zsh tmux git poppler ffmpeg zsh-syntax-highlighting zsh-autosuggestions eza bat fzf
    zoxide mise direnv ghostty kitty btop lazydocker keyd jq inotify-tools pipewire
    neovim ripgrep fd lazygit tea tree-sitter-cli atuin git-delta yazi tealdeer
  )
  local aur_pkgs=(
    insomnia-bin   # REST/GraphQL client (offline Scratch Pad, no account needed)
  )
  df_step "Installing packages..."
  pkg_install "${pacman_pkgs[@]}"
  aur_install "${aur_pkgs[@]}" || df_warn "AUR install failed for: ${aur_pkgs[*]}"
}

# Reload Hyprland so freshly-stowed Lua overrides apply immediately (Omarchy 4).
platform_post_stow() {
  if command -v hyprctl >/dev/null 2>&1 && hyprctl version >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
  fi
}

# seaf-cli lives in the AUR (package `seafile`, provides seaf-cli).
platform_seafcli_install() {
  aur_install seafile || { df_warn "seaf-cli missing and AUR install failed; install 'seafile' manually."; return 1; }
}

platform_seaf_start() {
  sudo -n systemctl enable --now "seaf-cli@$(id -un).service" 2>/dev/null || seaf-cli start >/dev/null 2>&1 || true
}

platform_finish() {
  _arch_default_terminal
  _arch_keyd
  _arch_omdrop
  _arch_tormarchy
  _arch_wallpaper_engine
}

# Ghostty as default terminal (SUPER+RETURN also opens it, see hypr/bindings.lua).
# Omarchy 4 exports TERMINAL=xdg-terminal-exec (see ~/.config/uwsm/default);
# xdg-terminal-exec launches the first entry in ~/.config/xdg-terminals.list.
_arch_default_terminal() {
  mkdir -p "$HOME/.config"
  if [ "$(grep -v '^#' "$HOME/.config/xdg-terminals.list" 2>/dev/null | head -1)" != com.mitchellh.ghostty.desktop ]; then
    df_step "Setting ghostty as default terminal..."
    echo "com.mitchellh.ghostty.desktop" > "$HOME/.config/xdg-terminals.list"
  fi
}

# Deploy keyd config (Alt+HJKL → arrows) and enable daemon (deployed, not stowed: lives in /etc).
_arch_keyd() {
  df_step "Deploying keyd config to /etc/keyd/default.conf..."
  sudo install -Dm644 "$DOTFILES_DIR/keyd/default.conf" /etc/keyd/default.conf
  sudo systemctl enable --now keyd
  sudo keyd reload 2>/dev/null || true
}

# ── Omdrop — AirDrop for Omarchy (PCs with non-Apple Wi-Fi) ───────────
# Needs a radio backend giving an `awdl0` interface. On a PC that is
# omdrop-owl (software AWDL via OWL); on an Apple Silicon Mac it is the
# brcmfmac driver, which the plugin installs itself — so we skip the OWL
# backend there. OWL only runs a validated profile for cards in its table;
# cards it hasn't tested (e.g. Realtek RTL8822CE / rtw88) need an explicit
# opt-in via /etc/omdrop/allow-untested, which we set when the detected
# driver has no packaged profile. Install OWL BEFORE the plugin.
_arch_omdrop() {
  local plugin_url="https://github.com/netmojo-systems/omdrop-plugin.git"
  # Drivers with a validated omdrop-owl profile (shared or exclusive mode works).
  local tested="iwlwifi mt7925e rtw88_8822be rtw89_8852ae rtw89_8852ce"
  local iface="" driver i
  for i in /sys/class/net/*; do
    if [ -d "$i/wireless" ]; then iface="$(basename "$i")"; break; fi
  done

  if grep -qi 'Apple' /proc/device-tree/model 2>/dev/null; then
    df_step "Omdrop: Apple Silicon Mac — the plugin installs its own brcmfmac backend on first use; skipping omdrop-owl."
    aur_install omdrop-plugin 2>/dev/null || omarchy plugin add "$plugin_url" 2>/dev/null || true
  elif [ -z "$iface" ]; then
    df_step "Omdrop: no Wi-Fi interface detected — skipping (needs AWDL-capable Wi-Fi)."
  elif [ "$IS_OMARCHY" != 1 ]; then
    df_step "Omdrop: Omarchy not detected — the bar plugin is Omarchy-only; skipping."
  else
    driver="$(basename "$(readlink -f "/sys/class/net/$iface/device/driver" 2>/dev/null)" 2>/dev/null)"
    df_step "Omdrop: Wi-Fi $iface driver '$driver' — installing omdrop-owl backend..."
    aur_install omdrop-owl || df_warn "Omdrop: omdrop-owl install failed — skipping plugin."
    if command -v omdrop-discoverable >/dev/null 2>&1 || pacman -Qq omdrop-owl >/dev/null 2>&1; then
      # Opt in to untested profile when this driver isn't in OWL's validated table.
      case " $tested " in
        *" $driver "*) : ;;  # validated — no opt-in needed
        *)
          df_step "Omdrop: driver '$driver' is untested by omdrop-owl — enabling /etc/omdrop/allow-untested (may fail to discover, or drop Wi-Fi while visible)."
          sudo mkdir -p /etc/omdrop
          echo 1 | sudo tee /etc/omdrop/allow-untested >/dev/null
          # The fallback "*" profile is shared mode, which needs the AP on
          # channel 6/44/149 and a connected Wi-Fi passing traffic — impossible
          # on managed networks (eduroam: channel 52). The RTL8822CE shares the
          # rtw88 driver and generation of the validated RTL8822BE, which works
          # in EXCLUSIVE mode, so pin that here (Wi-Fi drops during the window).
          if [ "$driver" = "rtw88_8822ce" ] && [ ! -f /etc/omdrop/owl-profiles ]; then
            df_step "Omdrop: pinning RTL8822CE to exclusive mode (/etc/omdrop/owl-profiles)."
            sudo tee /etc/omdrop/owl-profiles >/dev/null <<'OWLPROF'
# driver      status    mode       mon_mac  reconnect  mt76_pm  notes
rtw88_8822ce  untested  exclusive  station  no         no       RTL8822CE (rtw88), exclusive like its 8822BE cousin. Wi-Fi off during the window.
OWLPROF
          fi
          ;;
      esac
      df_step "Omdrop: adding the Omarchy plugin..."
      omarchy plugin add "$plugin_url" 2>/dev/null || true
    fi
  fi
}

# ── Tormarchy — Tor toggle in the Omarchy bar (tripleu.tor) ───────────
# `--enable` places the widget in the bar (right section). `setup` is the
# root side (tor, nftables helper in /usr/local/bin, polkit rule, tor group);
# it is idempotent and must be re-run after `omarchy plugin update`.
_arch_tormarchy() {
  local url="https://github.com/TripleU613/tormarchy.git"
  local dir="$HOME/.config/omarchy/plugins/tripleu.tor"
  if [ "$IS_OMARCHY" != 1 ]; then
    df_step "Tormarchy: Omarchy not detected — the bar plugin is Omarchy-only; skipping."
    return 0
  fi
  if [ ! -d "$dir" ]; then
    df_step "Tormarchy: adding the Omarchy plugin..."
    omarchy plugin add "$url" --enable --yes || true
  fi
  if [ -x "$dir/tormarchy" ]; then
    df_step "Tormarchy: installing the system side (sudo)..."
    sudo "$dir/tormarchy" setup || df_warn "Tormarchy: setup failed — re-run: sudo $dir/tormarchy setup"
  fi
}

# ── Wallpaper Engine — live wallpapers on Omarchy (io.github.dkgamer02ai.wallpaper-engine)
# Renders Steam Wallpaper Engine scene/video wallpapers on the Hyprland
# background layer. `linux-wallpaperengine-git` (AUR) is the renderer; the
# plugin ships the omarchy-we CLI, the Omatrix dial, a theme-set hook and the
# menu > Style entry (its install.sh wires all that up, incl. the autostart
# `omarchy-we launch` line). Steam + subscribed wallpapers stay manual.
# Rebind SUPER+CTRL+SPACE -> Omatrix lives in hypr/bindings.lua (stowed).
# The power-profile FPS watcher (omarchy-we-fps-watch) is stowed in bin/.
_arch_wallpaper_engine() {
  local url="https://github.com/dkgamer02ai/omarchy-wallpaper-engine.git"
  local dir="$HOME/.config/omarchy/plugins/io.github.dkgamer02ai.wallpaper-engine"
  local autostart="$HOME/.config/hypr/autostart.lua"
  local fps_line='o.launch_on_start("omarchy-we-fps-watch")'
  if [ "$IS_OMARCHY" != 1 ]; then
    df_step "Wallpaper Engine: Omarchy not detected — the live-wallpaper plugin is Omarchy-only; skipping."
    return 0
  fi
  aur_install linux-wallpaperengine-git || df_warn "Wallpaper Engine: renderer install failed — live wallpapers will not render until: yay -S linux-wallpaperengine-git"
  if [ ! -d "$dir" ]; then
    df_step "Wallpaper Engine: adding the Omarchy plugin..."
    omarchy plugin add "$url" --enable --yes || true
  fi
  # install.sh links the CLI, drops the transparent bg, installs the theme-set
  # hook, the menu row and the `omarchy-we launch` autostart line. --no-deps
  # because the AUR renderer is handled above. Idempotent; safe to re-run.
  if [ -x "$dir/install.sh" ]; then
    "$dir/install.sh" --no-deps || df_warn "Wallpaper Engine: install.sh failed — re-run: $dir/install.sh --no-deps"
  fi
  omarchy plugin enable io.github.dkgamer02ai.wallpaper-engine >/dev/null 2>&1 || true
  # Add the power-profile FPS watcher to autostart (install.sh only adds the
  # `omarchy-we launch` line). autostart.lua is omarchy-managed, so append in
  # place rather than stow; guard against duplicates.
  if [ -f "$autostart" ] && ! grep -qF 'omarchy-we-fps-watch' "$autostart"; then
    printf '\n-- Switch Wallpaper Engine FPS cap with the power profile (power-saver -> 30 fps).\n%s\n' "$fps_line" >> "$autostart"
  fi
}
