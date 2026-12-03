### This sets `zed` as the default text editor for all major well-known text file extensions. 

- You must have `duti` installed
- You must run this as an `admin`

```sh
#!/bin/bash

EXTENSIONS="js jsx mjs cjs ts tsx mts cts css scss vue svelte php
c h cpp hpp rs go zig swift m java kt scala cs
py rb pl lua r dart ex exs erl hs clj sql sh bash zsh
txt md markdown log csv tsv json yaml yml toml xml ini conf cfg env"

DUTI=$(command -v duti || ls /opt/homebrew/bin/duti /usr/local/bin/duti 2>/dev/null | head -n 1)
if [ -z "$DUTI" ]; then echo "duti not found"; exit 1; fi

# Prompts for your admin password
sudo -v || exit 1
cd /

# Regular accounts have a UID of 501 or higher
for user in $(dscl . -list /Users UniqueID | awk '$2 >= 501 && $1 != "nobody" && $1 !~ /^_/ {print $1}'); do
  uid=$(id -u "$user")
  echo "== $user =="

  # Use the user's login session if they have one
  if sudo launchctl print "gui/$uid" >/dev/null 2>&1; then
    run=(sudo launchctl asuser "$uid" sudo -u "$user" -H)
  else
    run=(sudo -u "$user" -H)
  fi

  applied=0
  skipped=0
  for item in $EXTENSIONS public.plain-text; do
    case "$item" in
      public.*) target="$item" ;;
      *)        target=".$item" ;;
    esac

    if output=$("${run[@]}" "$DUTI" -s dev.zed.Zed "$target" all 2>&1); then
      applied=$((applied + 1))
    elif [[ "$output" == *"dyn."*"error -50"* ]]; then
      skipped=$((skipped + 1))   # type not recognized by macOS
    else
      echo "  $target: $output"
    fi
  done

  echo "  applied: $applied, skipped as unrecognized: $skipped"
done
```
