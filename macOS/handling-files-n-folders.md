
### Change ownership of a folder from a non-admin account but with the credentials of an admin account. 

```sh
TARGET_USER="$(whoami)"; su - <admin_user> -c "sudo chmod -R +a '$TARGET_USER allow read,write,append,execute,delete,list,search,add_file,add_subdirectory,delete_child,readattr,writeattr,readextattr,writeextattr,readsecurity,file_inherit,directory_inherit' '<path/to/folder>'"
```

### Give Read+Write permissions for a folder to all users of a group

```bash
# --- Settings ---------------------------------------------------------------
USER_TO_SHARE_WITH="alice"
FOLDER="/Users/$(whoami)/SharedFolder"
# ----------------------------------------------------------------------------

set -euo pipefail

OWNERHOME="/Users/$(whoami)"
DIR_RIGHTS="list,add_file,search,delete,add_subdirectory,delete_child,readattr,writeattr,readextattr,writeextattr,readsecurity,file_inherit,directory_inherit"
FILE_RIGHTS="read,write,delete,append,readattr,writeattr,readextattr,writeextattr,readsecurity"

# Grant access to existing folders and files; new items inherit it
sudo find "$FOLDER" -type d -exec chmod +a "user:$USER_TO_SHARE_WITH allow $DIR_RIGHTS" {} +
sudo find "$FOLDER" -type f -exec chmod +a "user:$USER_TO_SHARE_WITH allow $FILE_RIGHTS" {} +

# Let the user pass through each parent folder inside your home folder
parent="$(dirname "$FOLDER")"
while [[ "$parent/" == "$OWNERHOME/"* ]]; do
  chmod +a "user:$USER_TO_SHARE_WITH allow search" "$parent"
  parent="$(dirname "$parent")"
done
```

#### To check it worked
```bash
# Test: the user creates, writes, reads and deletes a file
TESTFILE="$FOLDER/.share-test-$$"
sudo -u "$USER_TO_SHARE_WITH" sh -c 'echo hello > "$1" && cat "$1" && rm "$1"' sh "$TESTFILE"

echo "Done: $USER_TO_SHARE_WITH can read and write $FOLDER"
```
