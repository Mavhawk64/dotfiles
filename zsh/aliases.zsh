alias python=python3
alias zshconfig='${EDITOR:-nvim} ~/.zshrc'
alias reloadzsh='exec zsh'
(( $+commands[eza] )) && alias ls='eza' && alias ll='eza -alF --group-directories-first'
(( $+commands[bat] )) && alias cat='bat --paging=never'
[[ -x "$HOME/repos/project-euler/create_new_rust_problem.sh" ]] && alias crp="$HOME/repos/project-euler/create_new_rust_problem.sh"
[[ -x "$HOME/repos/project-euler/mavgc.sh" ]] && alias mavgc="$HOME/repos/project-euler/mavgc.sh"
