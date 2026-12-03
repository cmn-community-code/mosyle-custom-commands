#!/bin/sh
# Installs the CMN InDesign plugin for the signed-in user. Meant to be pasted into a Mosyle Custom
# Command. IN PROGRESS: not yet tested on a Mac.
# Documentation: docs/02_indesign_plugin_installer/index.md in
# github.com/cmn-community-code/cmn-installer
#
# To roll out a new plugin version, change VERSION to the number of a release on
# https://github.com/cmn-community-code/cmn-indesign-plugin/releases and paste the script again.
VERSION=0.1.0

# Safe to run again: when this version is already installed, it changes nothing and exits 0.
# Details of every run end up in /Library/Logs/cmn-indesign-plugin-install.log on the Mac.

# TODO: this only works while the plugin repository is public. A private repository needs a token.
# TODO: verify a checksum or signature of the download once the release pipeline publishes one.
URL="https://github.com/cmn-community-code/cmn-indesign-plugin/releases/download/v$VERSION/cmn-production-$VERSION.ccx"
NAME=CMN
LOG=/Library/Logs/cmn-indesign-plugin-install.log
UPIA="/Library/Application Support/Adobe/Adobe Desktop Common/RemoteComponents/UPI/UnifiedPluginInstallerAgent/UnifiedPluginInstallerAgent.app/Contents/MacOS/UnifiedPluginInstallerAgent"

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

# UXP plugins are installed per user and Adobe's installer refuses to run as root, so the plugin goes
# to whoever is signed in. At the login window the console user is root, so there's nobody to
# install for yet; the next sign-in tries again.
USR=$(/usr/bin/stat -f %Su /dev/console)
if [ -z "$USR" ] || [ "$USR" = root ]; then
  log "skip: nobody is signed in"
  exit 0
fi

if [ ! -x "$UPIA" ]; then
  fail "Adobe's plugin installer is missing, is Creative Cloud installed?"
fi

as_user() {
  /bin/launchctl asuser "$(/usr/bin/id -u "$USR")" /usr/bin/sudo -H -u "$USR" "$@"
}

LIST=$(as_user "$UPIA" --list all 2>&1)
case "$LIST" in
  *"status = -641"*)
    log "skip: $USR is not signed in to Creative Cloud"
    exit 0
    ;;
esac

# A line of `--list all` looks like `Enabled   CMN   0.1.0`: the name sits between the status and the
# version, and may itself contain spaces.
HAVE=$(echo "$LIST" | /usr/bin/awk -v name="$NAME" '{ v = $NF; $1 = ""; $NF = ""; gsub(/^ +| +$/, ""); if ($0 == name) { print v; exit } }')
if [ "$HAVE" = "$VERSION" ]; then
  log "ok: $NAME $VERSION is already installed for $USR"
  exit 0
fi

TMP=$(/usr/bin/mktemp -d /tmp/cmn-indesign-plugin.XXXXXX)
trap '/bin/rm -rf "$TMP"' EXIT
# The user has to be able to read the file, because the install runs as them.
/bin/chmod 755 "$TMP"
CCX="$TMP/cmn-$VERSION.ccx"

if ! /usr/bin/curl --proto '=https' --tlsv1.2 -sSfL "$URL" -o "$CCX" >> "$LOG" 2>&1; then
  fail "could not download $URL"
fi
/bin/chmod 644 "$CCX"

# Adobe's installer doesn't always set a failing exit code, so its printed status counts as well.
OUT=$(as_user "$UPIA" --install "$CCX" 2>&1)
RC=$?
echo "$OUT" >> "$LOG"
case "$OUT" in
  *"status = -"*) RC=1 ;;
esac
if [ "$RC" -ne 0 ]; then
  fail "installing $NAME $VERSION for $USR did not work"
fi

log "ok: installed $NAME ${HAVE:-none} -> $VERSION for $USR, restart InDesign to use it"
