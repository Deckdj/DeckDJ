#!/bin/bash
# DeckDJ installer for Steam Deck (SteamOS, Desktop Mode). No sudo needed.
#
# Install or update to the latest release:
#   curl -fsSL https://raw.githubusercontent.com/Deckdj/DeckDJ/main/install.sh | bash
# Remove the program, keep settings and the analysis cache:
#   curl -fsSL https://raw.githubusercontent.com/Deckdj/DeckDJ/main/install.sh | bash -s -- --remove
# Remove everything (asks to type "yes"):
#   curl -fsSL https://raw.githubusercontent.com/Deckdj/DeckDJ/main/install.sh | bash -s -- --purge
# Install an AppImage you downloaded yourself:
#   bash install.sh DeckDJ-*-x86_64.AppImage      (several files — the newest)
#
# Files: ~/Applications/DeckDJ.AppImage, the icon and the menu entry
# (Multimedia) in ~/.local/share. Settings: ~/.config/DeckDJ. Analysis cache:
# ~/.local/share/DeckDJ. Recordings (~/Music/DeckDJ Recordings) are never
# deleted: they are your music.

set -euo pipefail

REPO="Deckdj/DeckDJ"
API="${DECKDJ_API:-https://api.github.com/repos/$REPO/releases/latest}"
ONE_LINE="curl -fsSL https://raw.githubusercontent.com/$REPO/main/install.sh | bash"

APP_DIR="$HOME/Applications"
APP="$APP_DIR/DeckDJ.AppImage"
DESKTOP_DIR="$HOME/.local/share/applications"
DESKTOP="$DESKTOP_DIR/deckdj.desktop"
ICON_DIR="$HOME/.local/share/icons/hicolor/256x256/apps"
ICON="$ICON_DIR/deckdj.png"
CONFIG="$HOME/.config/DeckDJ"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}/DeckDJ"
RECORDINGS="$HOME/Music/DeckDJ Recordings"
TMP=""                                       # temporary folder, removed on exit
trap 'rm -rf "${TMP:-}"' EXIT

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

# Rebuild the menu so the entry appears or disappears at once
refresh_menu() {
  if command -v update-desktop-database > /dev/null; then
    update-desktop-database "$DESKTOP_DIR" > /dev/null 2>&1 || true
  fi
  for K in kbuildsycoca6 kbuildsycoca5; do
    if command -v "$K" > /dev/null; then
      "$K" > /dev/null 2>&1 || true
      break
    fi
  done
}

remove() {
  echo "== Removing DeckDJ"
  rm -f "$APP" "$DESKTOP" "$ICON"
  refresh_menu
  echo "  removed: program, menu entry, icon"
  echo "  kept: settings ($CONFIG), analysis cache ($DATA)"
  echo "  full removal: $ONE_LINE -s -- --purge"
}

purge() {
  echo "== Removing DeckDJ completely"
  if pgrep -x DeckDJ > /dev/null; then
    fail "DeckDJ is running. Close it and run again"
  fi
  local FOUND=0 P ANSWER
  for P in "$APP" "$DESKTOP" "$ICON" "$CONFIG" "$DATA"; do
    if [ -e "$P" ]; then
      echo "  $(du -sh "$P" | cut -f1)	$P"
      FOUND=1
    fi
  done
  if [ "$FOUND" = "0" ]; then
    echo "  nothing to remove"
    return
  fi
  echo
  echo "Settings, set history and the analysis of all tracks (BPM, waveforms,"
  echo "cue points, hot cues, grid edits) will be lost."
  # From the keyboard: with "curl ... | bash" the normal input is this script
  read -r -p "Type yes to delete: " ANSWER < /dev/tty || ANSWER=""
  if [ "$ANSWER" != "yes" ]; then
    echo "Cancelled, nothing deleted."
    return
  fi
  rm -rf "$APP" "$DESKTOP" "$ICON" "$CONFIG" "$DATA"
  refresh_menu
  echo "  removed."
  if [ -d "$RECORDINGS" ]; then
    echo "  kept: recordings in $RECORDINGS (delete by hand if not needed)"
  fi
}

