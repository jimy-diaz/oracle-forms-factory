<#
.SYNOPSIS
    Copia los archivos de runs\<corrida>\exportacion a una carpeta sincronizada por Google Drive para escritorio.

.DESCRIPTION
    Por cada corrida crea (si falta) una subcarpeta con su nombre dentro del destino y copia solo los archivos nuevos o
    más recientes que los del destino (robocopy /XO). No borra nada en el destino. Google Drive para escritorio sube los
    cambios: un archivo con el mismo nombre se guarda como una versión nueva del mismo archivo de Drive.

    Solo lee de PoC_Factory\runs y solo escribe en el destino indicado.

.PARAMETER Destino
    Carpeta local que Drive para escritorio sincroniza con la carpeta compartida (por ejemplo
    "G:\Mi unidad\Reglas fabrica"). Debe existir.

.PARAMETER Corridas
    Corridas a publicar. Por defecto, las tres de esta instrucción.

.PARAMETER Vigilar
    Si se indica, queda vigilando las carpetas exportacion y copia cada vez que aparece o cambia un archivo.

.EXAMPLE
    .\tools\sincronizar_exportaciones.ps1 -Destino "G:\Mi unidad\Reglas fabrica"

.EXAMPLE
    .\tools\sincronizar_exportaciones.ps1 -Destino "G:\Mi unidad\Reglas fabrica" -Vigilar
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$Destino,
    [string[]]$Corridas = @(
        "IRGSTROSNSTROS__PKG_LQDCN_SNSTROS",
        "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS",
        "ORGSNVDDES__PKG_NVDDES_AMPRS"
    ),
    [switch]$Vigilar
)

$ErrorActionPreference = "Stop"
$runs = Join-Path (Split-Path $PSScriptRoot -Parent) "runs"

if (-not (Test-Path -LiteralPath $Destino -PathType Container)) {
    throw "No existe la carpeta destino '$Destino'. Abre Google Drive para escritorio y revisa la ruta de la carpeta compartida."
}

function Sync-Corrida([string]$corrida) {
    $origen = Join-Path $runs (Join-Path $corrida "exportacion")
    if (-not (Test-Path -LiteralPath $origen -PathType Container)) {
        Write-Warning "$corrida no tiene carpeta exportacion (ejecuta la fase hojas)"
        return
    }
    $carpeta = Join-Path $Destino $corrida
    # /XO: no reemplaza un archivo del destino más nuevo; /R y /W: reintentos cortos si Drive tiene el archivo abierto.
    robocopy $origen $carpeta *.xlsx /XO /R:2 /W:5 /NJH /NJS /NDL /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "robocopy falló copiando $corrida (código $LASTEXITCODE)" }
    $estado = if ($LASTEXITCODE -band 1) { "copiado" } else { "sin cambios" }
    Write-Host ("{0:HH:mm:ss} {1}: {2}" -f (Get-Date), $corrida, $estado)
}

foreach ($corrida in $Corridas) { Sync-Corrida $corrida }

if (-not $Vigilar) { return }

Write-Host "Vigilando las carpetas exportacion. Ctrl+C para terminar."
$watchers = foreach ($corrida in $Corridas) {
    $origen = Join-Path $runs (Join-Path $corrida "exportacion")
    if (-not (Test-Path -LiteralPath $origen)) { continue }
    $w = New-Object System.IO.FileSystemWatcher $origen, "*.xlsx"
    $w.NotifyFilter = [System.IO.NotifyFilters]"FileName, LastWrite"
    $w.EnableRaisingEvents = $true
    Register-ObjectEvent $w Changed -SourceIdentifier "exp_c_$corrida" -MessageData $corrida | Out-Null
    Register-ObjectEvent $w Created -SourceIdentifier "exp_n_$corrida" -MessageData $corrida | Out-Null
    $w
}
try {
    while ($true) {
        $evento = Wait-Event
        Start-Sleep -Seconds 3   # deja que la fábrica termine de escribir el archivo
        $pendientes = @($evento.MessageData) + @(Get-Event | ForEach-Object { $_.MessageData }) | Sort-Object -Unique
        Get-Event | Remove-Event
        Remove-Event -EventIdentifier $evento.EventIdentifier -ErrorAction SilentlyContinue
        foreach ($corrida in $pendientes) { Sync-Corrida $corrida }
    }
}
finally {
    Get-EventSubscriber | Where-Object SourceIdentifier -like "exp_*" | Unregister-Event
    $watchers | ForEach-Object { $_.Dispose() }
}
