local ret_status="%(?:%{$fg_bold[green]%}➜ :%{$fg_bold[red]%}➜ %s)"

local parent_comm
parent_comm="$(ps -p $PPID -o comm=)"
case $parent_comm in
  /usr/bin/login|login)
    parent_comm=""
    ;;
esac
if [[ -n $TERM_PROGRAM && $parent_comm == *"$TERM_PROGRAM"* ]]; then
  parent_comm=""
fi
local parent="%{$fg[cyan]%}${parent_comm:t}"

PROMPT=''

if [[ -n $parent_comm ]]; then
  PROMPT+="$parent "
fi

PROMPT+='${ret_status}%{$fg_bold[green]%}%p'
PROMPT+='$(prompt_prefix)'
PROMPT+='%{$fg[white]%}$(prompt_path)'
PROMPT+='%{$fg_bold[blue]%}$(git_prompt_info)'
PROMPT+='%{$reset_color%}'

prompt_prefix() {
}

prompt_path() {
	printf '%%~ '
}

ZSH_THEME_GIT_PROMPT_PREFIX="git:(%{$fg[red]%}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%{$reset_color%} "
ZSH_THEME_GIT_PROMPT_DIRTY="%{$fg[blue]%}) %{$fg[yellow]%}✗%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_CLEAN="%{$fg[blue]%})"

ZSH_THEME_JJ_PROMPT_PREFIX="jj:(%{$fg[red]%}"
ZSH_THEME_JJ_PROMPT_SUFFIX="%{$reset_color%} "
ZSH_THEME_JJ_PROMPT_DIRTY="%{$fg[blue]%}) %{$fg[yellow]%}✗%{$reset_color%}"
ZSH_THEME_JJ_PROMPT_CLEAN="%{$fg[blue]%})"

# Local theme settings
ZSH_THEME_LOCAL=$HOME/.zsh-theme.local
if [[ ! -a $ZSH_THEME_LOCAL ]]; then
	touch $ZSH_THEME_LOCAL
fi
source $ZSH_THEME_LOCAL
