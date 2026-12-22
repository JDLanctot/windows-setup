# Windows Setup Module

An automated setup tool for Windows development environments. This module streamlines the installation of development tools, utilities, and configurations to get you up and running quickly.

The default `irm` flow is tailored to the Windows subset required by `dotfiles`:

- `Chocolatey`
- `Git`
- `Starship`
- `Neovim`
- `Eza`
- `Zoxide`
- `Fzf` + `PSFzf`
- `ag`
- `bat`
- `Claude CLI` (`claude`)
- `OpenCode CLI` (`opencode`)
- RTK (`rtk`), GitHub CLI (`gh`), jq and uv
- Dotfiles bootstrap (PowerShell profile + related config paths)

## Quick Start

Run the following command in PowerShell to install with the standard profile:

```powershell
irm https://raw.githubusercontent.com/JDLanctot/windows-setup/main/bootstrap.ps1 | iex
```

`bootstrap.ps1` now runs `install.ps1` with the default `Standard` profile (non-interactive unless you explicitly pass `-Interactive` when running `install.ps1` yourself).

Choose a different profile from the one-liner flow:

```powershell
$env:WINDOWS_SETUP_PROFILE = 'Full'
irm https://raw.githubusercontent.com/JDLanctot/windows-setup/main/bootstrap.ps1 | iex
```

You can also run `bootstrap.ps1` directly and pass `-InstallationType`.

Standard, Full and DataScience use uv. Run `uv venv` in a project to create `.venv` and activate it with `.\.venv\Scripts\Activate.ps1`. The installed PowerShell profile also provides `ca` to create or activate a project environment and `caz <project>` to jump to a project with zoxide and activate its `.venv`. Use `ca name` for a named environment and `uvenvs` to list them.
Conda remains available explicitly through `Install-Conda`.

Current dotfiles provide both PowerShell profiles. Setup backs up changed
profiles, preserves unrelated all-hosts customizations and creates a seeded
uv Python 3.12 fallback under `%LOCALAPPDATA%\uv\shell`. It seeds Windows
Terminal settings only if absent and scopes Git tuning to `~/Research/`.
Use `balanced` to limit workers for one command or `topcpu 5` to sample load.
The profile directory also receives Measure-Startup.ps1, New-ResearchEnv.ps1,
Set-ManualDiscord.ps1 and Repair-SignIn.ps1. The last two are explicit
maintenance actions. Setup never edits Winlogon or stops Discord.

It also includes the optional webdev/cloud stack from dotfiles:

- `ruff` (installed via `uv tool install ruff`)
- `aws` CLI (Chocolatey `awscli`)
- `biome` (`npm -g @biomejs/biome`)
- `sst` (`npm -g sst`)

Optional desktop extras in `Full` include:

- `GlazeWM`
- `Flow Launcher` (Chocolatey `flow-launcher`) plus bundled theme copy to `%APPDATA%\FlowLauncher\Themes\rosepine.xaml`
- `Zen Browser` (default browser install target in this setup)

Standard, Full and DataScience install Tectonic and SumatraPDF directly. In Neovim, open a TeX document and use `<leader>lb` for a single VimTeX build or `<leader>lV` to open the PDF at the current source line. Setup makes both executables available on PATH. Minimal omits these tools. Custom offers each separately.

WebDevelopment and JuliaDevelopment also receive both tools through the existing VS Code LaTeX setup:

- installs `Tectonic` into `C:\Program Files\Tectonic` using the official PowerShell drop script and adds it to user `PATH` if needed
- installs `SumatraPDF` via Chocolatey
- installs the `James-Yu.latex-workshop` VS Code extension
- configures VS Code user settings to build with `tectonic` and view PDFs in `SumatraPDF`
- configures Sumatra inverse search back into VS Code

Firefox installer support is still present (`Install-Firefox`) but Firefox is no longer included in default profile groups.

## Restarting during setup

If an installer reports a required restart, setup pauses. Save your work, restart Windows, then run the bootstrap again in an elevated PowerShell 7 window using the profile shown in the summary. Setup rechecks installed components and continues with the remaining work. For Custom, select the same components again.

## Testing

From PowerShell 7 with Pester 5 installed, run `Invoke-Pester ./tests -Output Detailed`. The suite uses a temporary module copy, a local bootstrap archive and simulated package managers. It exercises profile selection, component ordering, failure reporting, CLI verification, state reload and file copying without applying a setup profile to the host.

The five installer suites cover Cleanup, Environment, Git, Profile and Setup.
Contracts.Tests.ps1 checks function signatures. Run `pwsh -NoProfile -File ./check.ps1`
with PSScriptAnalyzer 1.23.0 to compare diagnostics to analyzer-baseline.txt.
