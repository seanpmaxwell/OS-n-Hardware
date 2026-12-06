#!/bin/bash
# Deletes the sp-mbl and spdev-mbl macOS accounts and their home folders.
# Usage: sudo bash delete-extra-users.sh

USERS=("user1" "user2")

if [[ "$(uname)" != "Darwin" ]]; then
  echo "This script only runs on macOS." >&2
  exit 1
fi

if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo: sudo bash $0" >&2
  exit 1
fi

found=()
for u in "${USERS[@]}"; do
  if ! id "$u" >/dev/null 2>&1; then
    echo "$u: no such account, skipping."
    continue
  fi
  if [[ "$u" == "$SUDO_USER" || "$u" == "$(stat -f %Su /dev/console)" ]]; then
    echo "$u: this is the account you're using. Aborting." >&2
    exit 1
  fi
  if launchctl print "gui/$(id -u "$u")" >/dev/null 2>&1; then
    echo "$u: still logged in. Log it out (or restart the Mac), then rerun." >&2
    exit 1
  fi
  found+=("$u")
done

if [[ ${#found[@]} -eq 0 ]]; then
  echo "Nothing to delete."
  exit 0
fi

echo
echo "These accounts AND their home folders will be permanently deleted:"
for u in "${found[@]}"; do
  home=$(dscl . -read "/Users/$u" NFSHomeDirectory | awk '{print $2}')
  echo "  $u  ($home)"
done
read -r -p "Type 'delete' to continue: " answer
if [[ "$answer" != "delete" ]]; then
  echo "Cancelled."
  exit 0
fi

status=0
for u in "${found[@]}"; do
  home=$(dscl . -read "/Users/$u" NFSHomeDirectory | awk '{print $2}')
  echo
  echo "Deleting $u..."
  sysadminctl -deleteUser "$u"

  # Check the result directly rather than relying on the exit code
  if dscl . -read "/Users/$u" >/dev/null 2>&1; then
    echo "FAILED: account $u still exists." >&2
    status=1
  else
    echo "Account $u removed."
    if [[ -d "$home" ]]; then
      echo "WARNING: home folder $home is still there." >&2
      status=1
    fi
  fi
done

exit $status
