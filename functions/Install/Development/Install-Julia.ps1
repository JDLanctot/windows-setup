function Install-Julia {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $installSpec = @{
        Type = "default"
        Required = $false
        Name = "julia"
        Verify = @{
            Command = "julia"
        }
    }

    return Install-Component -Name $installSpec.Name -InstallSpec $installSpec
}
