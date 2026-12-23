param([switch]$CheckOnly)

$ErrorActionPreference = 'Stop'

function Get-KaksekarSecret([string]$Name, [string]$File, [string]$Prompt) {
    $value = [Environment]::GetEnvironmentVariable($Name)
    if (-not [string]::IsNullOrWhiteSpace($value)) { return $value }

    $path = Join-Path $PSScriptRoot "..\$File"
    $secret = $null
    if (Test-Path -LiteralPath $path) {
        try { $secret = Import-Clixml -LiteralPath $path }
        catch { Write-Warning "Cannot load $Name from the saved file in this Windows session." }
    }
    if ($secret -isnot [Security.SecureString]) {
        $secret = Read-Host $Prompt -AsSecureString
    }
    $value = [Net.NetworkCredential]::new('', $secret).Password
    if ([string]::IsNullOrWhiteSpace($value)) { throw "$Name is required." }
    return $value
}

$previousJwt = $env:JWT_SECRET
$previousPassword = $env:POSTGRES_PASSWORD
Push-Location $PSScriptRoot
try {
    $env:JWT_SECRET = Get-KaksekarSecret JWT_SECRET '.env.supabase-jwt.xml' 'Kaksekar JWT signing secret (32+ characters)'
    if ($env:JWT_SECRET.Length -lt 32) { throw 'JWT_SECRET must contain at least 32 characters.' }
    $env:POSTGRES_PASSWORD = Get-KaksekarSecret POSTGRES_PASSWORD '.env.supabase-password.xml' 'Supabase database password'
    if ($CheckOnly) {
        Write-Host 'Required secrets supplied. Database connection not tested.'
        return
    }
    & .\mvnw.cmd spring-boot:run '-Dspring-boot.run.profiles=supabase'
    if ($LASTEXITCODE -ne 0) { throw "Maven exited with code $LASTEXITCODE. Check the Spring Boot error above." }
} finally {
    $env:JWT_SECRET = $previousJwt
    $env:POSTGRES_PASSWORD = $previousPassword
    Pop-Location
}
