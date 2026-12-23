#!/bin/bash
# Makes the macOS login screen use the same monitor rotation as your account.
#
#   bash fix-login-rotation.sh           apply the fix (asks for your password)
#   bash fix-login-rotation.sh --check   show what would change, change nothing
#   bash fix-login-rotation.sh --undo    restore the most recent backup
#
# Unofficial workaround. Only layouts whose rotation differs are edited.

SYS="${SYS_PLIST:-/Library/Preferences/com.apple.windowserver.displays.plist}"
USR="${USR_PLIST:-$(ls -t "$HOME"/Library/Preferences/ByHost/com.apple.windowserver.displays.*.plist 2>/dev/null | head -1)}"
PB="${PLISTBUDDY:-/usr/libexec/PlistBuddy}"
BACKUPS="$HOME/login-rotation-backups"
MODE="${1:-apply}"

die() { echo "Stopped: $*" >&2; exit 1; }
get() { "$PB" -c "Print $2" "$1" 2>/dev/null; }

install_file() {
  sudo cp "$1" "$SYS" || die "could not write $SYS"
  sudo killall cfprefsd 2>/dev/null
  cmp -s "$1" "$SYS" || die "the file did not save correctly. Run with --undo."
}

# IDs of the monitors in layout $2 of file $1, one per line
uuids() {
  local j=0 u
  while u=$(get "$1" ":DisplaySets:Configs:$2:DisplayConfig:$j:UUID"); do
    echo "$u"; j=$((j + 1))
  done
}

# Position of monitor $3 in layout $2 of file $1
index_of() {
  uuids "$1" "$2" | grep -n -x -F "$3" | head -1 | cut -d: -f1 | awk '{print $1 - 1}'
}

case "$MODE" in apply|--check|--undo) ;; *) die "unknown option $MODE" ;; esac
[ "$(id -u)" -ne 0 ] || [ -n "$SYS_PLIST" ] || die "run this without sudo. It asks for your password itself."
[ -f "$SYS" ] || die "no login screen layout file found."

if [ "$MODE" = "--undo" ]; then
  last=$(ls "$BACKUPS"/displays-*.plist 2>/dev/null | tail -1)
  [ -n "$last" ] || die "no backup found in $BACKUPS"
  install_file "$last"
  echo "Restored $last"
  echo "Now choose Restart from the Apple menu. Don't use Log Out."
  exit 0
fi

[ -n "$USR" ] && [ -f "$USR" ] || die "no layout file found for your account."

TMP=$(mktemp -d) || die "could not make a temporary folder."
trap 'rm -rf "$TMP"' EXIT
NEW="$TMP/new.plist"
cp "$SYS" "$NEW" && chmod u+w "$NEW" || die "could not read the login screen file."

changed=0; skipped=0; matched=0; s=0
while get "$SYS" ":DisplaySets:Configs:$s:DisplayConfig:0:UUID" >/dev/null; do
  want=$(uuids "$SYS" "$s" | sort)

  # Find your account's layout for exactly the same monitors
  u=0; found=""
  while get "$USR" ":DisplaySets:Configs:$u:DisplayConfig:0:UUID" >/dev/null; do
    if [ "$(uuids "$USR" "$u" | sort)" = "$want" ]; then found=$u; break; fi
    u=$((u + 1))
  done

  if [ -n "$found" ]; then
    matched=$((matched + 1)); differs=0; sizes_ok=1; edits=""
    for id in $want; do
      a=":DisplaySets:Configs:$s:DisplayConfig:$(index_of "$SYS" "$s" "$id")"
      b=":DisplaySets:Configs:$found:DisplayConfig:$(index_of "$USR" "$found" "$id")"
      for key in Rotation CurrentInfo:OriginX CurrentInfo:OriginY; do
        old=$(get "$SYS" "$a:$key") && new=$(get "$USR" "$b:$key") || die "unexpected file format. Nothing was changed."
        if [ "$old" != "$new" ]; then
          [ "$key" = Rotation ] && differs=1
          edits="$edits$a:$key|$old|$new|$id
"
        fi
      done
      for key in Wide High Scale; do
        [ "$(get "$SYS" "$a:CurrentInfo:$key")" = "$(get "$USR" "$b:CurrentInfo:$key")" ] || sizes_ok=0
      done
    done

    if [ "$differs" = 1 ] && [ "$sizes_ok" = 0 ]; then
      skipped=$((skipped + 1))
      echo "Layout $s: rotation differs, but so does a resolution. Left alone."
      echo "$want" | sed 's/-.*//; s/^/    monitor /'
    elif [ "$differs" = 1 ]; then
      changed=$((changed + 1))
      echo "Layout $s: rotation differs."
      while IFS='|' read -r path old new id; do
        [ -n "$path" ] || continue
        echo "    monitor ${id%%-*} ${path##*:}: ${old%.*} -> ${new%.*}"
        "$PB" -c "Set $path $new" "$NEW" >/dev/null || die "edit failed. Nothing was changed."
        [ "$(get "$NEW" "$path")" = "$new" ] || die "edit did not take. Nothing was changed."
      done <<LIST
$edits
LIST
    fi
  fi
  s=$((s + 1))
done

[ "$s" -gt 0 ] || die "unexpected file format. Nothing was changed."
echo "Checked $s login screen layouts; $matched also exist in your account."

if [ "$changed" = 0 ]; then
  [ "$skipped" = 0 ] && echo "Rotation already matches. Nothing to do." || echo "Nothing was changed."
  exit 0
fi
if [ "$MODE" = "--check" ]; then
  echo "Check only: nothing was changed."
  exit 0
fi

plutil -lint "$NEW" >/dev/null || die "the edited file is not valid. Nothing was changed."
mkdir -p "$BACKUPS" && BK="$BACKUPS/displays-$(date +%Y%m%d-%H%M%S).plist" && cp "$SYS" "$BK" && cmp -s "$SYS" "$BK" || die "backup failed. Nothing was changed."
install_file "$NEW"
echo
echo "Done. Backup: $BK"
echo "Now choose Restart from the Apple menu. Don't use Log Out for this first one."
