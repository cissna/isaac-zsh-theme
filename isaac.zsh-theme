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
                                              
ZSH_THEME_VIRTUALENV_PREFIX="%{\e[38;5;208m%}("
ZSH_THEME_VIRTUALENV_SUFFIX=")%{$reset_color%}"
# ───────────────────────────────────────────────────────────────────────$

# Git branch info with unstaged (+) before and staged (*) after branch
function git_branch_info() {
  local branch staged dirty untracked

  # Bail if not in a git repo
  branch=$(git symbolic-ref --short HEAD 2>/dev/null) || return

  # Staged changes (in index)
  if ! git diff --quiet --cached --; then
    staged='*'
  else
    staged=''
  fi

  # Unstaged changes (in working tree) OR any untracked files
  if ! git diff --quiet -- || [[ -n $(git ls-files --others --exclude-standard) ]]; then
    dirty='+'
  else
    dirty=''
  fi

  # Emit: +branch* wrapped in yellow, omit parens if you prefer
  echo " %{$fg[yellow]%}(${dirty}${branch}${staged})%{$reset_color%}"
}


# Return code indicator (shows non-zero exit code in red)
local return_code="%(?..%{$fg[red]%}%? ↵%{$reset_color%})"

# User prompt (only username)
local user_host='%{$terminfo[bold]$fg[green]%}%n%{$reset_color%}'
# Current directory
local current_dir='%{$terminfo[bold]$fg[blue]%} %~%{$reset_color%}'

# Language/tool version segments (plugins emit only when active)
local nvm_node='$(nvm_prompt_info)'
local rvm_ruby='$(ruby_prompt_info)'
local jenv_java='$(jenv_prompt_info)'

# Git branch info
local git_branch='$(git_branch_info)'

# Python virtualenv segment
local venv_python='$(virtualenv_prompt_info)'

# Left prompt
PROMPT="╭─${user_host}${current_dir}${nvm_node}${rvm_ruby}${jenv_java}${git_branch}
╰─%B$%b "

# Right prompt: return code then virtualenv name (in orange)
RPS1="${return_code} ${venv_python}"

# Ruby formatting

ZSH_THEME_RUBY_PROMPT_PREFIX="%{$fg[red]%}‹"
ZSH_THEME_RUBY_PROMPT_SUFFIX="›%{$reset_color%}"

