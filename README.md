# claude-skills

My Claude Code skills, vendored so every LXC/container gets the same set.

Based on [Matt Pocock's engineering skills](https://github.com/mattpocock/skills)
plus a few `productivity` skills they depend on, and a custom `desktop-shortcut`
skill for VS Code Remote-SSH desktop icons.

## Install on a container

```bash
git clone <this-repo-url> ~/claude-skills
cd ~/claude-skills
./install.sh --ssh-host <windows-ssh-alias> --folder <name>
```

`--ssh-host` is the alias in your Windows `~/.ssh/config` for *this* container
(e.g. `Websites`, `ecTasks`). `--folder` is the desktop folder the shortcuts go
in. Both default to the container's hostname if omitted.

Then restart your Claude Code session in the container so it loads the skills.

## Update everywhere

`install.sh` symlinks skills from this repo into `~/.claude/skills/`, so:

```bash
cd ~/claude-skills && git pull
```

picks up new/changed skills with no reinstall. (Use `./install.sh --copy` if you
prefer independent copies instead of symlinks.)

## What's included

- **Engineering flow** — ask-matt, grill-with-docs, to-prd, to-issues, implement,
  triage, prototype, improve-codebase-architecture, setup-matt-pocock-skills
- **Model-invoked** — diagnosing-bugs, tdd, domain-modeling, codebase-design,
  resolving-merge-conflicts
- **Productivity deps** — grilling, grill-me, handoff
- **desktop-shortcut** — register a project and emit a Windows PowerShell script
  that creates VS Code Remote-SSH desktop icons, grouped per container.

## Per-container config

`desktop-shortcut` keeps its state in `~/.claude/desktop-shortcuts.json` on each
container (its own `sshHost`, `folderName`, and project list). `install.sh`
creates it if missing and never overwrites an existing one.
