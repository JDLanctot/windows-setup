function Initialize-ShellConfiguration {
    [CmdletBinding()]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)][string]$SourceDir,
        [Parameter(Mandatory)][string]$TargetDir
    )
    $ErrorActionPreference = 'Stop'
    $shell = Join-Path $env:LOCALAPPDATA 'uv\shell'
    if (!(Test-Path -LiteralPath "$shell\Scripts\python.exe")) {
        if (Test-Path -LiteralPath $shell) { throw "Incomplete uv environment at $shell" }
        uv venv --managed-python --python 3.12 --seed $shell | Out-Host
        if ($LASTEXITCODE -or !(Test-Path -LiteralPath "$shell\Scripts\python.exe")) {
            throw 'Failed to create the default uv environment'
        }
    }

    # Manage a single include. Keep unrelated host customizations and back up
    # the previous file before retiring the standard conda init region.
    $profilePath = Join-Path $TargetDir 'profile.ps1'
    $source = Join-Path $SourceDir 'all-hosts.ps1'
    $include = ". (Join-Path `$PSScriptRoot 'dotfiles-all-hosts.ps1')"
    $original = if (Test-Path -LiteralPath $profilePath) { [IO.File]::ReadAllText($profilePath) } else { '' }
    $updated = $original -replace '(?ms)^#region conda initialize[ \t]*\r?\n# !! Contents within this block are managed by .conda init. !!.*?^#endregion[ \t]*(\r?\n|$)', ''
    if ($updated.Trim() -eq [IO.File]::ReadAllText($source).Trim()) { $updated = '' }
    if ($include -notin ($updated -split '\r?\n')) {
        $updated = $updated.TrimEnd() + [Environment]::NewLine + $include + [Environment]::NewLine
    }
    Copy-Item -LiteralPath $source -Destination (Join-Path $TargetDir 'dotfiles-all-hosts.ps1') -Force
    if ($updated -cne $original) {
        if ($original) {
            Copy-Item -LiteralPath $profilePath -Destination "$profilePath.$([guid]::NewGuid()).bak"
        }
        [IO.File]::WriteAllText($profilePath, $updated)
    }
    # Only seed an unconfigured Windows Terminal. Preserve existing JSONC and profiles.
    $terminal = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState'
    $settings = Join-Path (Split-Path $SourceDir) 'windowsTerminal\settings.json'
    if ((Test-Path -LiteralPath $terminal -PathType Container) -and
        (Test-Path -LiteralPath $settings) -and !(Test-Path -LiteralPath "$terminal\settings.json")) {
        Copy-Item -LiteralPath $settings -Destination $terminal
    }
    foreach ($name in 'Measure-Startup.ps1', 'New-ResearchEnv.ps1', 'Set-ManualDiscord.ps1', 'Repair-SignIn.ps1') {
        $tool = Join-Path $SourceDir $name
        if (Test-Path -LiteralPath $tool) { Copy-Item -LiteralPath $tool -Destination $TargetDir -Force }
    }
}
