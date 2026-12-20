function Save-CachedData {
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory = $true)][string]$Key,
        [Parameter(Mandatory = $true)][object]$Data
    )

    $cacheData = @{
        Data = $Data
        Timestamp = Get-Date
    }

    $cacheFile = Join-Path $script:CACHE_PATH "$Key.cache"
    $cacheData | ConvertTo-Json | Set-Content $cacheFile
    return $true
}