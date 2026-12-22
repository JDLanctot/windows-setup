function Install-Tectonic {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        if (Get-Command -Name tectonic.exe -CommandType Application -ErrorAction SilentlyContinue) { return $true }
        $tectonicDir = Join-Path $env:ProgramFiles 'Tectonic'
        $tectonicExe = Join-Path $tectonicDir 'tectonic.exe'

        if (-not (Test-Path -LiteralPath $tectonicDir)) {
            New-Item -ItemType Directory -Path $tectonicDir -Force | Out-Null
        }

        if (-not (Test-Path -LiteralPath $tectonicExe -PathType Leaf)) {
            Write-ColorOutput 'Installing Tectonic...' 'Status'
            Push-Location -LiteralPath $tectonicDir
            try {
                [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
                $installer = Join-Path ([IO.Path]::GetTempPath()) "$([guid]::NewGuid()).ps1"
                try {
                    Invoke-WebRequest -Uri 'https://drop-ps1.fullyjustified.net' -OutFile $installer -ErrorAction Stop
                    & $installer | Out-Host
                }
                finally {
                    Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue
                }
            }
            finally {
                Pop-Location
            }
        }

        if (-not (Test-Path -LiteralPath $tectonicExe -PathType Leaf)) { return $false }
        $null = Add-PathEntry -PathEntry $tectonicDir -Scope 'User'
        RefreshPath
        return $null -ne (Get-Command -Name tectonic.exe -CommandType Application -ErrorAction SilentlyContinue)
    }
    catch {
        if ($_.Exception.Data.Contains('InstallerRestart')) { throw }
        Write-ColorOutput "Failed to install Tectonic: $_" 'Error'
        return $false
    }
}
