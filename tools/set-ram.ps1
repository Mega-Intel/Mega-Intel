<#
.SYNOPSIS
  Escolhe o perfil de memoria do MEGA INTEL: 16 GB ou 32 GB de RAM.

.DESCRIPTION
  Grava no options.ini do pacote os valores que o jogo usa de acordo com a
  RAM da maquina:

  16 GB                         32 GB
  pipeline_hold  = drawn        pipeline_hold  = all     (pre-compila tudo)
  compile_threads = default     compile_threads = max
  stream_budget  = 2500         stream_budget  = default
  pipeline_wait  = 8            pipeline_wait  = 8

  Com 32 GB o start demora mais compilando, mas ha menos engasgos durante o
  jogo; com 16 GB compila so o que for desenhado e usa menos memoria.

.EXAMPLE
  .\set-ram.ps1 -Gb 16

.EXAMPLE
  # detecta a RAM da maquina e aplica
  .\set-ram.ps1
#>
param(
    [ValidateSet('16', '32')]
    [string]$Gb,
    [string]$Package = (Get-Location).Path
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Package -PathType Container)) {
    throw "pasta do pacote nao existe: $Package"
}
$ini = Join-Path $Package 'options.ini'
if (-not (Test-Path -LiteralPath $ini)) { throw "options.ini nao encontrado em $Package" }

$totalGb = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
if (-not $Gb) {
    $Gb = if ($totalGb -ge 24) { '32' } else { '16' }
    Write-Host "RAM detectada: $totalGb GB - usando o perfil de $Gb GB (pode escolher com -Gb 16 ou -Gb 32)"
}

$profile = if ($Gb -eq '32') {
    @{ pipeline_hold = 'all'; compile_threads = 'max'; stream_budget = 'default' }
} else {
    @{ pipeline_hold = 'drawn'; compile_threads = 'default'; stream_budget = '2500' }
}
$profile['pipeline_wait'] = '8'

$lines = Get-Content -LiteralPath $ini
$done = @{}
for ($i = 0; $i -lt $lines.Count; $i++) {
    foreach ($k in $profile.Keys) {
        if ($lines[$i] -match "^$k\s*=") {
            $lines[$i] = "$k = $($profile[$k])"
            $done[$k] = $true
        }
    }
}
foreach ($k in $profile.Keys) {
    if (-not $done.ContainsKey($k)) { $lines += "$k = $($profile[$k])" }
}
Set-Content -LiteralPath $ini -Value $lines
Write-Host "perfil de $Gb GB aplicado em $ini"
$profile.Keys | Sort-Object | ForEach-Object { Write-Host ("  {0} = {1}" -f $_, $profile[$_]) }
