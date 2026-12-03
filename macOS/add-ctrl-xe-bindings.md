# Add the `ctrl + x` + `ctrl + e` bindings to zsh for better multi-line commands

## Below does it for one user with `nano`

- Open the file `~/.zshrc` or create it: `nano ~/.zshrc`
- Note the first comment about "homebrew"

- Add the following lines:
```txt
# Custom Path export for homebrew where "brewadmin" is a shared homebrew account
export PATH="/opt/homebrew/bin:$PATH"
alias brew='sudo -H -u brewadmin /opt/homebrew/bin/brew'

# Use nano for Ctrl+X Ctrl+E and other programs that open an editor.
export VISUAL=nano
export EDITOR=nano

# Open the current command in $VISUAL with Ctrl+X Ctrl+E,
# then put the cursor at the end of the command.
autoload -Uz edit-command-line
zle -N edit-command-line
edit-command-line-end() {
  zle edit-command-line
  CURSOR=${#BUFFER}
}
zle -N edit-command-line-end
bindkey '^X^E' edit-command-line-end
```

- Update the terminal session: `source ~/.zshrc`

## Below does it for all users with `zed`

```sh
#!/bin/bash
set -e
SHARED=/usr/local/etc/zed-shell.zsh
LINE="[[ -r $SHARED ]] && source $SHARED"

sudo mkdir -p /usr/local/etc /usr/local/bin
sudo ln -sf /Applications/Zed.app/Contents/MacOS/cli /usr/local/bin/zed

sudo tee "$SHARED" > /dev/null <<'EOF'
# Custom Path export for homebrew where "brewadmin" is a shared homebrew account
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
alias brew='sudo -H -u brewadmin /opt/homebrew/bin/brew'

# Use Zed for Ctrl+X Ctrl+E and other programs that open an editor.
# Fall back to nano over SSH, where a Zed window wouldn't be visible.
if [[ -n "$SSH_CONNECTION" ]]; then
  export VISUAL=nano
else
  export VISUAL="/usr/local/bin/zed --wait"
fi
export EDITOR="$VISUAL"

# Open the current command in $VISUAL with Ctrl+X Ctrl+E,
# then put the cursor at the end of the command.
autoload -Uz edit-command-line
zle -N edit-command-line
edit-command-line-end() {
  zle edit-command-line
  CURSOR=${#BUFFER}
}
zle -N edit-command-line-end
bindkey '^X^E' edit-command-line-end
EOF
sudo chmod 644 "$SHARED"

# Load it for all users (only add the line once)
if ! grep -qF "$SHARED" /etc/zshrc; then
  sudo cp /etc/zshrc /etc/zshrc.backup-before-zed
  echo "$LINE" | sudo tee -a /etc/zshrc > /dev/null
fi

echo "Done. Open a new Terminal window."
```
