param(
    [Parameter(Mandatory = $true)] [string] $VariantDirectory,
    [Parameter(Mandatory = $true)] [string] $OutputPrefix,
    [ValidateRange(10, 3600)] [int] $Seconds = 180,
    [ValidateRange(1, 60)] [int] $Interval = 5
)

$ErrorActionPreference = 'Stop'
$directory = (Resolve-Path -LiteralPath $VariantDirectory).Path
$runtime = Join-Path $directory 'vodka.exe'
$log = Join-Path $directory 'logs\launcher.log'
$process = Get-Process -Name vodka -ErrorAction SilentlyContinue |
    Where-Object Path -eq $runtime | Select-Object -First 1
if (!$process) { throw "No running Vodka process: $runtime" }
if (!(Test-Path -LiteralPath $log)) { throw "Missing runtime log: $log" }

$start = [DateTimeOffset]::UtcNow
$deadline = $start.AddSeconds($Seconds)
$rows = [System.Collections.Generic.List[object]]::new()
$gpuFields = 'utilization.gpu,utilization.memory,memory.used,temperature.gpu,power.draw'

while ([DateTimeOffset]::UtcNow -lt $deadline) {
    $live = Get-Process -Id $process.Id -ErrorAction SilentlyContinue
    if (!$live) { break }
    $gpu = (nvidia-smi "--query-gpu=$gpuFields" --format=csv,noheader,nounits |
        Select-Object -First 1) -split ',\s*'
    $memory = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory
    $rows.Add([pscustomobject]@{
        Utc = [DateTimeOffset]::UtcNow.ToString('o')
        Title = $live.MainWindowTitle
        RAMGiB = [math]::Round($live.WorkingSet64 / 1GB, 3)
        CommitGiB = [math]::Round($live.PrivateMemorySize64 / 1GB, 3)
        AvailableGiB = [math]::Round($memory.AvailableMBytes / 1024, 3)
        CommitHeadroomGiB = [math]::Round(($memory.CommitLimit - $memory.CommittedBytes) / 1GB, 3)
        GPUUtilPct = $gpu[0]
        MemControllerPct = $gpu[1]
        VRAMMiB = $gpu[2]
        TempC = $gpu[3]
        PowerW = $gpu[4]
    })
    Start-Sleep -Seconds $Interval
}

$end = [DateTimeOffset]::UtcNow
$rows | Export-Csv -LiteralPath "$OutputPrefix.csv" -NoTypeInformation
# Some stderr messages have no timestamp (for example a local profile error).
# Match only ISO timestamps, and stream the log rather than assuming a fixed tail size.
Get-Content -LiteralPath $log | Where-Object {
    if ($_ -match '^\[stderr\] (\d{4}-\d{2}-\d{2}T\S+) ') {
        $stamp = [DateTimeOffset]::Parse($Matches[1])
        $stamp -ge $start -and $stamp -le $end
    }
} | Set-Content -LiteralPath "$OutputPrefix.log" -Encoding UTF8

Write-Output "Capture: $($rows.Count) samples from $start through $end"
