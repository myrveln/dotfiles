#!/usr/bin/env bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUN_LOCK_DIR="${TMPDIR:-/tmp}/brew-sh.lock"

# Prevent concurrent runs, which can collide on Homebrew lock files.
if ! mkdir "${RUN_LOCK_DIR}" 2>/dev/null; then
    echo "Another brew.sh run is already in progress. Wait for it to finish and try again." >&2
    exit 1
fi

trap 'rmdir "${RUN_LOCK_DIR}" >/dev/null 2>&1 || true' EXIT

ensure_homebrew() {
    if command -v brew >/dev/null 2>&1; then
        return 0
    fi

    echo "Homebrew not found. Installing..."

    if ! command -v curl >/dev/null 2>&1; then
        echo "Error: curl is required to install Homebrew." >&2
        return 1
    fi

    # Official installer (interactive as needed).
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    # Make `brew` available in the current shell.
    if [[ -x "/opt/homebrew/bin/brew" ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x "/usr/local/bin/brew" ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi

    command -v brew >/dev/null 2>&1
}

ensure_homebrew

# Make sure we’re using the latest Homebrew.
brew update

# Display any warnings from `brew doctor` (skip non-prefixed coreutils & duplicate tap formulae)
doctor_checks=()
while IFS= read -r check; do
    case "${check}" in
        check_for_non_prefixed_coreutils|check_for_duplicate_formulae)
            continue
            ;;
    esac
    doctor_checks+=("${check}")
done < <(brew doctor --list-checks)
if ! brew doctor "${doctor_checks[@]}"; then
    echo "Warning: brew doctor reported issues; continuing with package upgrades." >&2
fi

# Upgrade any already-installed formulae.
brew upgrade --formula --yes
brew upgrade --cask --yes

# Save Homebrew’s installed location.
BREW_PREFIX=$(brew --prefix)

# Trust the taps we need (this must be done before bundle)
if brew trust --help >/dev/null 2>&1; then
    while read -r tap; do
        brew trust --tap "${tap}"
    done < <(grep -oE '^tap "[^"]+"' "${SCRIPT_DIR}/Brewfile" | sed -E 's/^tap "(.+)"$/\1/')
else
    export HOMEBREW_NO_REQUIRE_TAP_TRUST="1"
fi

# Install packages/casks/taps from Brewfile without re-running extension upgrades every time.
brew bundle --no-upgrade --file "${SCRIPT_DIR}/Brewfile"

# Switch to using brew-installed bash as default shell
if ! fgrep -q "${BREW_PREFIX}/bin/bash" /etc/shells; then
    echo "${BREW_PREFIX}/bin/bash" | sudo tee -a /etc/shells
    chsh -s "${BREW_PREFIX}/bin/bash"
fi

# Remove outdated versions from the cellar.
brew cleanup
