---
name: desktop-shortcut
description: Register the current (or a named) project as a VS Code Remote-SSH desktop shortcut on the user's Windows machine, grouped in a desktop folder named after this LXC. Use when starting a new project, when the user wants a desktop shortcut/genvej to a project, or asks to add/update/list project shortcuts.
disable-model-invocation: true
---

# Desktop Shortcut

Give the user a double-clickable desktop icon that opens VS Code Remote-SSH
straight into a project folder on this LXC. All icons live in one desktop
folder named after the LXC.

**Important constraint:** this skill runs *on the LXC*, but the shortcuts must
be created *on the user's Windows machine*. So this skill cannot create the
shortcut itself — it maintains a registry here and **emits a PowerShell script
the user pastes into PowerShell on Windows**. Re-running that script safely
recreates every registered shortcut.

## Registry

State lives in `~/.claude/desktop-shortcuts.json`:

```json
{
  "sshHost": "Websites",
  "folderName": "Websites",
  "codeExe": "%LOCALAPPDATA%\\Programs\\Microsoft VS Code\\Code.exe",
  "projects": { "bgc": "/var/www/sites/bgc" }
}
```

- `sshHost` — the alias in the user's Windows `~/.ssh/config` for this LXC.
- `folderName` — name of the desktop folder the shortcuts go in.
- `codeExe` — path to `Code.exe` on Windows (env vars allowed).
- `projects` — map of shortcut name → absolute path on this LXC.

If the registry is missing, create it from the template above, asking the user
for `sshHost` if it isn't obvious.

## Process

1. **Decide what to register.** Default: the current working directory, using
   its folder basename as the shortcut name. If the user named a project or
   path, use that. Confirm the name/path with the user if it's ambiguous.

2. **Run the generator** to update the registry and produce the script:

   ```bash
   bash ~/.claude/skills/desktop-shortcut/scripts/gen.sh [<name> <abs-path>]
   ```

   - No args → registers `$PWD`.
   - `--emit-only` → regenerate the script without adding anything (use for
     "list" or "regenerate all").

3. **Show the user the emitted PowerShell** in a copyable code block, and tell
   them: paste it into PowerShell **on their Windows machine** and run it. The
   shortcuts appear in a desktop folder named after the LXC.

4. The script is cumulative — it always recreates *all* registered projects, so
   one run keeps the whole folder in sync.

## Notes

- Removing a project: delete its key from the registry, then re-emit with
  `--emit-only` and have the user re-run (it won't delete the stale `.lnk`, so
  tell them to remove that icon manually).
- Passwordless SSH (key without passphrase) makes the shortcut open with zero
  prompts. If login asks for a password, suggest setting up a no-pass SSH key.
