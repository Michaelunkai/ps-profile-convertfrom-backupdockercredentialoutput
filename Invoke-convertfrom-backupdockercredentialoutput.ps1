$__extractedFunctionName = 'ConvertFrom-BackupDockerCredentialOutput'
$__extractedCommandName = 'ConvertFrom-BackupDockerCredentialOutput'
$__extractedScriptPath = $PSCommandPath
$__extractedArgs = @($args)
if ($__extractedArgs -contains '-SelfTest') {
    [pscustomobject]@{
        Function = $__extractedFunctionName
        Command = $__extractedCommandName
        Script = $__extractedScriptPath
        Exists = [bool](Test-Path -LiteralPath $__extractedScriptPath)
        Mode = 'SelfTest'
    } | ConvertTo-Json -Compress
    return
}

function ConvertFrom-BackupDockerCredentialOutput {
    param([object[]]$CredentialOutput)

    $lines = @(
        $CredentialOutput |
            Where-Object { $null -ne $_ } |
            ForEach-Object { [string]$_ } |
            Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    )
    if (-not $lines -or $lines.Count -eq 0) {
        return $null
    }

    $candidates = New-Object 'System.Collections.Generic.List[string]'
    $joined = ($lines -join [System.Environment]::NewLine).Trim()
    if ($joined) {
        $candidates.Add($joined)
    }

    foreach ($line in $lines) {
        $trimmed = $line.Trim()
        if ($trimmed.StartsWith('{') -and $trimmed.EndsWith('}')) {
            $candidates.Add($trimmed)
            continue
        }

        $firstBrace = $trimmed.IndexOf('{')
        $lastBrace = $trimmed.LastIndexOf('}')
        if ($firstBrace -ge 0 -and $lastBrace -gt $firstBrace) {
            $candidates.Add($trimmed.Substring($firstBrace, ($lastBrace - $firstBrace) + 1))
        }
    }

    foreach ($candidate in ($candidates | Select-Object -Unique)) {
        try {
            $parsed = $candidate | ConvertFrom-Json -ErrorAction Stop
            if ($parsed -and $parsed.Username -and $parsed.Secret) {
                return $parsed
            }
        } catch {
        }
    }

    return $null
}

& $__extractedCommandName @__extractedArgs