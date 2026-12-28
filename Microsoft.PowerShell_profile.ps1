# GitHub Codespaces shared PowerShell profile
# This file is copied to both Microsoft.PowerShell_profile.ps1 and
# Microsoft.VSCode_profile.ps1 by the dev container post-start configuration.

#Requires -Version 7.0

$scriptlabRoot = if ($env:GITHUB_WORKSPACE) {
    $env:GITHUB_WORKSPACE
}
elseif (Get-Command git -ErrorAction SilentlyContinue) {
    $gitRoot = git rev-parse --show-toplevel 2>$null
    if ($LASTEXITCODE -eq 0 -and $gitRoot) {
        $gitRoot.Trim()
    }
}

if ($scriptlabRoot -and (Test-Path -LiteralPath $scriptlabRoot)) {
    $env:SCRIPTLAB_ROOT = $scriptlabRoot
}

if (Get-Module -ListAvailable -Name PSReadLine) {
    Import-Module Microsoft.PowerShell.PSReadLine -ErrorAction SilentlyContinue
    if (Get-Command Set-PSReadLineOption -ErrorAction SilentlyContinue) {
        Set-PSReadLineOption -HistorySearchCursorMovesToEnd -ErrorAction SilentlyContinue
        Set-PSReadLineOption -PredictionSource History -ErrorAction SilentlyContinue
    }
}

function prompt {
    $location = $executionContext.SessionState.Path.CurrentLocation
    $displayLocation = $location.ProviderPath
    if ($env:GITHUB_WORKSPACE -and $displayLocation.StartsWith($env:GITHUB_WORKSPACE, [System.StringComparison]::Ordinal)) {
        $displayLocation = $displayLocation.Replace($env:GITHUB_WORKSPACE, '~', [System.StringComparison]::Ordinal)
    }

    $prefix = if ($env:CODESPACE_NAME) { "[$env:CODESPACE_NAME] " } else { "" }
    "PS $prefix$displayLocation> "
}

function ll {
    Get-ChildItem -Force @args
}

function Get-CodespacesInfo {
    [PSCustomObject]@{
        Codespace = $env:CODESPACE_NAME
        Repository = $env:GITHUB_REPOSITORY
        Workspace = $env:GITHUB_WORKSPACE
        OS = [System.Runtime.InteropServices.RuntimeInformation]::OSDescription
        Shell = (Get-Process -Id $PID).ProcessName
        PowerShell = $PSVersionTable.PSVersion.ToString()
    }
}
