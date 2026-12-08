# Setup git on your local machine using ssh to authenticate

1. Install these dependencies if you don't have them yet. `apt` skips any that are already installed and up to date, and may upgrade ones that are out of date.

```sh
sudo apt update && sudo apt install -y git curl jq openssh-client
```

2. **Use a script to set your credentials and generate an ssh key:**

Copy **`setup-git.sh`** below in your local directory:

```sh
#!/usr/bin/env bash
# Usage: ./setup-git.sh <github username> ["Your Name"]
set -euo pipefail

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 GITHUB_USERNAME [\"YOUR NAME\"]" >&2
    exit 1
fi

# Fail early if required tools are missing
missing=()
for cmd in git curl jq ssh-keygen; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
done
if [ "${#missing[@]}" -gt 0 ]; then
    echo "Error: missing required tools: ${missing[*]}" >&2
    exit 1
fi

# Look up the public profile to build the noreply address
PROFILE="$(curl -fsSL "https://api.github.com/users/$1")"
ID="$(jq -r .id <<<"$PROFILE")"
LOGIN="$(jq -r .login <<<"$PROFILE")"
NAME="${2:-$(jq -r '.name // .login' <<<"$PROFILE")}"
EMAIL="${ID}+${LOGIN}@users.noreply.github.com"

echo "Configuring git as: $NAME <$EMAIL>"

git config --global color.ui true
git config --global user.name "$NAME"
git config --global user.email "$EMAIL"

# Empty passphrase, ~/.ssh/id_rsa; skip if a key already exists
mkdir -p ~/.ssh
chmod 700 ~/.ssh
if [ -f ~/.ssh/id_rsa ]; then
    echo "~/.ssh/id_rsa already exists; not overwriting it." >&2
else
    ssh-keygen -t rsa -b 4096 -C "$EMAIL" -f ~/.ssh/id_rsa -N ""
fi

echo
echo "Public key created (copy this to GitHub):"
```

- Run it with: `bash ./setup-git.sh <github username>`
 - Follow the prompts: don't enter a passphrase unless you want to use it every time you run git push.
- To override the name from your GitHub profile, use `./setup-git.sh <github username> "Your Name"`.

3. Add the public key to Github

- The script creates an ssh key; print the key's contents with: `cat ~/.ssh/id_rsa.pub`
- Go to `https://github.com/settings/keys`
- Click on the "New SSH key" button in the top right
- Paste the output from the `cat` command into the key text area.
- Run `ssh -T git@github.com`. Type yes at the prompt.
- If if worked you should see:
    - `Hi excid3! You've successfully authenticated, but GitHub does not provide shell access.`

4. Now you should be able to clone a repo with:
- `git clone git@github.com:<your_username>/<repo_name>`
