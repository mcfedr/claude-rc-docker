export PATH="$HOME/.cargo/bin:$PATH"
# Nested scripts keep the version their parent shell picked. fnm leaves a symlink per shell, so those go in /tmp.
if [ -z "$FNM_MULTISHELL_PATH" ]; then
    export FNM_VERSION_FILE_STRATEGY=recursive
    eval "$(XDG_STATE_HOME=/tmp fnm env --use-on-cd --log-level error --shell bash)" >/dev/null
fi
