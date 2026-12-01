# Shared across machines via ~/projects/dotfiles (~/.zshrc is a symlink to this file).
# This repo is PUBLIC: put secrets and machine-only settings in ~/.zshrc.local (not in git).

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Homebrew completions (HOMEBREW_PREFIX comes from `brew shellenv` in ~/.zprofile)
if [[ -z $HOMEBREW_PREFIX ]] && (( $+commands[brew] )); then
  HOMEBREW_PREFIX="$(brew --prefix)"
fi
[[ -n $HOMEBREW_PREFIX ]] && FPATH="$HOMEBREW_PREFIX/share/zsh/site-functions:${FPATH}"

# ---------------------------------------------------------------------------
# PATH: each entry is only added if the directory exists on this machine
# ---------------------------------------------------------------------------
typeset -U path  # drop duplicates
path_prepend() { [[ -d $1 ]] && path=("$1" $path) }
path_append()  { [[ -d $1 ]] && path+=("$1") }

path_append  /opt/flutter/bin
path_prepend /opt/shorebird/bin
path_append  "$HOME/Library/Android/sdk/platform-tools"
path_append  "$HOME/go/bin"
path_append  "$HOME/.pub-cache/bin"
path_prepend /Library/TeX/texbin
path_prepend "$HOME/.codeium/windsurf/bin"  # Added by Windsurf
path_prepend "$HOME/.local/bin"             # pipx / uv; keep first

[[ -d "/Applications/Android Studio.app/Contents/jbr/Contents/Home" ]] &&
  export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"

# ---------------------------------------------------------------------------
# oh-my-zsh
# ---------------------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

# Add wisely, as too many plugins slow down shell startup.
plugins=(
  git
  zsh-autosuggestions
  pip
)
(( $+commands[poetry] )) && plugins+=(poetry)
# zsh-syntax-highlighting: oh-my-zsh custom plugin if installed that way, else Homebrew's (below)
[[ -d "${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-syntax-highlighting" ]] &&
  plugins+=(zsh-syntax-highlighting)

source $ZSH/oh-my-zsh.sh

if [[ ${plugins[(I)zsh-syntax-highlighting]} -eq 0 && -n $HOMEBREW_PREFIX &&
      -r "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# ---------------------------------------------------------------------------
# Editor
# ---------------------------------------------------------------------------
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='nvim'
fi

if [[ $(defaults read -g AppleInterfaceStyle 2>/dev/null) == "Dark" ]]; then
  export VIM_THEME="dark"
else
  export VIM_THEME="light"
fi

# ---------------------------------------------------------------------------
# Aliases
# ---------------------------------------------------------------------------
alias v="nvim"
alias vim="nvim"
alias ls="eza --icons=always"
alias j=just

# git
alias gap='git add --patch'
alias gl='git log'
alias gdc='git diff --cached'
alias glp='git log -p'
alias gcm='git commit --amend'
alias gpf='git push --force'

# fshow - git commit browser
fshow() {
  git log --graph --color=always \
      --format="%C(auto)%h%d %s %C(black)%C(bold)%cr" "$@" |
  fzf --ansi --no-sort --reverse --tiebreak=index --bind=ctrl-s:toggle-sort \
      --bind "ctrl-m:execute:
                (grep -o '[a-f0-9]\{7\}' | head -1 |
                xargs -I % sh -c 'git show --color=always % | less -R') << 'FZF-EOF'
                {}
FZF-EOF"
}

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# ---------------------------------------------------------------------------
# Language version managers (only if installed)
# ---------------------------------------------------------------------------
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

if [[ -d $HOME/.pyenv ]]; then
  export PYENV_ROOT="$HOME/.pyenv"
  [[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
  eval "$(pyenv init -)"
  eval "$(pyenv virtualenv-init - 2>/dev/null)"  # no-op if pyenv-virtualenv isn't installed
fi

(( $+commands[rbenv] )) && eval "$(rbenv init - zsh)"

# ---------------------------------------------------------------------------
# fzf
# ---------------------------------------------------------------------------
if [[ -f ~/.fzf.zsh ]]; then
  source ~/.fzf.zsh
elif (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi
export FZF_DEFAULT_OPTS='
  --height=80%
  --layout=reverse
  --border
  --preview="
    if [ -d {} ]; then
      eza --tree --color=always {} | head -200
    else
      bat --style=numbers --color=always {} 2>/dev/null
    fi
  "
  --preview-window=right:60%
'
alias fzf="fzf --reverse"
alias fzf_pre="fzf --preview 'bat --color=always {}' --preview-window 70%"

# zoxide, used as a replacement for cd
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

export CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN=1

# Machine-specific settings and secrets (not in git)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
