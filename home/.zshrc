HOMEBREW=$(brew --prefix)
# ZSH=$HOME/.oh-my-zsh
# Some OMZ plugins rely on this
# if [[ -z "$ZSH_CACHE_DIR" ]]; then
#   ZSH_CACHE_DIR="$ZSH/cache"
# fi

COMPLETION_WAITING_DOTS="true"
# DISABLE_UPDATE_PROMPT=true

autoload -U zmv

zstyle ':completion:*' use-cache yes
zmodload -F zsh/stat b:zstat

# eval "$(/opt/homebrew/bin/brew shellenv)"
eval "$(${HOMEBREW}/bin/brew shellenv)"

# Load shell dotfiles **BEFORE* oh-my-zsh
source $HOME/.shell/index.sh

# Load RBENV [don't need to load it here because ohmyzsh rbenv plugin in .zsh_plugins.txt is taking care of it ]
# eval "$(rbenv init -)"

[[ -z "${TERM}" ]] && export TERM=xterm-256color

# LOAD ANTIDOTE: https://antidote.sh/ (gets everything from .zsh_plugins.txt)
source $(brew --prefix)/opt/antidote/share/antidote/antidote.zsh
antidote load


# LOAD STUFF ***AFTER*** oh-my-zsh
source $HOME/.shell-after/index.sh

unsetopt correct_all

###-tns-completion-start-###
if [ -f /Users/kswedberg/.tnsrc ]; then
  source /Users/kswedberg/.tnsrc
fi
###-tns-completion-end-###

# From https://github.com/mathiasbynens/dotfiles
if which brew &>/dev/null  && [ -r "$(brew --prefix)/etc/profile.d/bash_completion.sh" ]; then
  # Ensure existing Homebrew v1 completions continue to work
  export BASH_COMPLETION_COMPAT_DIR="$(brew --prefix)/etc/bash_completion.d"
  source "$(brew --prefix)/etc/profile.d/bash_completion.sh"
elif [ -f /etc/bash_completion ]; then
  source /etc/bash_completion
fi

# Add tab completion for SSH hostnames based on ~/.ssh/config, ignoring wildcards
[ -e "$HOME/.ssh/config" ] && complete -o "default" -o "nospace" -W "$(grep "^Host" ~/.ssh/config | grep -v "[?*]" | cut -d " " -f2- | tr ' ' '\n')" scp sftp ssh

# Add tab completion for 1Password
eval "$(op completion zsh)"; compdef _op op

# tabtab source for yarn package
# uninstall by removing these lines or running `tabtab uninstall yarn`

test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# Completions for lla
fpath=(~/.zsh/completions $fpath)

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

export PATH="$HOME/.yarn/bin:$HOME/.config/yarn/global/node_modules/.bin:$PATH"

# fnm
FNM_PATH="/opt/homebrew/opt/fnm/bin"
if [ -d "$FNM_PATH" ]; then
  eval "`fnm env`"
fi

# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/kswedberg/google-cloud-sdk/path.zsh.inc' ]; then . '/Users/kswedberg/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/Users/kswedberg/google-cloud-sdk/completion.zsh.inc' ]; then . '/Users/kswedberg/google-cloud-sdk/completion.zsh.inc'; fi

# Completion for uv (Python package manager) and uvx
eval "$(uv generate-shell-completion zsh)"
eval "$(uvx --generate-shell-completion zsh)"
