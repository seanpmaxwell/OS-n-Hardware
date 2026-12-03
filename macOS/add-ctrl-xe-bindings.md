## Add the `ctrl + x` + `ctrl + e` bindings to zsh for better multi-line commands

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
