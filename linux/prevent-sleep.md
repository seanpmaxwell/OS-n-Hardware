### Stop linux from entering sleep mode until ctrl + c is typed

Single command: 
```sh
exec systemd-inhibit --what=idle --who="Keep Awake" --why="Prevent idle sleep" sleep infinity
```

Make it permanent:
```sh
mkdir -p ~/.local/bin
cat > ~/.local/bin/keepawake <<'EOF'
#!/bin/sh
exec systemd-inhibit --what=idle --who="Keep Awake" --why="Prevent idle sleep" sleep infinity
EOF
chmod +x ~/.local/bin/keepawake
```

Then:
```sh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```
