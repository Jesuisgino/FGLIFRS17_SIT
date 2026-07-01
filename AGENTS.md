# AGENTS.md

## Cursor Cloud specific instructions

### Repository state

This repository (`FGLIFRS17_SIT`) is currently an **empty bootstrap/scaffold workspace**. It contains no application code, no dependency manifests (no `package.json`, `requirements.txt`, `go.mod`, etc.), no test suite, and no build system.

Tracked files:
- `README.md` — short project description (Cursor workspace for IFRS17 work).
- `.gitignore` — standard OS/secret/log ignores.
- `finish-setup.ps1` — a **Windows-only, interactive PowerShell** helper for GitHub SSH-key registration and pushing the repo to GitHub. It is not an application and cannot run in the Linux Cloud VM (it hardcodes Windows paths like `C:\Program Files\Git\usr\bin\ssh.exe`, prompts for interactive input, and pushes to GitHub). Do not attempt to execute it during automated setup.

### What this means for setup / testing

- There is **nothing to install, build, run, lint, or test** yet. The update script is intentionally a no-op.
- Once real application code is added, update this section with the actual dev commands (install, run, lint, test) and add an appropriate update script.
