#Requires -Version 5.1
$ErrorActionPreference = 'Stop'

$env:Path += ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine') +
    ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

$k6 = Get-Command k6.exe -CommandType Application -ErrorAction SilentlyContinue |
    Select-Object -First 1
$k6Path = if ($k6) { $k6.Source } else {
    Join-Path $env:LOCALAPPDATA 'Programs\Grafana\k6\k6.exe'
}
if (-not (Test-Path -LiteralPath $k6Path -PathType Leaf)) {
    throw 'k6.exe was not found. Check the k6 installation and reopen this shortcut.'
}

$url = (Read-Host 'Paste the AWS hotel demo URL printed by Start AWS Hotel Demo').Trim()
$url = $url -replace '/login\.html/?$', '' -replace '/$', ''
if ($url -cnotmatch '^http://hotel-cias-[0-9]+\.ap-southeast-2\.elb\.amazonaws\.com$') {
    throw 'Use the HTTP hotel-cias load balancer URL from AWS Sydney.'
}

Write-Host "Target: $url/deployment/health"
Write-Host 'This runs for about 8.5 minutes and peaks at 40 requests per second. Press Ctrl+C to stop early.'
if ((Read-Host 'Type yes to send traffic') -cne 'yes') {
    Write-Host 'Cancelled.'
    return
}

& $k6Path run --env "DEMO_URL=$url" --env 'PEAK_RPS=40' (Join-Path $PSScriptRoot 'hotel-load.js')
if ($LASTEXITCODE -ne 0) {
    throw "The k6 process exited with code $LASTEXITCODE."
}
