# Order matters: PATH/env, then oh-my-zsh, prompt, aliases, tools, local overrides,
# and zsh-syntax-highlighting last (it must wrap every widget defined before it).

# Homebrew on PATH — covers non-login shells (Linux terminals) that skip .zprofile.
# Guarded so shells that already sourced .zprofile (macOS, SSH) don't re-eval it.
if ! (( $+commands[brew] )); then
  for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
    [[ -x $_brew ]] && { eval "$("$_brew" shellenv zsh)"; break; }
  done
  unset _brew
fi

# postgresql (macOS Homebrew)
[[ -d /opt/homebrew/opt/postgresql@18/bin ]] && path=(/opt/homebrew/opt/postgresql@18/bin $path)
# npm global prefix (~/.npmrc prefix), opencode
[[ -d $HOME/.npm-global/bin ]] && path=($HOME/.npm-global/bin $path)
[[ -d $HOME/.opencode/bin ]] && path=($HOME/.opencode/bin $path)
path=($HOME/.local/bin $path)
# Debian: /sbin not in user PATH by default
[[ -d /sbin && ":$PATH:" != *":/sbin:"* ]] && path+=(/sbin /usr/sbin)
typeset -U path

# Editor: Zed where installed (`zeditor` on Arch), else Neovim.
if (( $+commands[zed] )); then
  export EDITOR="zed --wait"
elif (( $+commands[zeditor] )); then
  export EDITOR="zeditor --wait"
else
  export EDITOR=nvim
fi
export VISUAL=$EDITOR

source $HOME/.zshconfig
source $HOME/.zshtheme
source $HOME/.zshaliases
source $HOME/.zshapps
# ~/.local/bin wins over the tool dirs .zshapps prepends (bun, mise, rbenv): standalone
# binaries there (omp, herdr, uv…) must shadow stale copies in ~/.bun/bin and friends.
path=($HOME/.local/bin $path)

# Machine-local overrides (not versioned), e.g. remote-eduvia containers: env owned by the platform
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
# omp disables images inside herdr unless forced; herdr relays kitty graphics to the outer terminal
[[ -n $HERDR_ENV ]] && export PI_FORCE_IMAGE_PROTOCOL=kitty
# omp skips tui.resizeScrollback=rebuild inside herdr: text written in a narrow window stayed
# narrow once widened. 0 redraws the whole history at the new width.
[[ -n $HERDR_ENV || -n $HC_TERMINAL_ID ]] && export PI_TUI_RESIZE_IN_PLACE=0

# >>> omp profile alias: omp4s >>>
omp4s() {
    command omp --profile=studio4s "$@"
}
# <<< omp profile alias: omp4s <<<

# zsh-syntax-highlighting: last, by design.
for _f in \
  /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  [[ -f $_f ]] && { source "$_f"; break; }
done
unset _f
