#!/usr/bin/env bash
# Register a project and emit a Windows PowerShell script that (re)creates
# every registered project as a VS Code Remote-SSH shortcut inside a desktop
# folder named after the LXC.
#
# Usage:
#   gen.sh                          # register $PWD under its folder name, emit script
#   gen.sh <name> <absolute-path>   # register a specific name/path, emit script
#   gen.sh --emit-only              # don't register anything, just emit the script
#
# Registry lives at $REGISTRY (default ~/.claude/desktop-shortcuts.json).
set -euo pipefail

REGISTRY="${REGISTRY:-$HOME/.claude/desktop-shortcuts.json}"

if [ ! -f "$REGISTRY" ]; then
  echo "ERROR: registry not found at $REGISTRY" >&2
  echo "Create it first (see the desktop-shortcut SKILL.md)." >&2
  exit 1
fi

case "${1:-}" in
  --emit-only)
    : # nothing to register
    ;;
  "")
    name="$(basename "$PWD")"; path="$PWD"
    tmp="$(mktemp)"
    jq --arg n "$name" --arg p "$path" '.projects[$n] = $p' "$REGISTRY" > "$tmp"
    mv "$tmp" "$REGISTRY"
    echo "Registered '$name' -> $path" >&2
    ;;
  *)
    name="$1"; path="${2:-$PWD}"
    tmp="$(mktemp)"
    jq --arg n "$name" --arg p "$path" '.projects[$n] = $p' "$REGISTRY" > "$tmp"
    mv "$tmp" "$REGISTRY"
    echo "Registered '$name' -> $path" >&2
    ;;
esac

# Emit the PowerShell script from the registry (Python handles all quoting).
python3 - "$REGISTRY" <<'PY'
import json, sys

reg = json.load(open(sys.argv[1]))
ssh   = reg["sshHost"]
folder= reg["folderName"]
code  = reg["codeExe"]
projs = reg.get("projects", {})

lines = "\n".join(f'    "{n}" = "{p}"' for n, p in projs.items())

print(f'''# ============================================================
#  Desktop shortcuts for LXC "{folder}" (alias: {ssh})
#  Auto-generated - run this in PowerShell on your WINDOWS machine.
#  Re-running it safely recreates every shortcut.
# ============================================================
$SshHost = "{ssh}"
$CodeExe = "{code}"

$Projects = @{{
{lines}
}}

$Desktop  = [Environment]::GetFolderPath("Desktop")
$Folder   = Join-Path $Desktop "{folder}"
New-Item -ItemType Directory -Force -Path $Folder | Out-Null
$WShell   = New-Object -ComObject WScript.Shell
$resolved = [Environment]::ExpandEnvironmentVariables($CodeExe)

if (-not (Test-Path $resolved)) {{
    Write-Warning "VS Code not found at $resolved - edit the CodeExe path at the top of this script."
}}

foreach ($name in $Projects.Keys) {{
    $path = $Projects[$name]
    $lnk  = $WShell.CreateShortcut((Join-Path $Folder "$name.lnk"))
    $lnk.TargetPath   = $resolved
    $lnk.Arguments    = "--remote ssh-remote+$SshHost `"$path`""
    $lnk.IconLocation = $resolved
    $lnk.Description   = "Open $name on $SshHost in VS Code"
    $lnk.Save()
    Write-Host "  shortcut: $name -> $path"
}}

Write-Host "`nDone. $($Projects.Count) shortcuts in: $Folder" -ForegroundColor Green''')
PY
