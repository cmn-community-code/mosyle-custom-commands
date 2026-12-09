#!/bin/sh
# Installs Nix (multi-user) on a CMN Mac, plus devenv and git for every user. Meant to be pasted into
# a Mosyle Custom Command.
# Documentation: docs/01_nix_installer/index.md in github.com/cmn-community-code/cmn-installer
#
# Safe to run again: when Nix, devenv and git are already installed, it changes nothing and exits 0.
# Details of every run end up in /Library/Logs/cmn-nix-install.log on the Mac.

LOG=/Library/Logs/cmn-nix-install.log
NIX=/nix/var/nix/profiles/default/bin/nix

# Mosyle shows the script output in "View Results", so every outcome starts with one short line
# there, and the same line goes to the log on the Mac.
log() {
  echo "$(/bin/date -u) $*" >> "$LOG"
  echo "$*"
}

# On failure the log follows the summary line, so the IT admin can read what went wrong in
# "View Results" without needing access to the Mac.
fail() {
  log "fail: $*"
  echo "--- $LOG ---"
  /bin/cat "$LOG"
  exit 1
}

# Mosyle runs scripts as root, sometimes without HOME, and both the Nix installer and nix need it.
export HOME="${HOME:-/var/root}"

if [ -x "$NIX" ]; then
  log "Nix is already installed"
else
  # A previous failed install leaves these backups behind, and the Nix installer then refuses to
  # run. Cleaning that up by hand is safer than guessing here, so stop with a clear message instead.
  for rc in /etc/bashrc /etc/zshrc /etc/bash.bashrc; do
    if [ -e "$rc.backup-before-nix" ]; then
      fail "found $rc.backup-before-nix from an earlier failed install, contact max@definedonce.com"
    fi
  done

  log "installing Nix, this takes a few minutes"
  if ! /usr/bin/curl --proto '=https' --tlsv1.2 -sSfL https://nixos.org/nix/install \
    | /bin/sh -s -- --daemon --yes >> "$LOG" 2>&1 || [ ! -x "$NIX" ]; then
    fail "the Nix installer did not finish"
  fi
fi

# This shell started before Nix existed, so it lacks the settings (such as where the HTTPS
# certificates are) that new terminal windows get.
# shellcheck source=/dev/null
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh

# The default profile is on the PATH of every user on the Mac, so devenv and git work without
# administrator rights and without anyone signing in first. The git that comes with macOS only works
# after installing Apple's developer tools, which also needs an administrator. Adding packages that
# are already there changes nothing, so this also completes a Mac that got Nix before this step
# existed.
log "adding devenv and git"
if ! "$NIX" --extra-experimental-features 'nix-command flakes' profile add \
  --profile /nix/var/nix/profiles/default nixpkgs#devenv nixpkgs#git >> "$LOG" 2>&1; then
  fail "adding devenv and git to Nix did not work"
fi

log "ok: $("$NIX" --version), devenv and git are installed"
