# Share a folder with all administrators on a Mac
 
This guide creates a folder that every account in the built-in macOS Administrators group (`admin` in Terminal) can read and edit. New files and subfolders inherit that access.
 
## Before you start
 
- Sign in to the account that will own the folder. It must be an administrator to use `sudo`.
- Have a second administrator account available for testing.
- Keep the same Terminal window open for all setup steps.
- Replace `SharedFolder` with your folder name, and `OTHERADMIN` with the other account's short username. Running `whoami` while signed in to an account shows its short username.
 
## Set up the folder
 
### 1. Create the folder
 
This also works with an existing folder. Avoid Desktop, Documents and Downloads, which have extra restrictions.
 
```bash
FOLDER="$HOME/SharedFolder"
mkdir -p "$FOLDER"
chmod 700 "$FOLDER"
```
 
`chmod 700` limits the folder's standard permissions to its owner.
 
### 2. Apply the folder rules
 
```bash
sudo find "$FOLDER" -type d -exec chmod +a "group:admin allow list,add_file,search,delete,add_subdirectory,delete_child,readattr,writeattr,readextattr,writeextattr,readsecurity,file_inherit,directory_inherit" {} +
```
 
### 3. Apply the file rules
 
This covers files already in the folder.
 
```bash
sudo find "$FOLDER" -type f -exec chmod +a "group:admin allow read,write,delete,append,readattr,writeattr,readextattr,writeextattr,readsecurity" {} +
```
 
### 4. Test access
 
```bash
ls -lde "$FOLDER"
sudo -u OTHERADMIN touch "$FOLDER/test.txt"
ls -le "$FOLDER/test.txt"
rm "$FOLDER/test.txt"
```
 
The new file should show an inherited `group:admin` entry. If `touch` reports "Permission denied", let administrators pass through your home folder, then repeat the test:
 
```bash
chmod +a "group:admin allow search" "$HOME"
```
 
## Open it from another administrator account
 
1. Sign in to the other account.
2. In Finder, press **⇧⌘G**.
3. Enter `/Users/OWNER/SharedFolder`, replacing `OWNER` with the owner's short username.
4. Drag the folder into the Finder sidebar for quick access.
 
## Good to know
 
- Finder shows the `admin` privilege as **Custom**. Leave it unchanged, as editing it in Finder may rewrite the rules.
- Items moved into the folder, or copied with their original permissions, may not inherit access. If one is blocked, repeat steps 1–3.
 
## Stop sharing
 
This removes **all** access list entries on the folder and its contents, including any added for other purposes. Set `FOLDER` as in step 1 first.
 
```bash
sudo chmod -R -N "$FOLDER"
```
 
If you added the home folder rule while testing, and no other shared folder needs it, remove it:
 
```bash
chmod -a "group:admin allow search" "$HOME"
```
 
