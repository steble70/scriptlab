[CmdletBinding()]
param(
    [string]$SourceProfile
)

if (-not $SourceProfile) {
    $SourceProfile = Join-Path $PSScriptRoot "Microsoft.VSCode_profile.ps1"
}

if (-not (Test-Path -LiteralPath $SourceProfile -PathType Leaf)) {
    throw "Profile source not found: $SourceProfile"
}

if ($IsWindows) {
    $documents = [Environment]::GetFolderPath([Environment+SpecialFolder]::MyDocuments)
    $profileDirectory = Join-Path $documents "PowerShell"
}
else {
    $configRoot = if ($env:XDG_CONFIG_HOME) {
        $env:XDG_CONFIG_HOME
    }
    else {
        Join-Path $HOME ".config"
    }
    $profileDirectory = Join-Path $configRoot "powershell"
}

New-Item -Path $profileDirectory -ItemType Directory -Force | Out-Null

$profileNames = @(
    "Microsoft.VSCode_profile.ps1",
    "Microsoft.PowerShell_profile.ps1"
)

foreach ($profileName in $profileNames) {
    $destination = Join-Path $profileDirectory $profileName
    Copy-Item -LiteralPath $SourceProfile -Destination $destination -Force
    Write-Host "Installed VS Code profile: $destination"
}
