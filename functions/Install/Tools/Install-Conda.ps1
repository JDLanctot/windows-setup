function Install-Conda {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $toolConfig = $script:Config.CliTools | Where-Object { $_.Name -eq "Conda" }
    if (-not $toolConfig) {
        Write-ColorOutput "Conda configuration not found" "Error"
        return $false
    }

    return Install-Component -Name $toolConfig.Name -InstallSpec $toolConfig.InstallSpec
}
