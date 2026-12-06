# This file is for smaller one-line commands


## Sleep stuff

#### caffeinate
- Default (display will turn off): `caffeinate -i`
- Suspend sleep for 5 hours (t is seconds): `caffeinate -i -t 18000`

#### Turn off the display without sleeping
- `pmset displaysleepnow`


## File/Folder stuff

#### Delete all files in a directory by glob search
- `find /path/to/folder -type f -name "*.json" -delete`

### Give ownership of a folder to another user
- Assuming a normal user (part of the `staff` group): `sudo chown -R "<user_name:staff>" "<path/to/folder>"`
- Quick if it's for the current user: `sudo chmod -R 755 ~/Nextcloud`
