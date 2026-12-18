<#
.SYNOPSIS
    Corre con newman la campaña de esta carpeta contra DEV. Con -Escribir hace COMMIT.

.DESCRIPTION
    Antes: python -X utf8 tools/campana.py linea-base --campana <esta carpeta>/campana.json
    Sin -Escribir todas las requests se omiten (prueba la colección sin escribir).
    El estado (casos ya confirmados) queda en estado_coleccion.json: una segunda corrida no repite lo confirmado.
    El reporte JSON se limpia de secretos y tokens. Después: tools/campana.py verificar --reporte <reporte>.
#>
[CmdletBinding()]
param(
    [switch]$Escribir,
    [ValidateSet('v3', 'v2')]
    [string]$AdapterVersion = 'v3',
    [string]$ClientId,
    [System.Security.SecureString]$ClientSecret,
    [string]$BaseUrl
)
$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot
$raiz = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..\..')).Path
$environment = '..\..\postman\PKG_RGSTRO_SNSTROS_API.DEV.postman_environment.json'
$coleccion = if (Test-Path 'estado_coleccion.json') { 'estado_coleccion.json' } else { 'campana.postman_collection.json' }

if (-not (Get-Command newman -ErrorAction SilentlyContinue)) { throw 'No se encontro newman. Instalelo con: npm install -g newman' }
if (-not (Test-Path 'linea_base.json')) { throw 'Falta linea_base.json: ejecute antes tools/campana.py linea-base' }
if ($Escribir) {
    $respuesta = Read-Host 'Esto hace COMMIT en DEV. Escriba SI para continuar'
    if ($respuesta -ne 'SI') { throw 'Cancelado: no se ejecuto newman.' }
} else {
    Write-Warning 'Sin -Escribir todas las requests se omiten: solo se prueba la coleccion.'
}
if ($null -eq $ClientSecret) { $ClientSecret = Read-Host 'client_secret de DEV' -AsSecureString }
$plainSecret = [System.Net.NetworkCredential]::new('', $ClientSecret).Password
if ([string]::IsNullOrWhiteSpace($plainSecret) -or $plainSecret.StartsWith('<')) { throw 'El client_secret esta vacio o es un marcador.' }

$reporte = 'reporte_newman_' + (Get-Date -Format 'yyyyMMddTHHmmss') + '.json'
$argumentos = @('run', $coleccion, '-e', $environment, '--env-var', "clientSecret=$plainSecret",
    '--env-var', "adapterVersion=$AdapterVersion", '--export-collection', 'estado_coleccion.json',
    '--reporters', 'cli,json', '--reporter-json-export', $reporte)
if ($Escribir) { $argumentos += @('--env-var', 'habilitarEscritura=SI') }
if (-not [string]::IsNullOrWhiteSpace($ClientId)) { $argumentos += @('--env-var', "clientId=$($ClientId.Trim())") }
if (-not [string]::IsNullOrWhiteSpace($BaseUrl)) { $argumentos += @('--env-var', "baseUrl=$BaseUrl") }

& newman @argumentos
$codigo = $LASTEXITCODE
& python -X utf8 (Join-Path $raiz 'tools\campana.py') limpiar-reporte --campana (Join-Path $PSScriptRoot 'campana.json') --reporte $reporte
Write-Host "Reporte: $reporte"
Write-Host "Siguiente: python -X utf8 tools/campana.py verificar --campana <esta carpeta>/campana.json --reporte <esta carpeta>/$reporte"
exit $codigo
