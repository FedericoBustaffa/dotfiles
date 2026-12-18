#!/usr/bin/env bash
# Sync the dotfiles and the Neovim config, each in its own Git repository.
set -euo pipefail

mode=${1:-sync}
case "$mode" in login|logout|sync) ;; *) echo 'Usage: dotsync.sh [login|logout|sync]' >&2; exit 2 ;; esac

export GIT_TERMINAL_PROMPT=0
export GIT_SSH_COMMAND=${GIT_SSH_COMMAND:-'ssh -o BatchMode=yes -o ConnectTimeout=8 -o ServerAliveInterval=5 -o ServerAliveCountMax=2'}

sync_repo() {
    local name=$1 dir=$2
    cd "$dir"

    # Serialize session hooks and manual runs. Never publish from another branch.
    exec 9>"$(git rev-parse --git-path dotsync.lock)"
    flock -w 5 9
    if [[ $(git branch --show-current) != master ]]; then
        echo "Skipping $name sync: expected the master branch." >&2
        return 0
    fi

    if [[ $mode != login ]]; then
        # Include tracked modifications and deletions, but never auto-add new files.
        git add -u
        if ! git diff --cached --quiet; then
            git commit -m "Sync $name from ${HOSTNAME:-desktop}"
        fi
    fi

    if [[ $mode != logout ]]; then
        git fetch origin
        if [[ -n $(git status --porcelain --untracked-files=no) ]]; then
            echo "Fetched $name; skipping fast-forward because tracked files have local edits."
            return 0
        fi
        git merge --ff-only origin/master
    fi

    if [[ $mode != login ]]; then
        git push origin HEAD:refs/heads/master
    fi
}

# Run both at once to fit the service's time limit. Background subshells also
# keep `set -e` active, so one repository can fail without stopping the other.
nvim_dir=${NVIM_CONFIG_DIR:-$HOME/nvim-config}
status=0
sync_repo dotfiles "${DOTFILES_DIR:-$HOME/dotfiles}" &
dotfiles_pid=$!
nvim_pid=
if [[ -e $nvim_dir/.git ]]; then
    sync_repo nvim-config "$nvim_dir" &
    nvim_pid=$!
else
    echo "Skipping nvim-config sync: $nvim_dir is not a Git checkout." >&2
fi

wait "$dotfiles_pid" || { echo 'dotfiles sync failed.' >&2; status=1; }
if [[ -n $nvim_pid ]]; then
    wait "$nvim_pid" || { echo 'nvim-config sync failed.' >&2; status=1; }
fi
exit "$status"