# Latest release from GitHub: sets NAME, URL, DIGEST ('' if GitHub gives none)
latest_release() {
  local JSON INFO
  JSON="$(curl -fsSL -H "Accept: application/vnd.github+json" "$API")" \
    || fail "cannot get the release information from GitHub. Check the internet connection"
  INFO="$(printf '%s' "$JSON" | python3 -c '
import json, re, sys
for a in json.load(sys.stdin).get("assets", []):
    if re.fullmatch(r"DeckDJ-[0-9][0-9.]*-x86_64\.AppImage", a.get("name", "")):
        print(a["name"], a["browser_download_url"], (a.get("digest") or "").removeprefix("sha256:"))
        break
')" || fail "cannot read the release information from GitHub"
  [ -n "$INFO" ] || fail "the latest release has no DeckDJ AppImage"
  read -r NAME URL DIGEST <<< "$INFO"
}

install_app() {
  local SRC="${1:-}"
  echo "== Installing DeckDJ"
  TMP="$(mktemp -d)"

  if [ -z "$SRC" ]; then
    command -v curl > /dev/null || fail "no curl"
    command -v python3 > /dev/null || fail "no python3"
    latest_release
    echo "  latest release: $NAME"
    SRC="$TMP/$NAME"
    curl -fL --progress-bar -o "$SRC" "$URL" || fail "download failed: $URL"
    if [ -n "$DIGEST" ]; then
      [ "$(sha256sum "$SRC" | cut -d' ' -f1)" = "$DIGEST" ] \
        || fail "the downloaded file is damaged (checksum mismatch). Run again"
      echo "  checksum: ok"
    fi
  else
    [ -f "$SRC" ] || fail "no file: $SRC"
    echo "  from: $SRC"
  fi
  [ "$(head -c 4 "$SRC" | od -An -c | tr -d ' ')" = "177ELF" ] || fail "not an AppImage: $SRC"

  mkdir -p "$APP_DIR" "$DESKTOP_DIR" "$ICON_DIR"
  # Copy beside, then replace in one step: safe even if DeckDJ is running
  cp "$SRC" "$APP.new"
  chmod +x "$APP.new"
  mv -f "$APP.new" "$APP"
  echo "  program: $APP"

  # Icon from inside the AppImage
  ( cd "$TMP" && "$APP" --appimage-extract deckdj.png > /dev/null 2>&1 ) || true
  if [ -f "$TMP/squashfs-root/deckdj.png" ]; then
    cp "$TMP/squashfs-root/deckdj.png" "$ICON"
  fi

  # Menu entry
  cat > "$DESKTOP" << DESKTOP_EOF
[Desktop Entry]
Type=Application
Name=DeckDJ
Comment=DJ mixer for Steam Deck
Exec="$APP"
Icon=$ICON
Categories=AudioVideo;Audio;
Terminal=false
StartupWMClass=DeckDJ
DESKTOP_EOF
  chmod +x "$DESKTOP"
  refresh_menu
  echo "  menu entry: Multimedia → DeckDJ"
  echo
  echo "Done. Start DeckDJ from the application menu (Multimedia)."
  echo "Update later: run the same command again."
}

# Several files given (DeckDJ-*-x86_64.AppImage matched more than one
# download) — the newest version
newest_arg() {
  [ "$#" -gt 0 ] || return 0
  printf '%s\n' "$@" | sort -V | tail -1
}

main() {
  if [ "$(id -u)" = "0" ]; then
    fail "do not run with sudo: DeckDJ installs for your user only"
  fi
  if [ -n "${CONTAINER_ID:-}" ] || [ -f /run/.containerenv ]; then
    fail "this is a container. Run in a normal Konsole window"
  fi
  case "${1:-}" in
    --remove) remove ;;
    --purge) purge ;;
    -*) fail "unknown option: $1 (use --remove or --purge)" ;;
    *) install_app "$(newest_arg "$@")" ;;
  esac
}

# Everything above only defines functions: a script cut off while
# downloading does nothing
main "$@"
