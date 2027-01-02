# findany - fuzzy find files/processes and act on them
# Sourced from ~/.bashrc via ~/.bashrc.d. Never use `exit` or `set -e` here:
# this runs inside your interactive shell, so they would kill it.

findany() {
    local usage="Usage: findany [OPTION] [QUERY]

Options:
  -o, --open    fuzzy find a file and open it in hx
  -c, --copy    fuzzy find a file and copy its path to the clipboard
  -p, --proc    fuzzy find a running process
  -d, --dir     fuzzy find a file and cd to its containing directory
  -h, --help    show this help"

    if ! command -v fzf >/dev/null 2>&1; then
        echo "findany: fzf is not installed" >&2
        return 1
    fi

    if [[ $# -eq 0 ]]; then
        echo "$usage" >&2
        return 1
    fi

    local opt="$1"
    shift
    local query="$*"
    local selected

    case "$opt" in
        -o|--open)
            selected=$(fzf -q "$query") || return
            hx "$selected"
            ;;
        -c|--copy)
            selected=$(fzf -q "$query") || return
            printf '%s' "$selected" | wl-copy
            echo "Copied: $selected"
            ;;
        -p|--proc)
            ps -eo user,pid,stat,command | fzf --exact --ignore-case --header-lines=1 -q "$query"
            ;;
        -d|--dir)
            selected=$(fzf -q "$query") || return
            cd "$(dirname "$selected")" || return
            ;;
        -h|--help)
            echo "$usage"
            ;;
        *)
            echo "findany: unknown option '$opt'" >&2
            echo "$usage" >&2
            return 1
            ;;
    esac
}

complete -W "-o --open -c --copy -p --proc -d --dir -h --help" findany
