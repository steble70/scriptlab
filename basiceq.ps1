#!/usr/bin/env pwsh
<#
basiceq.ps1 - Basic Equation
version 0.3
(C) 2026 av Stefan Blecko

Run directly in a Codespaces terminal with:
    ./basiceq.ps1 -Count 10 -MinSolution 1 -MaxSolution 20
Or invoke it with `pwsh ./basiceq.ps1` if it is not marked executable.
Dot-source the script to load New-BasicEquation and New-BasicEquationSet.
#>

param (
    [ValidateRange(1, 100)]
    [int]$Count = 10,
    [ValidateRange(-10000, 10000)]
    [int]$MinSolution = 1,
    [ValidateRange(-10000, 10000)]
    [int]$MaxSolution = 20
)

function New-BasicEquation {
    [CmdletBinding()]
    param (
        [ValidateRange(-10000, 10000)]
        [int]$MinSolution = 1,
        [ValidateRange(-10000, 10000)]
        [int]$MaxSolution = 20
    )

    if ($MinSolution -gt $MaxSolution) {
        throw 'MinSolution must be less than or equal to MaxSolution.'
    }

    # Choose the solution first, then calculate the matching expression result.
    $solution = Get-Random -Minimum $MinSolution -Maximum ($MaxSolution + 1)
    $variable = Get-Random -InputObject @('X', 'Y', 'Z')
    $divisors = @(2..10 | Where-Object { $solution % $_ -eq 0 })
    $operations = @('Add', 'Subtract', 'Multiply')
    if ($divisors.Count -gt 0) {
        $operations += 'Divide'
    }

    $operation = Get-Random -InputObject $operations
    switch ($operation) {
        'Add' {
            $coefficient = Get-Random -Minimum 1 -Maximum 11
            $offset = Get-Random -Minimum 1 -Maximum 21
            $expression = "${coefficient}${variable} + $offset"
            $result = ($coefficient * $solution) + $offset
        }
        'Subtract' {
            $coefficient = Get-Random -Minimum 1 -Maximum 11
            $offset = Get-Random -Minimum 1 -Maximum 21
            $expression = "${coefficient}${variable} - $offset"
            $result = ($coefficient * $solution) - $offset
        }
        'Multiply' {
            $factor = Get-Random -Minimum 2 -Maximum 11
            $expression = "$variable * $factor"
            $result = $solution * $factor
        }
        'Divide' {
            $divisor = Get-Random -InputObject $divisors
            $expression = "$variable / $divisor"
            $result = $solution / $divisor
        }
    }

    if ((Get-Random -Minimum 0 -Maximum 2) -eq 0) {
        "$expression = $result"
    }
    else {
        "$result = $expression"
    }
}

function New-BasicEquationSet {
    [CmdletBinding()]
    param (
        [ValidateRange(1, 100)]
        [int]$Count = 10,
        [ValidateRange(-10000, 10000)]
        [int]$MinSolution = 1,
        [ValidateRange(-10000, 10000)]
        [int]$MaxSolution = 20
    )

    if ($MinSolution -gt $MaxSolution) {
        throw 'MinSolution must be less than or equal to MaxSolution.'
    }

    for ($index = 0; $index -lt $Count; $index++) {
        New-BasicEquation -MinSolution $MinSolution -MaxSolution $MaxSolution
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    Write-Output 'GRUNDLÄGGANDE EKVATIONER'
    New-BasicEquationSet -Count $Count -MinSolution $MinSolution -MaxSolution $MaxSolution
}
