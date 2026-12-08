# This file is for smaller one line scripts

### Prevent sleeping (similar to caffeinate in macOS):

```sh
systemd-inhibit --what=idle --who="Keep Awake" --why="Prevent idle sleep" sleep infinity
```
