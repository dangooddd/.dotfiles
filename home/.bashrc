################################################################################
# Common
################################################################################
shopt -s dotglob
shopt -s histappend
set -o emacs

HISTSIZE=10000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
PROMPT_COMMAND="history -a; history -n; ${PROMPT_COMMAND}"
export PATH="${HOME}/.pixi/bin:${HOME}/.local/bin:${PATH}"

if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv bash)"
    PATH="${HOMEBREW_PREFIX}/opt/coreutils/libexec/gnubin:${PATH}"
fi

export LESS="--tilde -RFXS"
export PAGER="less"
export EDITOR="nvim"
export VIRTUAL_ENV_DISABLE_PROMPT=1
export FZF_DEFAULT_OPTS="--color=16 --layout=reverse --height=15 --border=sharp --ansi"

export XDG_CONFIG_HOME="${HOME}/.config"
export XDG_CACHE_HOME="${HOME}/.cache"
export XDG_DATA_HOME="${HOME}/.local/share"
export XDG_STATE_HOME="${HOME}/.local/state"

################################################################################
# Initialization
################################################################################
if [[ -r ${HOME}/.bashrc.local ]]; then
    source "${HOME}/.bashrc.local"
fi

if [[ -r ${HOME}/.cargo/env ]]; then
    source "${HOME}/.cargo/env"
fi

for git_prompt in \
    /usr/share/git/completion/git-prompt.sh \
    /usr/lib/git-core/git-sh-prompt \
    ${HOMEBREW_PREFIX}/etc/bash_completion.d/git-prompt.sh
do
    if [[ -r $git_prompt ]]; then
        source "$git_prompt"
        break
    fi
done

for bash_completion in \
    /usr/share/bash-completion/bash_completion \
    /etc/bash_completion \
    ${HOMEBREW_PREFIX}/etc/profile.d/bash_completion.sh
do
    if [[ -r $bash_completion ]]; then
        source "$bash_completion"
        break
    fi
done

if command -v dircolors &> /dev/null; then
    eval "$(dircolors -b)"
fi

if command -v fzf &> /dev/null; then
    eval "$(fzf --bash)"
fi

if command -v ssh-agent &> /dev/null; then
    if [[ -z $SSH_AUTH_SOCK ]]; then
        eval "$(ssh-agent -s)" &> /dev/null
    fi
fi

################################################################################
# Functions
################################################################################
function ls {
    command ls --group-directories-first \
               --color=auto "$@"
}

function la {
    ls -Av
}

function cd {
    command cd "$@" || return
    la
}

function v {
    local venv="${1:-.venv}"
    local dir="$PWD"

    while true; do
        local target="$dir/$venv"
        local activate="$target/bin/activate"
        [[ -n $VIRTUAL_ENV && "$VIRTUAL_ENV" == "$target" ]] && return

        if [[ -r "$activate" ]]; then
            declare -F deactivate &> /dev/null && deactivate
            source "$activate" && echo "$target"
            return
        fi

        [[ "$dir" == "/" ]] && return 1
        dir="$(dirname "$dir")"
    done
}

function d {
    docker exec -it -e TERM="$TERM" -e COLORTERM="$COLORTERM" "$1" bash
}

function _docker_container_completion {
    local cmp
    cmp="${COMP_WORDS[COMP_CWORD]}"

    if (( COMP_CWORD == 1 )); then
        mapfile -t COMPREPLY < <(compgen -W "$(docker ps --format '{{.Names}}')" -- "$cmp")
    fi
}

complete -F _docker_container_completion d

################################################################################
# Prompt
################################################################################
color_reset='\[\e[0m\]'
color_pwd='\[\e[32m\]'
color_ok='\[\e[36m\]'
color_fail='\[\e[31m\]'
color_info='\[\e[35m\]'

function __ps1_hook {
    local exit_code=$?
    local venv_info
    local git_info
    local color_sign="$color_ok"

    if (( exit_code != 0 )); then
        color_sign="$color_fail"
    fi

    if [[ -n $PIXI_ENVIRONMENT_NAME ]]; then
        venv_info="$PIXI_ENVIRONMENT_NAME"
    elif [[ -n $VIRTUAL_ENV ]]; then
        venv_info="$(basename "$VIRTUAL_ENV")"
    fi

    if declare -F __git_ps1 &> /dev/null; then
        git_info="$(__git_ps1 "%s")"
    fi

    printf '\e]0;%s@%s: %s\a' "${USER:-root}" "${HOSTNAME%%.*}" "${PWD/#${HOME}/\~}"
    PS1="${color_pwd}\w${color_reset}"
    [[ -n $venv_info ]] && PS1+=" ${color_info}(${venv_info})${color_reset}"
    [[ -n $git_info ]] && PS1+=" ${color_info}(${git_info})${color_reset}"
    PS1+=" ${color_sign}\$${color_reset} "
}

PROMPT_COMMAND="__ps1_hook; ${PROMPT_COMMAND}"
