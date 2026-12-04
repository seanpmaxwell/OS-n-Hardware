## Optional: Apply layouts from a script

Rectangle Pro's triggers can miss. For example, a monitor may wake after the layout fires, or a display may come back under a new ID. A small script gives you a one-keypress backup, and it picks the right layout for you.

Rectangle Pro registers a URL scheme, so a layout can be applied from the command line:

```bash
open "rectangle-pro://execute-layout?name=Desk"
```

The name must match the layout name exactly, including capitalization.

### Create the script

Replace `U3821DW` with part of your main external monitor's name, as macOS lists it. To find it, run:

```bash
system_profiler SPDisplaysDataType | grep -iE "dell|lg|samsung|display"
```

Then create the script. This one is named `adjust-layout`:

```bash
mkdir -p ~/bin && cat > ~/bin/adjust-layout <<'EOF'
#!/bin/bash
# Apply the right Rectangle Pro layout for the displays that are connected.
sleep 3   # let macOS finish settling the displays
if system_profiler SPDisplaysDataType | grep -q "U3821DW"; then
  open "rectangle-pro://execute-layout?name=Desk"
else
  open "rectangle-pro://execute-layout?name=Laptop"
fi
EOF
chmod +x ~/bin/adjust-layout
```

It checks for the monitor by **name** instead of counting screens. A count changes with the lid state, since the built-in display isn't listed when the lid is closed.

### Run it by name

macOS doesn't put `~/bin` on your PATH by default. Add it once:

```bash
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

Check with `which adjust-layout`. It should print `/Users/<you>/bin/adjust-layout`.

### Test it

1. With everything connected, drag a few windows out of place and run `adjust-layout`. They should snap back to `Desk`.
2. Unplug the externals and run it again. The windows should go to `Laptop`.

### Run it from a hotkey

Hotkey tools don't use your shell's PATH, so give them the **full path** to the script:

1. Open **Shortcuts** and create a new shortcut.
2. Add the **Run Shell Script** action and enter `/Users/<you>/bin/adjust-layout`.
3. In the shortcut's details, add a keyboard shortcut.

Raycast and Alfred work the same way: point a script command at the full path.

> **Tip:** Keep the script as a manual backup next to the built-in triggers. It doesn't replace them.

### Script troubleshooting

| Problem | Try this |
|---|---|
| `command not found` | `~/bin` isn't on your PATH; add it as above, or run `~/bin/adjust-layout` |
| Nothing happens | Check the layout name matches exactly, and that Rectangle Pro is running |
| Always applies `Laptop` | The monitor name in the script doesn't match; re-run the `system_profiler` command |
| Windows land in the wrong place just after a monitor wakes | Wait a few seconds and run it again, or raise the `sleep` value |
