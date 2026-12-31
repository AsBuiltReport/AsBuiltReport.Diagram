<#
.SYNOPSIS
    Creates a routing line using Graphviz point nodes.

.DESCRIPTION
    Demonstrates Add-PointLine as a shared routing path. Diagram components can
    connect to any point on the line without exposing the routing nodes as
    regular diagram objects.

.PARAMETER Path
    Output directory for generated diagram files.

.PARAMETER Format
    Output format(s) to generate; defaults to png.

.PARAMETER DraftMode
    Enables visual troubleshooting aids in generated diagrams.

.OUTPUTS
    Diagram files are written to Path in the requested format(s).

.NOTES
    Uses Add-PointLine, Add-NodeEdge, Node, and New-AbrDiagram.
#>

[CmdletBinding()]
param (
    [System.IO.FileInfo] $Path = '~\Desktop\',
    [ValidateSet('pdf', 'svg', 'png', 'dot', 'base64', 'jpg')]
    [array] $Format = @('png'),
    [bool] $DraftMode = $false
)

$OutputFolderPath = Resolve-Path -Path $Path

$Diagram = & {
    Node -Name 'BackupServer' -Attributes @{
        label     = 'Backup Server'
        shape     = 'box'
        style     = 'rounded,filled'
        fillcolor = '#DDEBF7'
    }

    Node -Name 'Repository' -Attributes @{
        label     = 'Repository'
        shape     = 'box'
        style     = 'rounded,filled'
        fillcolor = '#E2F0D9'
    }

    Add-PointLine -NodeNames 'LineStart', 'LineProxy', 'LineRepository' `
        -LineColor '#71797E' -LineWidth 2 -LineLength 3 -DraftMode:$DraftMode -Rank $true

    Add-NodeEdge -From 'BackupServer' -To 'LineProxy' `
        -EdgeStyle dashed -Arrowhead none -EdgeColor '#71797E'

    Add-NodeEdge -From 'LineRepository' -To 'Repository' `
        -EdgeStyle dashed -Arrowhead none -EdgeColor '#71797E'
}

New-AbrDiagram -InputObject $Diagram -OutputFolderPath $OutputFolderPath `
    -Format $Format -MainDiagramLabel 'Point-Node Routing Line' `
    -Filename Example20 -Direction top-to-bottom -DraftMode:$DraftMode
