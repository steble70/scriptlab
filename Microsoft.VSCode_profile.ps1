<#
VSCode profile
Version 0.4
© 2026 Stefan Blecko
#>

$projfolder = "POPYS"
if ($env:GITHUB_WORKSPACE) {
    $path2projfolder = $env:GITHUB_WORKSPACE
}
elseif ($IsWindows) {
    $path2projfolder = Join-Path (Join-Path $env:USERPROFILE "Desktop") $projfolder
}
else {
    $path2projfolder = Join-Path $HOME $projfolder
}

New-Item -Path $path2projfolder -ItemType Directory -Force | Out-Null
if ($IsWindows) {
    New-Item -Path (Join-Path $path2projfolder "datafiles") -ItemType Directory `
        -Force | Out-Null
}

if (Get-PSDrive -Name $projfolder -ErrorAction SilentlyContinue) {
    Set-PSDrive -Name $projfolder -Root $path2projfolder | Out-Null
}
else {
    New-PSDrive -Name $projfolder -PSProvider FileSystem -Root $path2projfolder `
        -Description "Välkommen till skriptlådan." | Out-Null
}

function Get-ProjectFolder {
    Set-Location ($projfolder + ":\")
    Get-ChildItem *.py, *.ps1, *.ipynb, *.csv, *.md -Exclude *checkpoint.ipynb, `
    todo.csv -Recurse | Select-Object @{ Name = "Skript"; Expression = { $_.Name } },
    @{Name = "Senast ändrad"; Expression = { $_.LastWriteTime } } | 
    Sort-Object "Senast ändrad" -Descending | Out-Host 
    if ($IsWindows -and (Test-Path -Path D:\INSTALL\Git\PortableGit\bin\git.exe -PathType Leaf)) {
        $Env:PATH += ";D:\INSTALL\Git\PortableGit\bin"
        function Global:prompt {
            (Write-Host "[GIT]" -NoNewline -ForegroundColor DarkYellow `
            -BackgroundColor DarkBlue) + 
            "$($executionContext.SessionState.Path.CurrentLocation)$( `
                '>' * ($nestedPromptLevel + 1)) "
            return " "
        }
    }
    elseif (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Warning "Hittade inte Git portable." -WarningAction Continue
    }
}

function Get-AllProjectFolder {
    Set-Location ($projfolder + ":\")
    Get-ChildItem -Directory | Where-Object { $_.Name -notlike '.*' -and `
    $_.Name -notlike '__*__' } | Sort-Object -Property CreationTime -Descending | 
    Select-Object @{Name = "Projekt skapade"; Expression = { $_.Name } }       
}

function Set-DefaultPrompt {
    # function Global:prompt {"PS [$env:USERNAME]$PWD> "}
    function Global:prompt {
        "PS $($executionContext.SessionState.Path.CurrentLocation)$( `
            '>' * ($nestedPromptLevel + 1)) "
    }
    Set-Location $path2projfolder
}

function New-ProjektFolder {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [string]$Newproject
    )
    process {
        New-Item -Path $path2projfolder -Name $Newproject `
            -ItemType "directory" | Select-Object FullName -ExpandProperty FullName
        New-Item -Path (Join-Path (Join-Path $path2projfolder $Newproject) "temp") `
            -ItemType "directory" | Select-Object FullName -ExpandProperty FullName
        New-Item -Path (Join-Path (Join-Path $path2projfolder $Newproject) "docs") `
            -ItemType "directory" | Select-Object FullName -ExpandProperty FullName
        New-Item -Path (Join-Path (Join-Path $path2projfolder $Newproject) $Newproject) `
            -ItemType "directory" | Select-Object FullName -ExpandProperty FullName
        New-Item -Path (Join-Path (Join-Path $path2projfolder $Newproject) "README.md") `
            -ItemType File | Select-Object FullName -ExpandProperty FullName 
        Set-Location -Path ("${projfolder}:/$Newproject/temp")
    }
}

function Get-ChangeLog {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [string]$Project,
        [string]$Topic
    )
    begin {
        $changelogname = $Project + '-changelog.csv'
    }
    process {
        if ($Topic) {
            $new_pscustobj = [PSCustomObject]@{
                'Datum'     = "$(Get-Date -Format FileDate)"
                'Changelog' = "$Topic"
            }
            $projectDirectory = Join-Path $path2projfolder $Project
            $changelogDirectory = Join-Path $projectDirectory "docs"
            $new_pscustobj |
                Export-Csv (Join-Path $changelogDirectory $changelogname) -Force -Append
        }
        else {
            $projectDirectory = Join-Path $path2projfolder $Project
            $changelogDirectory = Join-Path $projectDirectory "docs"
            $changelogPath = Join-Path $changelogDirectory $changelogname
            if (Test-Path -Path $changelogPath) {
                Import-Csv -Path $changelogPath
            }
            else {
                New-Item -Path $changelogDirectory -ItemType Directory -Force | Out-Null
                New-Item -Path $changelogPath -ItemType File -Force | Out-Null
                Write-Warning "$changelogname finns ej. Skapar $changelogname." `
                -WarningAction Continue
            }
        }
    }
}

