load-nvm() {
  [[ -s /opt/homebrew/opt/nvm/nvm.sh ]] || {
    print -u2 'NVM is required but /opt/homebrew/opt/nvm/nvm.sh is missing'
    return 1
  }
  [[ -s /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm ]] || {
    print -u2 'NVM completion is required but missing'
    return 1
  }
  unset -f nvm node npm npx corepack load-nvm
  source /opt/homebrew/opt/nvm/nvm.sh
  source /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm
}
nvm() { load-nvm || return; nvm "$@"; }
node() { load-nvm || return; node "$@"; }
npm() { load-nvm || return; npm "$@"; }
npx() { load-nvm || return; npx "$@"; }
corepack() { load-nvm || return; corepack "$@"; }
