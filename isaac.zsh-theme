# ~/.oh-my-zsh/themes/isaac.zsh-theme
# Based on bira theme with nvm, rvm, jenv and virtualenv support

# Allow command substitutions in PROMPT and RPROMPT                 
setopt prompt_subst                                                

# ───────────────────────────────────────────────────────────────────────$
# Plugin-controlled prefix/suffix variables:
ZSH_THEME_NVM_PROMPT_PREFIX=" %{$fg[green]%}‹node-"                  
ZSH_THEME_NVM_PROMPT_SUFFIX="›%{$reset_color%}"
                                     
ZSH_THEME_RVM_PROMPT_PREFIX=" %{$fg[red]%}‹"
ZSH_THEME_RVM_PROMPT_SUFFIX="›%{$reset_color%}"

ZSH_THEME_JENV_PROMPT_PREFIX=" %{$fg[blue]%}‹"
ZSH_THEME_JENV_PROMPT_SUFFIX="›%{$reset_color%}"
# ───────────────────────────────────────────────────────────────────────$

# Git branch info with unstaged (+) before and staged (*) after branch
function git_branch_info() {
  local info branch staged dirty nl=$'\n'

  # One call reports the branch and every change; fails outside a git repo
  info=$(git --no-optional-locks status --porcelain=v2 --branch --untracked-files=normal 2>/dev/null) || return

  branch=${${info#*\# branch.head }%%$nl*}
  [[ $branch == '(detached)' ]] && return

  # Changed files are listed as "1 XY ..." (or "2 XY ..." for renames), where X
  # is the staged state, Y the unstaged state, and "." means unchanged.
  # "u" lines are merge conflicts and "?" lines are untracked files.
  [[ $info == *$nl([12]\ [^.]|u\ )* ]] && staged='*'
  [[ $info == *$nl([12]\ ?[^.]|[u\?]\ )* ]] && dirty='+'

  # Emit: +branch* wrapped in yellow, omit parens if you prefer
  echo " %{$fg[yellow]%}(${dirty}${branch}${staged})%{$reset_color%}"
}


# User prompt (only username)
local user_host='%{$terminfo[bold]$fg[green]%}%n%{$reset_color%}'
# Current directory
local current_dir='%{$terminfo[bold]$fg[blue]%} %~%{$reset_color%}'

# Version and git segments, filled in once per prompt by _isaac_precmd. Redrawing
# the right prompt re-expands PROMPT too, so calling git/nvm from PROMPT itself
# would run them again in the middle of typing.
local segments='${_isaac_segments}'

# Left prompt
PROMPT="╭─${user_host}${current_dir}${segments}
╰─%B$%b "

# ── Right prompt: exit code, then the full virtualenv path ─────────────────
# As the typed line grows, the right prompt shrinks to fit beside it:
#   127 ↵ (~/code/app/.venv)  →  (~/code/app/.venv)  →  (.../app/.venv)
#   →  (.../.venv)  →  nothing
# It grows back when text is deleted.

# Don't let activate scripts add their own "(.venv)" to the left prompt
export VIRTUAL_ENV_DISABLE_PROMPT=1

typeset -g _isaac_segments='' _isaac_rprompt=''
typeset -gi _isaac_status=0

# Width of the last line of PROMPT ("╰─$ "). Update this if that line changes.
typeset -gi _isaac_left_width=4

# Set REPLY to the most detailed right prompt that fits in $1 columns
function _isaac_fit_rprompt() {
  emulate -L zsh
  local -i avail=$1
  local code='' venv=${VIRTUAL_ENV%/} text rest
  REPLY=''

  (( _isaac_status )) && code="${_isaac_status} ↵"
  [[ -n $HOME && ( $venv == $HOME || $venv == $HOME/* ) ]] && venv="~${venv#$HOME}"
  venv=${(V)venv}

  if [[ -z $venv ]]; then
    [[ -n $code ]] && (( ${(m)#code} <= avail )) && REPLY="%F{red}${code}%f"
    return 0
  fi

  text="($venv)"
  if [[ -n $code ]] && (( ${(m)#code} + 1 + ${(m)#text} <= avail )); then
    REPLY="%F{red}${code}%f "
  else
    # Drop leading directories one at a time. Longest candidates go first, so a
    # "..." that wouldn't make the path shorter than the full one is never used.
    rest=$venv
    while (( ${(m)#text} > avail )); do
      [[ ${rest#/} == */* ]] || return 0
      rest=${${rest#/}#*/}
      text="(.../$rest)"
    done
  fi
  REPLY+="%F{208}${text//\%/%%}%f"
}

# Set _isaac_rprompt for the text now on the command line; fail if unchanged
function _isaac_update_rprompt() {
  emulate -L zsh
  # Only the first line shares a row with the right prompt. POSTDISPLAY is
  # where plugins such as zsh-autosuggestions put their greyed-out text.
  local line="${PREDISPLAY-}${BUFFER-}${POSTDISPLAY-}" part REPLY
  line=${line%%$'\n'*}
  local -i col=_isaac_left_width

  while [[ $line == *$'\t'* ]]; do
    part=${(V)line%%$'\t'*}
    (( col = ((col + ${(m)#part}) / 8 + 1) * 8 ))
    line=${line#*$'\t'}
  done
  part=${(V)line}
  (( col += ${(m)#part} ))

  # zsh hides the right prompt unless one column stays free beside it
  _isaac_fit_rprompt $(( COLUMNS - ${ZLE_RPROMPT_INDENT:-1} - col - 1 ))
  [[ $REPLY != "$_isaac_rprompt" ]] || return 1
  _isaac_rprompt=$REPLY
}

function _isaac_precmd() {
  _isaac_status=$?
  _isaac_segments="$(nvm_prompt_info)$(ruby_prompt_info)$(jenv_prompt_info)$(git_branch_info)"
  _isaac_update_rprompt
  return 0
}

# No `emulate` here: reset-prompt needs the shell's own prompt_subst setting
function _isaac_line_pre_redraw() {
  [[ $CONTEXT == start ]] && _isaac_update_rprompt && zle reset-prompt
  return 0
}

autoload -Uz add-zsh-hook add-zle-hook-widget
add-zsh-hook precmd _isaac_precmd
add-zle-hook-widget line-pre-redraw _isaac_line_pre_redraw

# Single quotes: the path is expanded as data, never run as code
RPS1='${_isaac_rprompt}'

# Ruby formatting

ZSH_THEME_RUBY_PROMPT_PREFIX="%{$fg[red]%}‹"
ZSH_THEME_RUBY_PROMPT_SUFFIX="›%{$reset_color%}"
