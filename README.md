# Dotfiles

My personal dotfiles backup! 🚀

## Sync

Run the sync script from this directory:

```bash
chmod +x sync-dotfiles.sh
./sync-dotfiles.sh
```

The script copies each file listed in `dotfiles.manifest` into this repo. Existing
repo files are overwritten with the current version from your home directory.

It also exports, when available:

- VS Code extensions to `vscode/extensions.txt`
- manually installed apt packages to `packages/apt-packages.txt`

Optional exports are only replaced after a successful command, so a failed export
will not wipe a previous file.

## Manifest Format

Add files to `dotfiles.manifest` using:

```text
source -> destination-inside-this-repo
```

Examples:

```text
~/.zshrc -> zsh/.zshrc
~/.gitconfig -> git/.gitconfig
~/.vscode-server/data/Machine/settings.json -> vscode/settings.wsl.json
```

Blank lines and lines starting with `#` are ignored.

## Review Changes

After syncing, review what changed before committing:

```bash
git status
git diff
```
