# Set Zsh history file location
export HISTFILE=${ZDOTDIR:-$HOME}/.zsh_history

# Put mise shims on PATH early so that mise-managed commands (nvim, eza, bat,
# fzf, ghq, etc.) are available before completions, OS-specific configs, and
# aliases are evaluated. `mise activate` is deferred until after Zim, because
# it calls compinit and would trigger Zim's "completion already initialized"
# warning.
path=(${XDG_DATA_HOME:-${HOME}/.local/share}/mise/shims(N-/) $path)

# Load completions configuration
[[ -s ${ZDOTDIR}/completions.zsh ]] && source ${ZDOTDIR}/completions.zsh

# Start configuration added by Zim install {{{
#
# User configuration sourced by interactive shells
#

# -----------------
# Zsh configuration
# -----------------

#
# History
#

# Remove older command from the history if a duplicate is to be added.
setopt HIST_IGNORE_ALL_DUPS

#
# Input/output
#

# Set editor default keymap to emacs (`-e`) or vi (`-v`)
bindkey -e

# Prompt for spelling correction of commands.
#setopt CORRECT

# Customize spelling correction prompt.
#SPROMPT='zsh: correct %F{red}%R%f to %F{green}%r%f [nyae]? '

# Remove path separator from WORDCHARS.
WORDCHARS=${WORDCHARS//[\/]}

# -----------------
# Zim configuration
# -----------------

# Use degit instead of git as the default tool to install and update modules.
#zstyle ':zim:zmodule' use 'degit'

# --------------------
# Module configuration
# --------------------

#
# git
#

# Set a custom prefix for the generated aliases. The default prefix is 'G'.
#zstyle ':zim:git' aliases-prefix 'g'

#
# input
#

# Append `../` to your input for each `.` you type after an initial `..`
#zstyle ':zim:input' double-dot-expand yes

#
# termtitle
#

# Set a custom terminal title format using prompt expansion escape sequences.
# See http://zsh.sourceforge.net/Doc/Release/Prompt-Expansion.html#Simple-Prompt-Escapes
# If none is provided, the default '%n@%m: %~' is used.
#zstyle ':zim:termtitle' format '%1~'

#
# zsh-autosuggestions
#

# Disable automatic widget re-binding on each precmd. This can be set when
# zsh-users/zsh-autosuggestions is the last module in your ~/.zimrc.
ZSH_AUTOSUGGEST_MANUAL_REBIND=1

# Customize the style that the suggestions are shown with.
# See https://github.com/zsh-users/zsh-autosuggestions/blob/master/README.md#suggestion-highlight-style
#ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=242'

#
# zsh-syntax-highlighting
#

# Set what highlighters will be used.
# See https://github.com/zsh-users/zsh-syntax-highlighting/blob/master/docs/highlighters.md
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets)

# Customize the main highlighter styles.
# See https://github.com/zsh-users/zsh-syntax-highlighting/blob/master/docs/highlighters/main.md#how-to-tweak-it
#typeset -A ZSH_HIGHLIGHT_STYLES
#ZSH_HIGHLIGHT_STYLES[comment]='fg=242'

# ------------------
# Initialize modules
# ------------------

ZIM_HOME=${ZDOTDIR:-${HOME}}/.zim
# Download zimfw plugin manager if missing.
if [[ ! -e ${ZIM_HOME}/zimfw.zsh ]]; then
  if (( ${+commands[curl]} )); then
    curl -fsSL --create-dirs -o ${ZIM_HOME}/zimfw.zsh \
        https://github.com/zimfw/zimfw/releases/latest/download/zimfw.zsh
  else
    mkdir -p ${ZIM_HOME} && wget -nv -O ${ZIM_HOME}/zimfw.zsh \
        https://github.com/zimfw/zimfw/releases/latest/download/zimfw.zsh
  fi
fi
# Install missing modules, and update ${ZIM_HOME}/init.zsh if missing or outdated.
if [[ ! ${ZIM_HOME}/init.zsh -nt ${ZDOTDIR:-${HOME}}/.zimrc ]]; then
  source ${ZIM_HOME}/zimfw.zsh init
fi
# Initialize modules.
source ${ZIM_HOME}/init.zsh
# }}} End configuration added by Zim install

# Initialize mise (development tools version manager) after Zim so that
# compinit has already been run by Zim's completion module.
if (( ${+commands[mise]} )); then
  eval "$(mise activate zsh)"
fi


# Load OS-specific and common configurations
case ${OSTYPE} in
  darwin*)
    [[ -s ${ZDOTDIR}/macos.zsh ]] && source ${ZDOTDIR}/macos.zsh
    ;;
  linux*)
    [[ -s ${ZDOTDIR}/linux.zsh ]] && source ${ZDOTDIR}/linux.zsh
    ;;
esac
[[ -s ${ZDOTDIR}/aliases.zsh ]] && source ${ZDOTDIR}/aliases.zsh

# Initialize fzf shell integration (Ctrl+R, Ctrl+T, Alt+C)
if (( ${+commands[fzf]} )); then
  eval "$(fzf --zsh)"
fi

# Initialize zoxide (smart directory navigation)
if (( ${+commands[zoxide]} )); then
  eval "$(zoxide init zsh)"
fi

# Load machine-local settings (not tracked by git; see .gitignore).
# Sourced last so that it can override anything defined above.
[[ -s ${ZDOTDIR}/local.zsh ]] && source ${ZDOTDIR}/local.zsh

if (( ${+commands[zprof]} )); then
  zprof | less
fi
