@{
    Severity = @('Error', 'Warning', 'Information')
    Rules = @{
        PSUseConsistentIndentation = @{ Enable = $true; IndentationSize = 4 }
        PSUseConsistentWhitespace = @{ Enable = $true }
        PSPlaceOpenBrace = @{ Enable = $true; OnSameLine = $true }
        PSAvoidUsingCmdletAliases = @{ Enable = $true }
        PSProvideCommentHelp = @{ Enable = $false }
        PSUseOutputTypeCorrectly = @{ Enable = $true }
        PSReviewUnusedParameter = @{ Enable = $true }
    }
}
