# %m would render "mac" (hostname is mac.lan); we want the macOS LocalHostName.
# Resolved once per shell, not on every redraw.
: ${PROMPT_HOST:=$(scutil --get LocalHostName 2>/dev/null || print -r -- ${HOST%%.*})}

# Rebuilt each prompt so the git branch stays current.
set_prompt() {
  PS1="%n@${PROMPT_HOST} $(git_custom_status)[%~]%B$%b "
}
precmd_functions+=(set_prompt)
