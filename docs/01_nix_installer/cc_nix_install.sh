#!/bin/sh
# Installs Nix (multi-user) on a CMN Mac. Meant to be pasted into a Mosyle Custom Command.
# Documentation: docs/01_nix_installer/index.md in github.com/cmn-community-code/cmn-installer
#
# Safe to run again: when Nix is already installed, it changes nothing and exits 0.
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

if [ -x "$NIX" ]; then
  log "ok: Nix is already installed ($("$NIX" --version))"
  exit 0
fi

# A previous failed install leaves these backups behind, and the Nix installer then refuses to run.
# Cleaning that up by hand is safer than guessing here, so stop with a clear message instead.
for rc in /etc/bashrc /etc/zshrc /etc/bash.bashrc; do
  if [ -e "$rc.backup-before-nix" ]; then
    fail "found $rc.backup-before-nix from an earlier failed install, contact Max"
  fi
done

# Mosyle runs scripts as root, sometimes without HOME, and the Nix installer needs it.
export HOME="${HOME:-/var/root}"

log "installing Nix, this takes a few minutes"
if /usr/bin/curl --proto '=https' --tlsv1.2 -sSfL https://nixos.org/nix/install \
  | /bin/sh -s -- --daemon --yes >> "$LOG" 2>&1 && [ -x "$NIX" ]; then
  log "ok: installed $("$NIX" --version)"
  exit 0
fi

fail "the Nix installer did not finish"
