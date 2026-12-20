function Install-Zig {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $installSpec = @{
        Type = "default"
        Required = $true
        Name = "zig"
        Alias = "zig"
        PostInstall = @{
            PathAdd = "C:\ProgramData\chocolatey\bin"
        }
        Verify = @{
            Command = "zig"
        }
    }

    return Install-Component -Name $installSpec.Name -InstallSpec $installSpec
}
