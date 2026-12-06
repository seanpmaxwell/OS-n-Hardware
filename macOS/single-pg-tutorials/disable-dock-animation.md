If you want truly instant show/hide, you can use a Terminal command to disable the animation:

```bash
defaults write com.apple.dock autohide-time-modifier -int 0
killall Dock
```

To restore the default animation:

bash

```bash
defaults delete com.apple.dock autohide-time-modifier
killall Dock
```

This makes the Dock appear much more instantly when you move your cursor to the screen edge.
The standard Mac shortcut for hiding or showing the Dock is Option + Command (⌘) + D
