function Install-VSCode {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        $installSpec = @{
            Type = "default"
            Required = $true
            Name = "vscode"
            Verify = @{
                Command = "code"
            }
        }

        $null = Install-Component -Name $installSpec.Name -InstallSpec $installSpec
        return Install-VSCodeLatex
    }
    catch {
        if ($_.Exception.Data.Contains('InstallerRestart')) { throw }
        Write-ColorOutput "Failed to install VS Code: $_" 'Error'
        return $false
    }
}
