#requires -Version 7.1
#requires -Modules @{ ModuleName = 'PSScriptAnalyzer'; RequiredVersion = '1.23.0' }
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath $PSScriptRoot
try {
    $results = Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1
    $remaining = @{}
    foreach ($key in [IO.File]::ReadLines("$PSScriptRoot/analyzer-baseline.txt")) {
        $remaining[$key]++
    }
    $new = foreach ($issue in $results) {
        $path = [IO.Path]::GetRelativePath($PSScriptRoot, $issue.ScriptPath).Replace('\', '/')
        $source = [string]$issue.Extent.Text
        if (!$source) {
            $source = [string]$issue.Message
        }
        $source = $source.Replace("`r", '')
        $bytes = [Text.Encoding]::UTF8.GetBytes($source)
        $hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
        $key = "$path $($issue.RuleName) $hash"
        if ($remaining[$key] -gt 0) {
            $remaining[$key]--
        }
        else {
            "$path line $($issue.Line) $($issue.RuleName) $($issue.Message)"
        }
    }
    if ($new) {
        throw ($new -join [Environment]::NewLine)
    }
    "PSScriptAnalyzer found $(@($results).Count) known diagnostics and no new findings."
}
finally {
    Pop-Location
}
