<#
.SYNOPSIS
  Escolhe em qual particao/SSD fica o cache de pipelines do MEGA INTEL.

.DESCRIPTION
  O cache de shaders compilados pode passar de 10 GB. Este script grava
  `cache_dir = <pasta>` no launcher.ini do pacote (a opcao que o launch2.ps1
  le) e cria a pasta. A pasta precisa existir antes de abrir o jogo, e o
  launch2.ps1 confere isso.

.EXAMPLE
  .\set-cache.ps1 -Path E:\LarpCache

.EXAMPLE
  # pergunta a pasta, cria e move o cache antigo do pacote para la
  .\set-cache.ps1 -Move

.EXAMPLE
  # volta o cache para a pasta do pacote
  .\set-cache.ps1 -Path .\cache
#>
param(
    [string]$Path,
    [string]$Package = (Get-Location).Path,
    [switch]$Move
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Package -PathType Container)) {
    throw "pasta do pacote nao existe: $Package"
}
$own = Join-Path $Package 'launcher.ini'

if (-not $Path) {
    Write-Host 'Unidades disponiveis:'
    Get-PSDrive -PSProvider FileSystem |
        Select-Object Name, Root, @{ n = 'GB livre'; e = { [math]::Round($_.Free / 1GB, 1) } } |
        Format-Table -AutoSize
    $Path = (Read-Host 'Pasta do cache (ex.: E:\LarpCache)').Trim()
}
if (-not $Path) { throw 'nenhuma pasta informada' }

$full = [System.IO.Path]::GetFullPath($Path)
New-Item -ItemType Directory -Force -Path $full | Out-Null

# launcher.ini: a primeira linha e o console, depois key = value
$lines = if (Test-Path -LiteralPath $own) { @(Get-Content -LiteralPath $own) } else { @('series-s') }
$found = $false
for ($i = 1; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^\s*cache_dir\s*=') {
        $lines[$i] = "cache_dir = $full"
        $found = $true
    }
}
if (-not $found) { $lines += "cache_dir = $full" }
Set-Content -LiteralPath $own -Value $lines
Write-Host "cache_dir = $full gravado em $own"

if ($Move) {
    $old = Join-Path $Package 'cache'
    if (Test-Path -LiteralPath $old) {
        Write-Host "movendo o cache antigo de $old para $full (pode demorar)..."
        robocopy $old $full /E /MOVE /NFL /NDL /NJH /NJS | Out-Null
        if ($LASTEXITCODE -ge 8) { throw "robocopy falhou (codigo $LASTEXITCODE)" }
        Write-Host 'cache antigo movido.'
    } else {
        Write-Host "nao ha cache antigo em $old; nada para mover."
    }
}

Write-Host 'pronto: abra o jogo normalmente (series-s.cmd ou o launcher).'
