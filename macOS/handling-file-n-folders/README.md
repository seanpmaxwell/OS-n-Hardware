# Smaller Commands

> This is file is for bash commands that only need one line

### Delete all files in a directory by glob search
- `find /path/to/folder -type f -name "*.json" -delete`

### Give ownership of a folder to another user
- `sudo chown -R "$(id -un)" "<path/to/folder>"`
