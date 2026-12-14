# TODO: use universal file preview

# 'junegunn/fzf', command line fuzzy finder
export FZF_DEFAULT_COMMAND="git ls-files --cached --others --exclude-standard 2>/dev/null || fd --type f --type l $FD_OPTIONS"
export FZF_DEFAULT_OPTS="\
  --no-mouse \
  --height 80% \
  --cycle \
  --no-scrollbar \
  --border=none \
  --marker=+ \
  --reverse \
  --multi \
  --info=inline \
  --preview='if [ -d {} ]; then tree -C -L 2 {}; elif [ -f {} ]; then bat -f --style=numbers {}; fi' \
  --preview-window='right:60%:wrap,<50(bottom,50%)' \
  --history='$HOME/.fzf_history' --history-size=50 \
  --bind='f3:execute(bat --style=numbers {} || less -f {})' \
  --bind='f4:execute($EDITOR {})' \
  --bind='alt-w:toggle-preview-wrap' \
  --bind='ctrl-d:half-page-down' \
  --bind='ctrl-u:half-page-up' \
  --bind='ctrl-x:execute(rm -i {+})+abort' \
  --bind='ctrl-l:clear-query+first' \
  --bind='ctrl-y:execute-silent(echo {+} | pbcopy)+abort' \
  --bind='ctrl-\:change-preview-window(hidden|bottom,50%|right:60%)'"

# Catppuccin Mocha colors from https://github.com/catppuccin/fzf (MIT), themes/catppuccin-fzf-mocha.sh,
# appended to the options above instead of replacing them; bg:#1E1E2E dropped so fzf keeps the terminal background (iTerm2 transparency)
export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS \
--color=bg+:#313244,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A \
--color=border:#6C7086,label:#CDD6F4"

# CTRL-T - Paste the selected files and directories onto the command-line
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview='if [ -d {} ]; then tree -C -L 2 {}; elif [ -f {} ]; then bat -f --style=numbers {}; fi'"

# CTRL-R - Paste the selected command from history onto the command-line
# CTRL-Y to copy the command into clipboard using pbcopy
# CTRL-X to delete the entry from the history file (bound further down, after fzf --zsh)
export FZF_CTRL_R_OPTS="
  --height 60%
  --preview-window='bottom:3:wrap:border-top,<50(bottom:3:wrap:border-top)'
  --with-nth '2..'
  --preview 'echo {2..}'
  --bind 'ctrl-y:execute-silent(echo -n {2..} | pbcopy)+abort'
  --bind 'change:first'
  --color header:italic
  --header 'Press CTRL-Y to copy command into clipboard, CTRL-X to delete it from history'"

