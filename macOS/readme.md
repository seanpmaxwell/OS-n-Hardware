# This file is for smaller one-line commands


## Sleep stuff

#### Default (display will turn off)
- `caffeinate -i`

#### Suspend sleep for 5 hours (t is seconds)
- `caffeinate -i -t 18000`

#### Turn off the display without sleeping
- `pmset displaysleepnow`


## File/Folder stuff

#### Delete all files in a directory by glob search
- `find /path/to/folder -type f -name "*.json" -delete`

### Give ownership of a folder to another user
- `sudo chown -R "$(id -un)" "<path/to/folder>"`
