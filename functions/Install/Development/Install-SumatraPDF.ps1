function Get-SumatraPDFExecutablePath {
    [CmdletBinding()]
    param()

    $knownPaths = @(
        "$env:ProgramFiles\SumatraPDF\SumatraPDF.exe",
        "$env:LocalAppData\SumatraPDF\SumatraPDF.exe"
    )

    foreach ($path in $knownPaths) {
        if (Test-Path $path) {
            return $path
        }
    }

    return (Get-Command SumatraPDF.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source)
}

function Install-SumatraPDF {
    [CmdletBinding()]
    param()

    try {
        $exe = Get-SumatraPDFExecutablePath
        if (-not $exe) {
            Invoke-ChocolateyInstall -InstallArgs @('sumatrapdf', '--yes', '--no-progress')
            $exe = Get-SumatraPDFExecutablePath
        }
        if (-not $exe) { return $false }

        # VimTeX and TexLab launch the viewer by executable name.
        if (-not (Get-Command SumatraPDF.exe -CommandType Application -ErrorAction SilentlyContinue)) {
            $null = Add-PathEntry -PathEntry (Split-Path $exe -Parent) -Scope 'User'
            RefreshPath
        }
        return $null -ne (Get-Command SumatraPDF.exe -CommandType Application -ErrorAction SilentlyContinue)
    }
    catch {
        if ($_.Exception.Data.Contains('InstallerRestart')) { throw }
        Write-ColorOutput "Failed to install SumatraPDF: $_" 'Error'
        return $false
    }
}
