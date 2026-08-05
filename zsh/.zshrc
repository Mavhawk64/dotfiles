# Powerlevel10k instant prompt. Keep near the top.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
zstyle ':omz:update' mode auto
export EDITOR=nvim VISUAL=nvim PAGER=less
export PATH="$HOME/.local/bin:$HOME/bin:$HOME/.cargo/bin:$HOME/.juliaup/bin:$PATH"
if [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
elif [[ -x "$HOME/.linuxbrew/bin/brew" ]]; then
  eval "$("$HOME/.linuxbrew/bin/brew" shellenv)"
elif [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi
[[ -r "$HOME/.config/zsh/distro.zsh" ]] && source "$HOME/.config/zsh/distro.zsh"
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern cursor root line)
ZSH_HIGHLIGHT_PATTERNS=('rm -rf *' 'fg=white,bold,bg=red')
plugins=(command-not-found extract docker git github gitignore history-substring-search kubectl node npm nvm yarn volta vscode sudo web-search z zsh-autosuggestions zsh-syntax-highlighting)
(( $+commands[brew] )) && plugins+=(brew)
(( $+commands[deno] )) && plugins+=(deno)
source "$ZSH/oh-my-zsh.sh"
[[ -r "$HOME/.config/zsh/aliases.zsh" ]] && source "$HOME/.config/zsh/aliases.zsh"
[[ -r "$HOME/.config/zsh/local.zsh" ]] && source "$HOME/.config/zsh/local.zsh"
[[ -r "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"


# Added by Antigravity CLI installer
export PATH="/home/maverick/.local/bin:$PATH"