function Get-ToDo {
    [CmdletBinding()]
    param (
        [string]$Topic,
        [ValidateSet("WRITER", "YOUTUBE", "GOOGLE", "COPILOT", "GITHUB",
        "STACKOVERFLOW", "POWERSHELL", "PYTHON", "MP4", "PDF", "URL")]
        [string]$Tag = $null,
        [switch]$EraseData
    )
    process {
        if ($EraseData.IsPresent) {
            Remove-Item "$env:USERPROFILE\todo.csv" -Force -ErrorAction SilentlyContinue
        }
        elseif ($Topic) {
            $create_csv = [PSCustomObject]@{
                'Date' = "$(Get-Date -Format FileDate)"
                'Tag'  = $Tag
                'ToDo' = $Topic
            }
            $create_csv | 
            Export-Csv "$env:USERPROFILE\todo.csv" -Force -Append
        }
        else {
            if (Test-Path -Path "$env:USERPROFILE\todo.csv") {
                Import-Csv -Path "$env:USERPROFILE\todo.csv"
            }
            else {
                
            }
        }
    }
}

function Get-PSConHelp {
    Get-PSReadlineKeyHandler -Bound | Select-Object Function, Key |
    Where-Object { $_.Function -notmatch "DigitArgument" }
}

function Get-AllHelpTopics {
    # $OutputEncoding = [console]::OutputEncoding
    # $OutputEncoding.ASCIIENCODING
    $ProgressPreference = 'SilentlyContinue'
    Get-Help about_* | Select-Object @{Name = "Help article"; 
    Expression = { $_.Name } } 
}

