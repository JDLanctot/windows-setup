function Install-Tectonic {
    [CmdletBinding()]
    param()

    try {
        if (Get-Command tectonic.exe -CommandType Application -ErrorAction SilentlyContinue) { return $true }
        $tectonicDir = Join-Path $env:ProgramFiles 'Tectonic'
        $tectonicExe = Join-Path $tectonicDir 'tectonic.exe'

        if (-not (Test-Path -LiteralPath $tectonicDir)) {
            New-Item -ItemType Directory -Path $tectonicDir -Force | Out-Null
        }

        if (-not (Test-Path -LiteralPath $tectonicExe -PathType Leaf)) {
            Write-ColorOutput 'Installing Tectonic...' 'Status'
            Push-Location $tectonicDir
            try {
                [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
                Invoke-Expression ((New-Object System.Net.WebClient).DownloadString('https://drop-ps1.fullyjustified.net')) | Out-Host
            }
            finally {
                Pop-Location
            }
        }

        if (-not (Test-Path -LiteralPath $tectonicExe -PathType Leaf)) { return $false }
        $null = Add-PathEntry -PathEntry $tectonicDir -Scope 'User'
        RefreshPath
        return $null -ne (Get-Command tectonic.exe -CommandType Application -ErrorAction SilentlyContinue)
    }
    catch {
        if ($_.Exception.Data.Contains('InstallerRestart')) { throw }
        Write-ColorOutput "Failed to install Tectonic: $_" 'Error'
        return $false
    }
}
