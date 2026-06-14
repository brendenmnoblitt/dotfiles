#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST_FILE="$REPO_DIR/dotfiles.manifest"
VSCODE_EXTENSIONS_FILE="$REPO_DIR/vscode/extensions.txt"
APT_PACKAGES_FILE="$REPO_DIR/packages/apt-packages.txt"

if [[ ! -f "$MANIFEST_FILE" ]]; then
  echo "Manifest file not found: $MANIFEST_FILE"
  exit 1
fi

trim() {
  local value="$1"

  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"

  printf '%s\n' "$value"
}

expand_path() {
  local path="$1"

  if [[ "$path" == "~/"* ]]; then
    path="${HOME}/${path#"~/"}"
  elif [[ "$path" == "~" ]]; then
    path="$HOME"
  fi

  printf '%s\n' "$path"
}

copy_file() {
  local src="$1"
  local dest="$2"

  src="$(expand_path "$src")"
  dest="$REPO_DIR/$dest"

  if [[ ! -f "$src" ]]; then
    echo "Skipped missing file: $src"
    return
  fi

  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"

  echo "Copied $src -> $dest"
}

sync_manifest_entry() {
  local line="$1"
  local src
  local dest

  line="$(trim "$line")"

  [[ -z "$line" || "$line" == \#* ]] && return

  if [[ "$line" != *"->"* ]]; then
    echo "Invalid manifest line, expected 'source -> destination': $line"
    return
  fi

  src="$(trim "${line%%->*}")"
  dest="$(trim "${line#*->}")"

  copy_file "$src" "$dest"
}

sync_manifest() {
  local line

  while IFS= read -r line || [[ -n "$line" ]]; do
    sync_manifest_entry "$line"
  done < "$MANIFEST_FILE"
}

export_command_output() {
  local label="$1"
  local command_name="$2"
  local output_file="$3"
  local temp_file
  shift 3

  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "Skipped $label: '$command_name' command not found"
    return
  fi

  mkdir -p "$(dirname "$output_file")"
  temp_file="$(mktemp)"

  if "$@" > "$temp_file"; then
    mv "$temp_file" "$output_file"
    echo "Exported $label -> $output_file"
  else
    rm -f "$temp_file"
    echo "Skipped $label: '$command_name' command failed"
  fi
}

main() {
  echo "Syncing dotfiles into: $REPO_DIR"
  echo "Using manifest: $MANIFEST_FILE"
  echo

  sync_manifest

  echo

  export_command_output "VS Code extensions" "code" "$VSCODE_EXTENSIONS_FILE" code --list-extensions
  export_command_output "apt package list" "apt-mark" "$APT_PACKAGES_FILE" apt-mark showmanual

  echo
  echo "Done. Review with:"
  echo "  git status"
  echo "  git diff"
}

main "$@"