function Get-RandomCmdlet {
    [CmdletBinding()]
    param (
        $Num = 1 
    )
    process {
        @(Get-Alias | Select-Object @{Name = "Dagens CmdLet"; Expression = { `
            $_.DisplayName } }) | Get-Random -Count $Num 
    }
}

function Clear-TmpFolder {
    $ErrorActionPreference = 'SilentlyContinue'
    $tempPath = [System.IO.Path]::GetTempPath()
    if ($IsWindows) {
        Get-ChildItem -LiteralPath $tempPath -Force | ForEach-Object {
            Unblock-File -LiteralPath $_.FullName -ErrorAction SilentlyContinue
        }
    }
    Get-ChildItem -LiteralPath $tempPath -Force | Remove-Item -Force -Recurse
}

function Clear-VSCodeHostHistory {
    $historyPath = (Get-PSReadLineOption).HistorySavePath
    if ($historyPath -and (Test-Path -LiteralPath $historyPath)) {
        Clear-Content -LiteralPath $historyPath -Force
    }
    Clear-History
}

function Get-ShellVar {
    [CmdletBinding()]
    param (
        [switch]$EnvVar = $false
    )
    process {
        if ($EnvVar.IsPresent) {
            Get-ChildItem env: | Select-Object @{
                Name = "Environment variables"; Expression = { $_.Name } } 
        }
        else {
            Get-Variable | Select-Object @{
                Name = "PowerShell variables"; Expression = { $_.Name } }
        }
    }
}

function Get-VScodeShortcuts {
    [PSCustomObject]@{
        "Indent/Outdent"                   = "Ctrl + Å/´"
        "Maximize panel size"              = "Ctrl + Alt + Ö"
        "Debug"                            = "Ctrl+ Shift + D"
        "Debugging module"                 = "Import-Module MyModule.psm1"
        "Run script"                       = "Ctrl + F5"
        "Run selection"                    = "F8"
        "Insert snippets"                  = "Ctrl + Alt + J"
        "Open New External Terminal"       = "Ctrl + Shift + C"
        "IntelliSense"                     = "Ctrl + I"
        "Search"                           = "Ctrl + Shift + F"
        "Line comment"                     = "Ctrl + '"
        "Block comment"                    = "Shift + Alt + A"
        "Go to line"                       = "Ctrl + G"
        "Insert snippet"                   = "Ctrl + Alt + J"
        "Run VS Code in current dir"       = "code ."
        "Refactor"                         = "Ctrl + Shift + R"
        "Explorer"                         = "Ctrl + Shift + E"
        "Outline view"                     = "Alt + O"
        "Git"                              = "Ctrl + Shift + G"
        "Toggle between Light/Dark Themes" = "Ctrl + Alt + T"
    }
}

function Get-GitQuickRef {
    [PSCustomObject]@{
        'Create repositories' = 'git init', 'git clone [url]'
        'Branches'            = 'git branch [branch-name]', 'git checkout',
                                'git merge [branch]', 'git branch -d [branch-name]'
        'Synchronize changes' = 'git fetch', 'git merge', 'git push', 'git pull'
        'Make changes'        = 'git status', 'git log', 'git log --follow [file]',
                                'git show [commit]', 'git add [file]',
                                'git commit -m "[descriptive message]"'
        'GitHub skills'       = 'skills.github.com'
    }
}

function Get-VSCodeDebugShortcut {
    [PSCustomObject]@{
        "Continue / Pause" = "F5"
        "Step Over"        = "F10"
        "Step Into"        = "F11"
        "Step Out"         = "Shift + F11"
        "Restart"          = "Ctrl + Shift + F5"
        "Stop"             = "Shift + F5"
    }
}

function Get-AdminTask {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [ValidateSet("Server management", "Security", "Hardware inventory", 
            "Patching", "Print management", "Remote management",
            "Remote management (parameterName ComputerName)", "Running files",
            "List files", "Service management", "Accunts management", "Cim",
            "Process management", "Service management", "Windows Log", 
            "TCPIP management", "ZIP files", "Antivirus", "Microsoft 365", "Azure")]
        $Topic
    )
    process {
        if (Test-Path -Path "$HOME\admincmdlets.csv" -PathType Leaf) {
            $pycsvfile = Import-Csv -Path "$HOME\admincmdlets.csv"
            $pycsvfile | Select-Object $Topic -Unique -ErrorAction Ignore
        }
        else {
            Write-Error -Message '"admincmdlets.csv" finns ej.' -Category ObjectNotFound
        }
    }
}

function Get-Py3QuickRef {
    param (
        [Parameter(Mandatory)]
        [ValidateSet("Strings",	"Lists", "Tuples", "Dictionaries", "Sets",	
            "Comparisons", "Math", "Loops", "List comprehension", "Generators",
            "Functions", "Printing", "File access", "Input", "Error streams", 
            "Exceptions", "OOP", "Debugging", "JSON", "Databases", "SYS", "OS", 
            "Boilerplate", "Builtins", "Modules", "Jupyterlab shortcuts",
            "Ipython", "Ugly code", "argparse", "pathlib",	"calendar",	
            "Software design principle", "PEP8")]
        $Topic
    )
    process {
        if (Test-Path -Path "$HOME\py3quickref.csv" -PathType Leaf) {
            $pycsvfile = Import-Csv -Path "$HOME\py3quickref.csv"
            $pycsvfile | Select-Object $Topic -Unique -ErrorAction Ignore
        }
        else {
            Write-Error -Message '"py3quickref.csv" finns ej.' -Category ObjectNotFound
        }
    }
}

function Get-CimWin32Classes {
    [CmdletBinding()]
    param (
        [string]$SearchFor = "*"
    )
    process {
        Get-CimClass -ClassName win32_* | Select-Object CimClassName |
        Where-Object {$_.CimClassName -Like $SearchFor -and $_.CimClassName `
        -notlike "Win32_Perf*"}
    }
}

function Get-SysInfo {
    param (
        [switch]$TcpIp = $false
    )
    begin {
        $ProgressPreference = 'SilentlyContinue'
    }
    process {
        if ($TcpIp.IsPresent) {
            Get-ComputerInfo | Select-Object CsNetworkAdapters -ExpandProperty `
            CsNetworkAdapters | Where-Object { $_.ConnectionStatus -eq "Connected" } |
            Format-List Description, ConnectionStatus, IPAddresses, DHCPServer
        }
        else {
            Get-ComputerInfo | Select-Object @{
            Name = "Datornamn"; Expression = { $_.CsName } },
            @{Name = "Datortillverkare"; Expression = { $_.CsManufacturer } },
            @{Name = "Dator serienummer"; Expression = { $_.CsModel } },
            @{Name = "Windows-Utgåva"; Expression = { $_.WindowsProductName } },
            @{Name = "Produkt-ID"; Expression = { $_.WindowsProductId } },
            @{Name = "Windows version"; Expression = { $_.OsVersion } },
            @{Name = "Windows build"; Expression = { $_.WindowsVersion } }
            # @{Name = "BIOS"; Expression = { $_.BiosManufacturer } },
            # @{Name = "BIOS Version"; Expression = { $_.BiosName, $_.BiosVersion } }
        }
    }
}

function Get-Ps7QuickRef {
    [PSCustomObject]@{
        # Mindre viktiga reserverade ord: exit, workflow, inlineScript
        "begin"                           = " "
        "break"                           = " "
        "continue"                        = " "
        "data"                            = " "
        "do"                              = " "
        "dynamicParam"                    = " "
        "else"                            = 'else {Write "Ingen Bonus"}'
        "elseif"                          = 'elseif ($x -eq $ra) {Write "Vinst!"; break}'
        "end"                             = " "
        "filter"                          = " "
        "for"                             = 'for ($x = 1; $x -lt 11; $x++) {cat $x}'
        "foreach"                         = 'foreach ($bonus in $bonus_numbers)'
        "from"                            = " "
        "function"                        = 'function Get-Bonus {[CmdletBinding()] param ()}'
        "if"                              = 'if ($bonus -eq 777) {Write "BONUS!"; break}'
        "In"                              = " "
        "hidden"                          = " "
        "parallel"                        = " "
        "param"                           = " "
        "process"                         = " "
        "return"                          = " "
        "sequence"                        = " "
        "switch"                          = 'switch ($bonus) {777 {$bonus = 500 } } '
        "throw"                           = " "
        "trap"                            = " "
        "Until"                           = " "
        "while"                           = 'while ($x -ne (Get-Random 10))'
        "try"                             = 'try { Get-Item bonus.txt -ErrorAction Stop }'
        "catch"                           = 'catch { "Filen finns inte." }'
        "Escape codes"                    = '`n', '`f'
        "ForEach-Object"                  = '1..20 | % { Write-Host "Försök nr $_" }'
        "Expresion evaluetion"            = '$(exp)'
        "Here string"                     = "@'multiline string'@"
        'Increment value'                 = '++'
        'Decrement'                       = '--'
        'String matches'                  = '-like'
        'String matches regex'            = '-match'
        'Reference a value in collection' = '-contaians'
        'Split string'                    = '-split'
        'Join string'                     = '-join'
        'Format output'                   = '-f'
        'Array elements'                  = '$x[4..12]'
        'Last elements'                   = '$y[-1]'
        'Last 4 elements'                 = '$z[-4..-1]'
        'Index pos 1,4, and 6 through 9'  = '$arr[1,4+6..9]'
        'Array'                           = '$a = @("a", "b")'
        'Add X to array'                  = '$a += "X"'
        'Result to array'                 = '@(Get-Process)'
        'Reverse an array'                = '[array]::Reverse($x)'
        'Associative array'               = '$assoc = @{one=1 ; two=2}'
        'Ordered associative array'       = '$assoc2[ordered]@{}'
        'Add member'                      = '$assoc["three"] = 3'
        'Convert to PSCust'               = '$assoc2 = [PSCustomObject]$assoc'
        'Trim'                            = '$trim_char.ToString().Trim(".json")'
        'Sort'                            = '1..10 | Sort-Object -Descending'
        'PSCustomObject'                  = '$myObject = [PSCustomObject]@{}'
        'Add member to obj'               = '$myObject | Add-Member'
        'Remove obj'                      = '$myObject.psobject.Properties.Remove()'
        'Convert to JSON'                 = '$myObject | ConvertTo-Json > file.json'
        'Import from JSON'                = '$myO = gc file.json | ConvertFrom-Json'
        'Add member to PSCust'            = '$myO | Add-Member -MemberType NoteProperty'
        'Remove member from PSCust'       = '$myObject.psobject.properties.remove("X")'
        '[Parameter()]'                   = '[ValidateSet("X", "Y", "Z")]', 
                                            '[ValidateRange()]', '[ValidateScript({})]'
    }
}

New-Alias -Name "touch" -Value New-Item -Description "Create new file." -Force `
    -ErrorAction SilentlyContinue
Set-Location ($projfolder + ":\")
