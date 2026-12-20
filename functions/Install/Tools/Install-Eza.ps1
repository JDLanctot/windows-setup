function Install-Eza {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $toolConfig = $script:Config.CliTools | Where-Object { $_.Name -eq "Eza" }
    return Install-Component -Name $toolConfig.Name -InstallSpec $toolConfig.InstallSpec
}