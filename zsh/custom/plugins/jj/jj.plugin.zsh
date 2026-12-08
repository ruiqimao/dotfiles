# Find the nearest repo walking up from the current directory. At each level a
# colocated .jj wins over .git; the search stops at the first .jj or .git.
# Sets _NEAREST_REPO_KIND (jj|git) and _NEAREST_REPO_ROOT; returns 1 if none.
_nearest_repo() {
	local dir=$PWD
	while true; do
		if [[ -d $dir/.jj ]]; then
			_NEAREST_REPO_KIND=jj
			_NEAREST_REPO_ROOT=$dir
			return 0
		fi
		if [[ -e $dir/.git ]]; then
			_NEAREST_REPO_KIND=git
			_NEAREST_REPO_ROOT=$dir
			return 0
		fi
		[[ $dir == / ]] && return 1
		dir=${dir:h}
	done
}

jj_prompt_info() {
	(( $+commands[jj] )) || return 0

	# info format: <name>|<empty>|<conflict>
	# <name> is either the bookmark or the first letter of its change ID.
	local info
	info=$(jj --color never log --no-graph -r @ -T 'try(local_bookmarks.first().name(), change_id.shortest()) ++ "|" ++ self.empty() ++ "|" ++ self.conflict()' 2>/dev/null) || return 0

	local name=${info%%|*}
	local rest=${info#*|}
	local empty=${rest%%|*}
	local conflict=${rest##*|}

	local state=$ZSH_THEME_JJ_PROMPT_CLEAN
	if [[ $empty == false || $conflict == true ]]; then
		state=$ZSH_THEME_JJ_PROMPT_DIRTY
	fi

	printf '%s%s%s%s' "$ZSH_THEME_JJ_PROMPT_PREFIX" "$name" "$state" "$ZSH_THEME_JJ_PROMPT_SUFFIX"
}

# Override git_prompt_info to show the prompt for the nearest repo, jj or git.
if [[ -z $_OMZ_JJ_PROMPT_LOADED ]] && (( ${+functions[git_prompt_info]} )); then
	functions[_omz_git_prompt_info_orig]=$functions[git_prompt_info]
	function git_prompt_info() {
		if _nearest_repo && [[ $_NEAREST_REPO_KIND == jj ]]; then
			jj_prompt_info
		else
			_omz_git_prompt_info_orig
		fi
	}
	_OMZ_JJ_PROMPT_LOADED=1
fi
