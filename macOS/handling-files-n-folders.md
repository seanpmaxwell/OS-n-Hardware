## Smaller commands

- Delete all files in a directory by glob search: `find /path/to/folder -type f -name "*.json" -delete`


## Change ownership of a folder from a non-admin account but with the credentials of an admin account. 

```sh
TARGET_USER="$(whoami)"; su - <admin_user> -c "sudo chmod -R +a '$TARGET_USER allow read,write,append,execute,delete,list,search,add_file,add_subdirectory,delete_child,readattr,writeattr,readextattr,writeextattr,readsecurity,file_inherit,directory_inherit' '<path/to/folder>'"
```

## Give Read+Write permissions for a folder to all users of a group

```bash
bash <<'END_OF_SCRIPT'
# Give a group read and write access to an existing folder you own.
# Run on a Mac as the folder's owner. No sudo or admin rights needed.
# Paste this whole block into Terminal, or run: bash share-folder.sh

# --- Settings ---------------------------------------------------------------
GROUP_TO_SHARE_WITH="my-group"
FOLDER="/Users/$(whoami)/path/of/folder/to/share"
# ----------------------------------------------------------------------------

set -euo pipefail

OWNERHOME="/Users/$(whoami)"
DIR_RIGHTS="list,add_file,search,delete,add_subdirectory,delete_child,readattr,writeattr,readextattr,writeextattr,readsecurity,file_inherit,directory_inherit"
FILE_RIGHTS="read,write,delete,append,readattr,writeattr,readextattr,writeextattr,readsecurity"

# Grant access to existing folders and files; new items inherit it
find "$FOLDER" -type d -user "$(whoami)" -exec chmod +a "group:$GROUP_TO_SHARE_WITH allow $DIR_RIGHTS" {} +
find "$FOLDER" -type f -user "$(whoami)" -exec chmod +a "group:$GROUP_TO_SHARE_WITH allow $FILE_RIGHTS" {} +

# Let the group pass through each parent folder inside your home folder
parent="$(dirname "$FOLDER")"
while [[ "$parent/" == "$OWNERHOME/"* ]]; do
  chmod +a "group:$GROUP_TO_SHARE_WITH allow search" "$parent"
  parent="$(dirname "$parent")"
done

# Show the result, and list anything skipped because someone else owns it
ls -lde "$FOLDER"
echo "Skipped (owned by another user):"
find "$FOLDER" ! -user "$(whoami)" -print

echo "Done: rules for $GROUP_TO_SHARE_WITH added to your items in $FOLDER"
END_OF_SCRIPT
```

#### To check it worked
```bash
# Test: the user creates, writes, reads and deletes a file
TESTFILE="$FOLDER/.share-test-$$"
sudo -u "$USER_TO_SHARE_WITH" sh -c 'echo hello > "$1" && cat "$1" && rm "$1"' sh "$TESTFILE"

echo "Done: $USER_TO_SHARE_WITH can read and write $FOLDER"
```

## Delete all non-image files from a directory
```sh
find /path/to/dir -type f -exec sh -c '
  for f do
    case $(file -b --mime-type "$f") in
      image/*|video/*) ;;
      *) printf "%s\n" "$f" ;;
    esac
  done' sh {} +

# Delete empty directories afterwards too
find /path/to/dir -mindepth 1 -type d -empty -delete
```
