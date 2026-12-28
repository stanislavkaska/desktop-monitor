$ErrorActionPreference = 'SilentlyContinue'
$inv = [System.Globalization.CultureInfo]::InvariantCulture
$cacheFile = Join-Path $env:TEMP 'rm_custommonitor_ag_usage.txt'

function Find-AgyExe {
    $candidates = @(
        (Join-Path $env:LOCALAPPDATA 'agy\bin\agy.exe'),
        (Join-Path $env:USERPROFILE '.local\bin\agy.exe')
    )
    foreach ($c in $candidates) {
        if ($c -and (Test-Path $c)) { return $c }
    }
    $cmd = Get-Command agy -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}

function Format-ResetTime {
    param([string]$IsoTime, [double]$RemainingFraction)
    if ([string]::IsNullOrWhiteSpace($IsoTime)) {
        if ($RemainingFraction -ge 0.995) { return 'Plny limit' }
        return '-'
    }
    try {
        $dt = [DateTimeOffset]::Parse($IsoTime, $inv)
        $localStr = $dt.LocalDateTime.ToString('dd.MM. HH:mm', $inv)
        $diff = $dt.UtcDateTime - [DateTime]::UtcNow
        if ($diff.TotalSeconds -le 0) { return ("Reset: {0} (brzy)" -f $localStr) }
        $days = [int][math]::Floor($diff.TotalDays)
        $hours = $diff.Hours
        $mins = $diff.Minutes
        if ($days -gt 0) {
            $cd = "{0}d {1}h" -f $days, $hours
        } elseif ($hours -gt 0) {
            $cd = "{0}h {1}m" -f $hours, $mins
        } else {
            $cd = "{0}m" -f [math]::Max(1, $mins)
        }
        return ("Reset: {0} ({1})" -f $localStr, $cd)
    } catch {
        return '-'
    }
}

function Extract-Bucket {
    param($Groups, [string]$BucketId, [string]$GroupMatch, [string]$Window)
    $b = $null
    foreach ($g in $Groups) {
        foreach ($item in $g.buckets) {
            if ($item.id -eq $BucketId) { $b = $item; break }
        }
        if ($b) { break }
    }
    if (-not $b) {
        foreach ($g in $Groups) {
            if ($g.name -match $GroupMatch) {
                foreach ($item in $g.buckets) {
                    if ($item.window -eq $Window) { $b = $item; break }
                }
            }
            if ($b) { break }
        }
    }
    if (-not $b) {
        return @{ Used = 0; Reset = '-' }
    }
    $rem = [double]$b.remaining_fraction
    if ($rem -lt 0.0) { $rem = 0.0 }
    if ($rem -gt 1.0) { $rem = 1.0 }
    $used = [int][math]::Round((1.0 - $rem) * 100.0)
    $reset = Format-ResetTime -IsoTime $b.reset_time -RemainingFraction $rem
    return @{ Used = $used; Reset = $reset }
}

$agy = Find-AgyExe
if (-not $agy) {
    Write-Output 'CHYBI|0|-|0|-|0|-|0|-|--:--'
    exit 0
}

$raw = & $agy usage --json 2>$null
$jsonText = ($raw -join "`n").Trim()
$parsed = $null
try {
    if ($jsonText) { $parsed = $jsonText | ConvertFrom-Json }
} catch {
    $parsed = $null
}

if ($parsed -and $parsed.status -eq 'SUCCESS' -and $parsed.command -and $parsed.command.data -and $parsed.command.data.groups) {
    $groups = $parsed.command.data.groups
    $gemW = Extract-Bucket -Groups $groups -BucketId 'gemini-weekly' -GroupMatch 'Gemini' -Window 'weekly'
    $gem5 = Extract-Bucket -Groups $groups -BucketId 'gemini-5h'     -GroupMatch 'Gemini' -Window '5h'
    $cpW  = Extract-Bucket -Groups $groups -BucketId '3p-weekly'     -GroupMatch 'Claude|GPT' -Window 'weekly'
    $cp5  = Extract-Bucket -Groups $groups -BucketId '3p-5h'         -GroupMatch 'Claude|GPT' -Window '5h'
    $hm   = (Get-Date).ToString('HH:mm')
    $line = "OK|{0}|{1}|{2}|{3}|{4}|{5}|{6}|{7}|{8}" -f `
        $gemW.Used, $gemW.Reset, `
        $gem5.Used, $gem5.Reset, `
        $cpW.Used,  $cpW.Reset, `
        $cp5.Used,  $cp5.Reset, `
        $hm
    Set-Content -Path $cacheFile -Value $line -Encoding ASCII
    Write-Output $line
} elseif (Test-Path $cacheFile) {
    $cached = (Get-Content $cacheFile -Raw).Trim()
    if ($cached) {
        $parts = $cached.Split('|')
        if ($parts.Length -ge 10) {
            $parts[0] = 'CACHE'
            Write-Output ($parts -join '|')
        } else {
            Write-Output 'OFFLINE|0|-|0|-|0|-|0|-|--:--'
        }
    } else {
        Write-Output 'OFFLINE|0|-|0|-|0|-|0|-|--:--'
    }
} else {
    Write-Output 'OFFLINE|0|-|0|-|0|-|0|-|--:--'
}
