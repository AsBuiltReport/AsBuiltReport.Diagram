$Script:ModuleName = 'AsBuiltReport.Diagram.psd1'
$Script:TestsFolder = Split-Path -Parent $MyInvocation.MyCommand.Path
$Script:ProjectRoot = Split-Path -Parent $TestsFolder
$Script:ModuleRoot = Join-Path -Path ("$ProjectRoot{0}AsBuiltReport.Diagram{0}" -f [System.IO.Path]::DirectorySeparatorChar) -ChildPath $ModuleName
$Script:ModuleManifestPath = Join-Path -Path $Script:ModuleRoot -ChildPath ('{0}.psd1' -f $Script:ModuleName)
$Script:PrivateFolder = Join-Path -Path ("$ProjectRoot{0}AsBuiltReport.Diagram{0}" -f [System.IO.Path]::DirectorySeparatorChar) -ChildPath ('Src{0}Private' -f [System.IO.Path]::DirectorySeparatorChar)
$Script:PublicFolder = Join-Path -Path ("$ProjectRoot{0}AsBuiltReport.Diagram{0}" -f [System.IO.Path]::DirectorySeparatorChar) -ChildPath ('Src{0}Public' -f [System.IO.Path]::DirectorySeparatorChar)
$Script:GraphvizPath = switch ($PSVersionTable.Platform) {
    'Unix' {
        & {
            if (Test-Path -Path '/usr/bin/dot') {
                '/usr/bin/dot'
            } elseif (Test-Path -Path '/bin/dot') {
                '/bin/dot'
            } elseif (Test-Path -Path '/usr/local/bin/dot') {
                '/usr/local/bin/dot'
            } elseif (Test-Path -Path '/opt/homebrew/bin/dot') {
                '/opt/homebrew/bin/dot'
            } elseif (Test-Path -Path '/opt/local/bin/dot') {
                '/opt/local/bin/dot'
            } else {
                throw "Graphviz 'dot' executable not found in standard Unix paths. Please install Graphviz."
            }
        }
    }
    default { Join-Path -Path $ProjectRoot -ChildPath 'AsBuiltReport.Diagram\Tools\Graphviz\bin\dot.exe' }
}

Write-Host "Graphviz Path: $GraphvizPath" -ForegroundColor Cyan

switch ($PSVersionTable.PSEdition) {
    'Core' {
        if ($IsMacOS) {
            $architecture = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture

            if ($architecture -in @('Arm64', 'Arm')) {
                Write-Verbose 'Architecture: ARM (Apple Silicon)'
                $CoreAssemblyPath = "$assemblyRoot{0}Core{0}mac-osx{0}osx-arm64{0}AbrDiagrammer.dll" -f $separator
            } elseif ($architecture -in @('X64', 'X86')) {
                Write-Verbose 'Architecture: x86 (Intel)'
                $CoreAssemblyPath = "$assemblyRoot{0}Core{0}mac-osx{0}osx-x64{0}AbrDiagrammer.dll" -f $separator
            } else {
                throw "Unsupported macOS architecture '$architecture'. Supported architectures: Arm64, X64, X86."
            }
        } elseif ($IsLinux) {
            Write-Verbose 'Architecture: Linux x64'
            $CoreAssemblyPath = "$assemblyRoot{0}Core{0}linux-x64{0}AbrDiagrammer.dll" -f $separator
        } elseif ($IsWindows) {
            Write-Verbose 'Architecture: Windows x64'
            $CoreAssemblyPath = "$assemblyRoot{0}Core{0}windows-x64{0}AbrDiagrammer.dll" -f $separator
        } else {
            throw 'Unable to determine a supported platform for the Core PowerShell edition.'
        }
        Import-Module $Script:CoreAssemblyPath
    }
    'Desktop' {
        $Script:DesktopAssemblyPath = "$ProjectRoot{0}AsBuiltReport.Diagram{0}Src{0}Bin{0}Assemblies{0}net48{0}AbrDiaConvertImageToPDF.dll" -f [System.IO.Path]::DirectorySeparatorChar
        if (-not (Test-Path -Path $Script:DesktopAssemblyPath)) {
            throw "Required assembly not found: '$Script:DesktopAssemblyPath'. Please build the project before running tests (e.g. run MSBuild or Visual Studio build targeting net48)."
        }
        Import-Module $Script:DesktopAssemblyPath
    }
    default {
        @()
    }
}

if (-not (Get-Module $ModuleName)) {
    Import-Module $ModuleRoot -Force
}

function Test-AbrBase64 {
    param([string]$String)
    process {
        try {
            # Attempt to decode the string. If successful, it's valid Base64.
            [System.Convert]::FromBase64String($String) | Out-Null
            $true
        } catch {
            # If an exception occurs, it's not valid Base64.
            $false
        }
    }
}