# Installe la Table des Tenebres depuis GitHub. A lancer dans PowerShell en administrateur sur le serveur.
& {
$ErrorActionPreference = 'Stop'
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { Write-Host 'Ouvrez PowerShell en administrateur, puis relancez la commande.' -ForegroundColor Red; return }
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'
$ProgressPreference = 'SilentlyContinue'
$raw = 'https://github.com/GoHmY/daggerheart-table/raw/main/tenebres/serveur'
$tmp = Join-Path $env:TEMP ('tdt-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $tmp | Out-Null
try {
  Write-Host 'Telechargement...'
  $v = (Invoke-WebRequest "$raw/version.txt?t=$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())" -UseBasicParsing).Content
  if ($v -is [byte[]]) { $v = [Text.Encoding]::ASCII.GetString($v) }
  $v = $v.Trim()
  Invoke-WebRequest "$raw/TableTenebres.zip?v=$v" -OutFile "$tmp\p.zip" -UseBasicParsing
  if ((Get-FileHash "$tmp\p.zip" -Algorithm SHA256).Hash.ToLower() -ne $v) { throw 'Paquet incomplet, relancez la commande.' }
  Expand-Archive "$tmp\p.zip" $tmp -Force
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$tmp\TableTenebres\INSTALLER.ps1"
  if ($LASTEXITCODE -eq 0) { Set-Content 'C:\TableTenebres\installe.txt' $v }
} finally { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
