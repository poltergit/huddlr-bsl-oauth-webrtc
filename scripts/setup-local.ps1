$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $projectRoot

if (-not (Get-Command openssl -ErrorAction SilentlyContinue)) {
    throw "OpenSSL was not found on PATH. Install OpenSSL, reopen PowerShell, and run this script again."
}

if (-not (Test-Path "config.bzg")) {
    Copy-Item "config.example.bzg" "config.bzg"
    Write-Host "Created config.bzg from the safe template. Add your OAuth credentials before starting Huddlr."
} else {
    Write-Host "Keeping existing local config.bzg."
}

New-Item -ItemType Directory -Force -Path "cert" | Out-Null

if ((Test-Path "cert/cert.pem") -and (Test-Path "cert/key.pem")) {
    Write-Host "Existing TLS certificate and key found; leaving them unchanged."
} else {
    & openssl req -x509 -newkey rsa:4096 -keyout "cert/key.pem" -out "cert/cert.pem" -sha256 -days 365 -nodes -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
    if ($LASTEXITCODE -ne 0) {
        throw "OpenSSL failed to generate the local TLS certificate."
    }
    Write-Host "Generated cert/cert.pem and cert/key.pem."
}

Write-Host ""
Write-Host "Local setup files are ready."
Write-Host "1. Add Google and GitHub OAuth credentials to config.bzg."
Write-Host "2. Confirm config.bzg and cert/ are ignored by Git."
Write-Host "3. Run: bzg install"
Write-Host "4. Run: bzg run"
Write-Host "5. Open: https://localhost"
