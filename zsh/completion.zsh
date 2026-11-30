bindkey '^ ' autosuggest-accept                              # Ctrl+Space accepts the inline suggestion
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'    # case-insensitive: doc -> Documents
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
