export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

plugins=(
  git
  # zsh-syntax-highlighting
  fast-syntax-highlighting
  zsh-autosuggestions
  zsh-autocomplete
)

[[ -r "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

export EDITOR='nvim'

[[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

bindkey '\e[A' up-line-or-history
bindkey '\eOA' up-line-or-history
bindkey '\e[B' down-line-or-history
bindkey '\eOB' down-line-or-history

sp() {
  local dir projects="$HOME/src"
  [[ -d "$projects" ]] || projects="$HOME/source"
  dir=$(rg "$projects/" --hidden --files --no-ignore-vcs --null --glob '!{.git,node_modules,build,dist,target}' | xargs -0 -I {} dirname {} | awk '!x[$0]++' | fzf) && cd "$dir" && tmux new-session -A -s "${PWD:t}"
}
autoload -Uz sp

sc() {
  local dir
  dir=$(rg $HOME/.config/ --hidden --files --follow --no-ignore-vcs --null | xargs -0 -I {} dirname {} | awk '!x[$0]++' | fzf) && cd "$dir"
}
autoload -Uz sc

if [[ -r "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi
