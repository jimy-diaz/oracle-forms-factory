<#
.SYNOPSIS
    Ejecuta con newman la coleccion de PKG_RGSTRO_SNSTROS_API contra DEV.

.DESCRIPTION
    Corre todas las carpetas. Ninguna escribe en la base: la consulta es de solo lectura y las demas solo contienen casos de
    rechazo, enviados con p_confirmar = "N" y con un concepto inexistente (ZZ) como segunda barrera.
    Pide el client_secret por pantalla (no se muestra ni queda en el historial) y valida las credenciales antes de llamar a newman.
    Los datos de los casos son de DEV: no la use contra STAGE.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\run-dev-newman.ps1

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\run-dev-newman.ps1 -AdapterVersion v2
#>
[CmdletBinding()]
param(
    # Version del adapter que usa la coleccion (v3 por defecto).
    [ValidateSet('v3', 'v2')]
    [string]$AdapterVersion = 'v3',

    # Opcionales: si no se indican, el client_id sale del environment y el secreto se pide por pantalla.
    [string]$ClientId,
    [System.Security.SecureString]$ClientSecret,

    # Solo para pruebas locales (por ejemplo con tools/simulador_adapter.py): reemplaza la URL base del environment.
    [string]$BaseUrl
)

$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot

$collection = 'PKG_RGSTRO_SNSTROS_API.postman_collection.json'
$environment = 'PKG_RGSTRO_SNSTROS_API.DEV.postman_environment.json'

if (-not (Get-Command newman -ErrorAction SilentlyContinue)) {
    throw 'No se encontro newman. Instalelo con: npm install -g newman'
}

if ($null -eq $ClientSecret) {
    $ClientSecret = Read-Host 'client_secret de DEV' -AsSecureString
}
$plainSecret = [System.Net.NetworkCredential]::new('', $ClientSecret).Password
if ([string]::IsNullOrWhiteSpace($plainSecret) -or $plainSecret.StartsWith('<')) {
    throw 'El client_secret esta vacio o es un marcador. No se ejecuto newman.'
}

$argumentos = @(
    'run', $collection,
    '-e', $environment,
    '--env-var', "clientSecret=$plainSecret",
    '--env-var', "adapterVersion=$AdapterVersion"
)
if (-not [string]::IsNullOrWhiteSpace($ClientId)) {
    $argumentos += @('--env-var', "clientId=$($ClientId.Trim())")
}
if (-not [string]::IsNullOrWhiteSpace($BaseUrl)) {
    $argumentos += @('--env-var', "baseUrl=$BaseUrl")
}

& newman @argumentos
exit $LASTEXITCODE
