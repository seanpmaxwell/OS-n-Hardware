## Smaller commands

- Delete all files in a directory by glob search: `find /path/to/folder -type f -name "*.json" -delete`


## Change ownership of a folder from a non-admin account but with the credentials of an admin account. 

```sh
TARGET_USER="$(whoami)"; su - <admin_user> -c "sudo chmod -R +a '$TARGET_USER allow read,write,append,execute,delete,list,search,add_file,add_subdirectory,delete_child,readattr,writeattr,readextattr,writeextattr,readsecurity,file_inherit,directory_inherit' '<path/to/folder>'"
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
