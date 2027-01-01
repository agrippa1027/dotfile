#!/usr/bin/env bash
# Validate the installed configuration without reloading any running session.
set -euo pipefail

ok()  { printf '[ok] %s\n' "$1"; }
die() { printf '[error] %s\n' "$1" >&2; exit 1; }

cd "${XDG_CONFIG_HOME:-$HOME/.config}"
[[ "$HOME/.zshrc" -ef .zshrc ]] || die "$HOME/.zshrc does not point to $PWD/.zshrc"
[[ ${TERM:-dumb} != dumb ]] || export TERM=xterm-256color
if [[ -e .git ]]; then
  tracked=$(git ls-files -- gh/hosts.yml opencode/service.json zsh/secrets.zsh)
  [[ -z "$tracked" ]] || die "Private files in the Git index: $tracked"
fi

for cmd in aerospace skhd tmux zsh starship zoxide fzf yazi python3 nvim; do
  command -v "$cmd" >/dev/null || die "Required command missing: $cmd"
done
for file in /opt/homebrew/opt/fzf/shell/{completion,key-bindings}.zsh \
            /opt/homebrew/opt/nvm/nvm.sh \
            "$HOME/dev/daily-log.nvim/lua/daily-log/init.lua"; do
  [[ -r "$file" ]] || die "Required file missing: $file"
done
for file in aerospace/{auto-grid,scratchpad,stremio}.sh stremio/launch skhd/log.sh; do
  [[ -x "$file" ]] || die "Launcher is not executable: $file"
done

for file in scripts/*.sh skhd/log.sh aerospace/scratchpad.sh; do bash -n "$file"; done
for file in .zshrc zsh/{aliases,exports,interactive,nvm}.zsh aerospace/{auto-grid,stremio}.sh stremio/launch; do
  zsh -fn "$file"
done
scripts/backup-dotfiles.sh --dry-run >/dev/null
python3 scripts/check-files.py
ok 'Shell syntax, backup paths, settings and shortcuts'

borders/bordersrc check >/dev/null
aerospace reload-config --dry-run --no-gui --warnings-as-errors
ok 'Borders and AeroSpace'

ghostty=/Applications/Ghostty.app/Contents/MacOS/ghostty
[[ -x "$ghostty" ]] || die 'Ghostty is missing'
"$ghostty" +validate-config --config-file="$PWD/ghostty/config"
ok 'Ghostty'

# Use a private socket and an inert pane. Never source into the work server.
tmp=$(mktemp -d "${TMPDIR:-/tmp}/config-check.XXXXXXXX")
test_tmux() { tmux -S "$tmp/tmux" "$@"; }
cleanup() {
  test_tmux kill-server >/dev/null 2>&1 || true
  rm -f "$tmp/tmux"
  rmdir "$tmp"
}
trap cleanup EXIT
test_tmux -f "$PWD/tmux/tmux.conf" new-session -d -s config-check 'sleep 30'
features=$(test_tmux show-options -sv terminal-features)
[[ "$features" == *xterm-ghostty:RGB:extkeys:clipboard:focus:hyperlinks:osc7:title* ]] ||
  die 'Ghostty terminal capabilities are incomplete'
test_tmux source-file "$PWD/tmux/tmux.conf"
[[ $(test_tmux show-options -sv terminal-features) == "$features" ]] || die 'Reload changed terminal features'
[[ $(test_tmux show-options -gv prefix) == C-Space ]] || die 'Expected C-Space prefix'
[[ $(test_tmux show-options -gv prefix2) == None ]] || die 'Unexpected secondary prefix'
[[ $(test_tmux list-keys -T root M-Enter) == *"split-window -v"* ]] || die 'Missing vertical split'
trap - EXIT
cleanup
ok 'Isolated tmux startup, reload and shortcuts'

# Run all integration checks after the same interactive startup.
zsh -ic '
  fail() { print -u2 -r -- "[error] $1"; exit 1 }
  [[ $(bindkey -M viins "^R") == "\"^R\" fzf-history-widget" ]] || fail "Missing fzf history"
  [[ ${(j: :)ZSH_AUTOSUGGEST_STRATEGY} == "history completion" ]] || fail "Wrong autosuggestion strategy"
  [[ ${_comps[ggp]} == _git ]] || fail "Missing Git alias completion"
  [[ ${_comps[docker]} == _docker ]] || fail "Missing Docker completion"
  files=($^fpath/_docker(N))
  [[ $files[1] == /opt/homebrew/share/zsh/site-functions/_docker ]] || fail "Wrong Docker completion"
  _zsh_autosuggest_strategy_completion "docker syst"
  [[ $suggestion == "docker system" ]] || fail "Docker autosuggestion failed"
'
STARSHIP_CONFIG="$PWD/starship.toml" starship explain >/dev/null
ok 'Zsh keybindings, completions, autosuggestions and Starship'

NVIM_LOG_FILE=/dev/null nvim --headless -i NONE \
  '+if v:errmsg != "" | cquit | endif' '+qa'
ok 'Neovim startup'