# Override built-in 'cd' shell command to show all subdirs in fzf if called without args (like ALT+C does)
# Alt-C, cd into the selected directory
# export FZF_ALT_C_OPTS="--preview 'tree -C -L 2 {}'"
# export FZF_ALT_C_COMMAND="fd --type d $FD_OPTIONS"
cd() {
  if [ $# -gt 0 ]; then
    builtin cd "$@" || return;
    return;
  fi

  selected_dir=$(fd --type d $FD_OPTIONS | fzf \
    --no-multi \
    --height 60% \
    --preview 'tree -C -L 2 {}')

  if [ -n "$selected_dir" ]; then
    cd "$selected_dir" || return;
  fi
}

# Use fd (https://github.com/sharkdp/fd) instead of the default find
# for fzf '**' shell completions (vim **<Tab>)
# - The first argument to the function ($1) is the base path to start traversal
_fzf_compgen_path() {
  fd . "$1"
}

# Use fd to generate the list for directory completion (cd **<Tab>)
_fzf_compgen_dir() {
  fd --type d . "$1"
}

# ============================================================
# Merged from the old root zshrc (lewagon-based setup)
# Settings that conflict with the ones above are kept commented out
# and marked "(old zshrc, overridden above)"; pick one and delete the other.
# ============================================================

# ---- FZF -----

# (old zshrc, overridden above)
# export FZF_DEFAULT_OPTS="--no-mouse --height 50% --reverse --multi --inline-info --preview='[[ \$(file --mime {}) =~ binary ]] && echo {} is a binary file || (bat --style=numbers --color=always {} || cat {}) 2> /dev/null | head -300' --preview-window='right:hidden:wrap' --bind='f3:execute(bat --style=numbers {} || less -f {}),f2:toggle-preview,ctrl-d:half-page-down,ctrl-u:half-page-up,ctrl-a:select-all+accept,ctrl-y:execute-silent(echo {+} | pbcopy)'"

# -- Use fd instead of fzf --

# (old zshrc, overridden by fd/fd.rc.sh)
# FD_OPTIONS="--follow --exclude .git --exclude node_modules"

# (old zshrc, overridden above)
# export FZF_DEFAULT_COMMAND="git ls-files --cached --others --exclude-standard | fd --type f --type l $FD_OPTIONS"
# export FZF_CTRL_T_COMMAND="fd $FD_OPTIONS"
export FZF_ALT_C_COMMAND="fd --type d $FD_OPTIONS"

# Use fd (https://github.com/sharkdp/fd) for listing path candidates.
# - The first argument to the function ($1) is the base path to start traversal
# - See the source code (completion.{bash,zsh}) for the details.
# (old zshrc, overridden above)
# _fzf_compgen_path() {
#   fd --hidden --exclude .git . "$1"
# }

# Use fd to generate the list for directory completion
# (old zshrc, overridden above)
# _fzf_compgen_dir() {
#   fd --type=d --hidden --exclude .git . "$1"
# }

# ---- FZF Git -----

# https://github.com/junegunn/fzf-git.sh
[ -f "$DOTFILES/vendor/fzf-git.sh/fzf-git.sh" ] && source "$DOTFILES/vendor/fzf-git.sh/fzf-git.sh"

# --- setup fzf theme ---
fg="#CBE0F0"
bg="#011628"
bg_highlight="#143652"
purple="#B388FF"
blue="#06BCE4"
cyan="#2CF9ED"

# ---- FZF Preview -----

show_file_or_dir_preview="if [ -d {} ]; then eza --tree --color=always {} | head -200; else bat -n --color=always --line-range :500 {}; fi"

# (old zshrc, overridden above)
# export FZF_CTRL_T_OPTS="--preview '$show_file_or_dir_preview'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"

# Advanced customization of fzf options via _fzf_comprun function
# - The first argument to the function is the name of the command.
# - You should make sure to pass the rest of the arguments to fzf.
_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
    cd)           fzf --preview 'eza --tree --color=always {} | head -200' "$@" ;;
    export|unset) fzf --preview "eval 'echo ${}'"         "$@" ;;
    ssh)          fzf --preview 'dig {}'                   "$@" ;;
    *)            fzf --preview "$show_file_or_dir_preview" "$@" ;;
  esac
}

# Enable fuzzy search key bindings and auto completion
# Set up fzf key bindings and fuzzy completion
command -v fzf >/dev/null && eval "$(fzf --zsh)"

# Ctrl+R picker: ctrl-x removes the highlighted entry from the history file.
# Registered only when every part is present: fzf >= 0.60.0 (the `exclude` action), perl (the
# widget then lists numbered records), and the helper script. Otherwise there is no key.
# `exclude` hides the entry in this picker; the running shell keeps it in memory until it restarts.
# If ~/.zshrc.local sets FZF_CTRL_R_OPTS, append to it (`FZF_CTRL_R_OPTS+=" ..."`); do not overwrite it.
if command -v fzf >/dev/null 2>&1 && command -v perl >/dev/null 2>&1; then
  _fzf_hist_helper="$DOTFILES/fzf/fzf-history-delete"
  _fzf_hist_file="${HISTFILE:-$HOME/.zsh_history}"
  autoload -Uz is-at-least
  if [[ -r $_fzf_hist_helper && $_fzf_hist_helper != *\'* && $_fzf_hist_file != *\'* ]] \
      && is-at-least 0.60.0 "${$(fzf --version)[(w)1]}"; then
    FZF_CTRL_R_OPTS="${FZF_CTRL_R_OPTS:+$FZF_CTRL_R_OPTS }--bind 'ctrl-x:execute-silent(HISTFILE=${(q)_fzf_hist_file} zsh ${(q)_fzf_hist_helper} {f})+exclude'"
  fi
  unset _fzf_hist_helper _fzf_hist_file
fi

# legacy: ~/.fzf.zsh was generated by $(brew --prefix)/opt/fzf/install, replaced by `fzf --zsh` above
# [ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
