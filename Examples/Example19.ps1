<#
.SYNOPSIS
    Creates a compact two-node diagram using logical card icons.

.DESCRIPTION
    Demonstrates Add-NodeCard with ImagesObj/IconType, subtitles, ordered metadata, table styling, and a dashed SQL/TLS edge.

.PARAMETER Path
    Output directory for generated diagram files.

.PARAMETER Format
    Output format(s) to generate; defaults to png.

.PARAMETER DraftMode
    Enables visual troubleshooting aids in generated diagrams.

.OUTPUTS
    Diagram files are written to Path in the requested format(s).

.NOTES
    Uses Add-NodeCard, Add-NodeEdge, and New-AbrDiagram. Each run writes the selected format files to Path; DraftMode enables troubleshooting borders.
#>

[CmdletBinding()]
param (
    [System.IO.FileInfo] $Path = '~\Desktop\',
    [ValidateSet('pdf', 'svg', 'png', 'dot', 'base64', 'jpg')]
    [array] $Format = @('png'),
    [bool] $DraftMode = $false
)

$OutputFolderPath = Resolve-Path -Path $Path
$IconPath = Join-Path -Path $PSScriptRoot -ChildPath 'Icons'

$Images = @{
    Main_Logo = 'AsBuiltReport.png'
    Server    = 'Server.png'
    Database  = 'Router.png'
}

$Diagram = & {
    Add-NodeCard -Name 'Web-Server' -Label 'Web server' -Subtitle 'Linux' `
        -ImagesObj $Images -IconType Server `
        -AdditionalInfo ([ordered]@{
            Address = '10.0.0.10'
            Status  = 'Healthy'
        }) -BorderColor '#2874A6' -BackgroundColor '#EAF2F8' -NodeObject

    Add-NodeCard -Name 'Database' -Label 'Database' -Subtitle 'PostgreSQL 16' `
        -ImagesObj $Images -IconType Database `
        -AdditionalInfo ([ordered]@{
            Address = '10.0.0.20'
            Status  = 'Ready'
        }) -TableStyle DASHED -BorderColor '#7D3C98' `
        -BackgroundColor '#F5EEF8' -NodeObject

    Add-NodeEdge -From 'Web-Server' -To 'Database' -EdgeLabel 'SQL/TLS' `
        -EdgeColor '#7D3C98' -EdgeStyle dashed -EdgeThickness 2 -Arrowhead vee
}

New-AbrDiagram -InputObject $Diagram -OutputFolderPath $OutputFolderPath -Format $Format `
    -MainDiagramLabel 'Add-NodeCard Example' -Filename Example19 `
    -LogoName Main_Logo -IconPath $IconPath -ImagesObj $Images `
    -DraftMode:$DraftMode
