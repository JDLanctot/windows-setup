function Get-SumatraPDFExecutablePath {
    [CmdletBinding()]
    [OutputType([string])]
    param()

    $knownPaths = @(
        "$env:ProgramFiles\SumatraPDF\SumatraPDF.exe",
        "$env:LocalAppData\SumatraPDF\SumatraPDF.exe"
    )

    foreach ($path in $knownPaths) {
        if (Test-Path -LiteralPath $path -PathType Leaf) {
            return $path
        }
    }

    return (Get-Command -Name SumatraPDF.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source)
}

function Install-SumatraPDF {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        $exe = Get-SumatraPDFExecutablePath
        if (-not $exe) {
            Invoke-ChocolateyInstall -InstallArgs @('sumatrapdf', '--yes', '--no-progress')
            $exe = Get-SumatraPDFExecutablePath
        }
        if (-not $exe) { return $false }

        # VimTeX and TexLab launch the viewer by executable name.
        if (-not (Get-Command -Name SumatraPDF.exe -CommandType Application -ErrorAction SilentlyContinue)) {
            $null = Add-PathEntry -PathEntry (Split-Path $exe -Parent) -Scope 'User'
            RefreshPath
        }
        return $null -ne (Get-Command -Name SumatraPDF.exe -CommandType Application -ErrorAction SilentlyContinue)
    }
    catch {
        if ($_.Exception.Data.Contains('InstallerRestart')) { throw }
        Write-ColorOutput "Failed to install SumatraPDF: $_" 'Error'
        return $false
    }
}
