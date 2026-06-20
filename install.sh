#!/usr/bin/env bash
# Install these skills into the current container's Claude Code config.
#
# Run this once per container (after `git clone`). Re-run after `git pull`
# to pick up new skills.
#
# Usage:
#   ./install.sh                         # symlink skills; registry uses hostname
#   ./install.sh --ssh-host ecTasks      # set the Windows SSH alias for shortcuts
#   ./install.sh --folder ecTasks        # set the desktop folder name for shortcuts
#   ./install.sh --copy                  # copy skills instead of symlinking
#   ./install.sh --no-shortcuts          # skip the desktop-shortcut registry setup
#
# Symlinking (default) means `git pull` in this repo updates skills everywhere
# automatically. Use --copy if you'd rather have independent copies.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$REPO_DIR/skills"
DEST="$HOME/.claude/skills"
REG="$HOME/.claude/desktop-shortcuts.json"

mode="symlink"
ssh_host="$(hostname)"
folder="$(hostname)"
do_shortcuts=true

while [ $# -gt 0 ]; do
  case "$1" in
    --copy)         mode="copy"; shift ;;
    --no-shortcuts) do_shortcuts=false; shift ;;
    --ssh-host)     ssh_host="$2"; shift 2 ;;
    --folder)       folder="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

mkdir -p "$DEST"

echo "Installing skills into $DEST ($mode)..."
for dir in "$SRC"/*/; do
  name="$(basename "$dir")"
  target="$DEST/$name"
  rm -rf "$target"
  if [ "$mode" = "symlink" ]; then
    ln -s "${dir%/}" "$target"
  else
    cp -r "$dir" "$target"
  fi
  echo "  + $name"
done

if [ "$do_shortcuts" = true ]; then
  if [ -f "$REG" ]; then
    echo "Desktop-shortcut registry already exists at $REG (leaving it untouched)."
  else
    echo "Creating desktop-shortcut registry at $REG"
    echo "  sshHost=$ssh_host  folderName=$folder"
    cat > "$REG" <<JSON
{
  "sshHost": "$ssh_host",
  "folderName": "$folder",
  "codeExe": "%LOCALAPPDATA%\\\\Programs\\\\Microsoft VS Code\\\\Code.exe",
  "projects": {}
}
JSON
  fi
fi

echo ""
echo "Done. Restart your Claude Code session in this container to load the skills."
echo "Add a project shortcut from inside any project dir with:  /desktop-shortcut"
