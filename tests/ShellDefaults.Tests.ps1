Describe 'PowerShell and Git defaults in isolated destinations' {
    BeforeAll {
        $root = Split-Path $PSScriptRoot
        . "$root/functions/Initialize/Initialize-ShellConfiguration.ps1"
        . "$root/functions/Initialize/Initialize-Dotfile.ps1"
        . "$root/helpers/Logging/Write-Log.ps1"
        Mock Write-Log {}
        $script:originalLocal = $env:LOCALAPPDATA
        $script:originalGit = $env:GIT_CONFIG_GLOBAL
        $env:LOCALAPPDATA = $TestDrive
        $env:GIT_CONFIG_GLOBAL = "$TestDrive/global.gitconfig"
        $script:Config = @{ ConfigurationHandlers = @{ default = @{ CopyMode = 'file' } } }
        $source = New-Item -ItemType Directory "$TestDrive/source"
        $target = New-Item -ItemType Directory "$TestDrive/destination with spaces"
        $script:CONFIG_PATHS = @{
            powershell = @{ source = 'console.ps1'; target = "$target/Microsoft.PowerShell_profile.ps1"; type = 'file'; handler = 'default' }
            gitperformance = @{ source = '.gitconfig-performance'; target = "$target/.gitconfig-performance"; type = 'file'; handler = 'default' }
        }
        Set-Content "$source/console.ps1" '# console'
        Set-Content "$source/all-hosts.ps1" '# all hosts'
        Set-Content "$source/.gitconfig-performance" '[core]'
        function uv {
            if (($args -join ' ') -notlike 'venv --managed-python --python 3.12 --seed *') { throw 'Unexpected uv call' }
            $null = New-Item -ItemType File "$TestDrive/uv/shell/Scripts/python.exe" -Force
            $global:LASTEXITCODE = 0
        }
    }
    AfterAll {
        $env:LOCALAPPDATA = $script:originalLocal
        $env:GIT_CONFIG_GLOBAL = $script:originalGit
    }
    It 'preserves other host customizations and installs the new profiles once' {
        Set-Content "$target/profile.ps1" @(
            '# keep this'
            '#region conda initialize'
            "# !! Contents within this block are managed by 'conda init' !!"
            'conda.exe shell.powershell hook'
            '#endregion'
            '# and this'
        )
        Initialize-Dotfile powershell $source | Should -BeTrue
        Initialize-Dotfile powershell $source | Should -BeTrue
        $profileText = Get-Content "$target/profile.ps1" -Raw
        $profileText | Should -Match 'keep this'
        $profileText | Should -Match 'and this'
        $profileText | Should -Not -Match 'conda.exe'
        @(Select-String "$target/profile.ps1" -Pattern 'dotfiles-all-hosts').Count | Should -Be 1
        @(Get-ChildItem "$target/profile.ps1.*.bak").Count | Should -Be 1
        Get-Content "$target/dotfiles-all-hosts.ps1" | Should -Be '# all hosts'
        Get-Content "$target/Microsoft.PowerShell_profile.ps1" | Should -Be '# console'
    }
    It 'registers the research Git include once' {
        Initialize-Dotfile gitperformance $source | Should -BeTrue
        Initialize-Dotfile gitperformance $source | Should -BeTrue
        @(git config --global --get-all 'includeIf.gitdir/i:~/Research/.path').Count | Should -Be 1
    }
}
