using namespace System.Management.Automation.Language

Describe 'PowerShell function contracts' {
    It 'types every parameter and declares advanced function output' {
        $root = Split-Path -Parent $PSScriptRoot
        $issues = foreach ($path in (git -C $root ls-files --cached --others --exclude-standard -- '*.ps1' '*.psm1' '*.psd1')) {
            $tree = [Parser]::ParseFile((Join-Path $root $path), [ref]$null, [ref]$null)
            foreach ($fn in $tree.FindAll({ param([Ast]$node) $node -is [FunctionDefinitionAst] }, $true)) {
                $block = $fn.Body.ParamBlock
                $label = "$path line $($fn.Extent.StartLineNumber) $($fn.Name)"
                $advanced = $block.Attributes.TypeName.Name -match '(^|\.)CmdletBinding(Attribute)?$'
                foreach ($param in (@($fn.Parameters) + @($block.Parameters))) {
                    if (!$param) { continue }
                    if (!($param.Attributes | Where-Object { $_ -is [TypeConstraintAst] })) {
                        "$label needs a type on $($param.Name)"
                    }
                    if ($param.Attributes.TypeName.Name -match '(^|\.)Parameter(Attribute)?$') {
                        $advanced = $true
                    }
                }
                if ($advanced -and !($block.Attributes | Where-Object {
                            $_.TypeName.Name -match '(^|\.)OutputType(Attribute)?$' -and $_.PositionalArguments.Count
                        })) {
                    "$label needs OutputType"
                }
            }
        }
        $LASTEXITCODE | Should -Be 0
        $issues | Should -BeNullOrEmpty
    }
}
