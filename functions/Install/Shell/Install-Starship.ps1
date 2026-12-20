function Install-Starship {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $installSpec = @{
        Type = "default"
        Required = $true
        Name = "starship"
        Alias = "starship"
        Verify = @{
            Command = "starship"
        }
    }

    return Install-Component -Name $installSpec.Name -InstallSpec $installSpec
}
