load-nvm() {
  local prefix=/opt/homebrew/opt/nvm
  [[ -s $prefix/nvm.sh ]] || {
    print -u2 "NVM is missing: $prefix/nvm.sh"
    return 1
  }
  unfunction nvm node npm npx corepack load-nvm
  source "$prefix/nvm.sh" || return
  if [[ -s $prefix/etc/bash_completion.d/nvm ]]; then
    source "$prefix/etc/bash_completion.d/nvm"
  fi
}

nvm node npm npx corepack() {
  load-nvm || return
  "$funcstack[1]" "$@"
}
