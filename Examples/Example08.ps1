<#
.SYNOPSIS
    Creates a three-tier diagram containing a multi-column web server farm.

.DESCRIPTION
    Demonstrates Add-HtmlNodeTable with ColumnSize, multiple icons, metadata, and NodeObject integration.

.PARAMETER Path
    Output directory for generated diagram files.

.PARAMETER Format
    Output format(s) to generate; defaults to png.

.PARAMETER DraftMode
    Enables visual troubleshooting aids in generated diagrams.

.OUTPUTS
    Diagram files are written to Path in the requested format(s).

.NOTES
    Uses SubGraph, Add-HtmlNodeTable, Add-NodeIcon, and New-AbrDiagram. Each run writes the selected format files to Path; DraftMode enables troubleshooting borders.
#>

[CmdletBinding()]
param (
    [System.IO.FileInfo] $Path = '~\Desktop\',
    [array] $Format = @('png'),
    [bool] $DraftMode = $false
)

<#
    Starting with PowerShell v3, modules do not need to be explicitly imported.
    It is included here for clarity.
#>

# Import-Module AsBuiltReport.Diagram -Force -Verbose:$false

<#
    The diagram output is a file, so we need to specify the output folder path. In this example, $OutputFolderPath is used.
#>

$OutputFolderPath = Resolve-Path $Path

<#
    If the diagram uses custom icons, specify the path to the icons directory. This is a Graphviz requirement.
#>

$RootPath = $PSScriptRoot
[System.IO.FileInfo]$IconPath = Join-Path -Path $RootPath -ChildPath 'Icons'

<#
    The $Images variable is a hashtable containing the names of image files used in the diagram.
    The image files must be located in the directory specified by $IconPath.
    ** Image sizes should be around 100x100, 150x150 pixels for optimal display. **
#>

$script:Images = @{
    'Main_Logo' = 'AsBuiltReport.png'
    'Server' = 'Server.png'
    'ServerRedHat' = 'Linux_Server_RedHat.png'
    'ServerUbuntu' = 'Linux_Server_Ubuntu.png'
    'CPU' = 'CPU.png'
    'RAM' = 'RAM.png'
    'Cloud' = 'Cloud.png'
}

$AdditionalInfoIconType = @{
    'OS' = 'Server'
}

$WebServerIconType = @(
    'Server'
    'ServerRedHat'
    'ServerUbuntu'
)

<#
    The $MainGraphLabel variable sets the main title of the diagram.
#>

$MainGraphLabel = 'Web Application Diagram'

<#
    This section creates custom objects to hold server information, which are used to set node labels in the diagram.
#>

$AppServerInfo = [PSCustomObject][ordered]@{
    'OS' = 'Windows Server'
    'Version' = '2019'
    'Build' = '17763.3163'
    'Edition' = 'Datacenter'
}

$DBServerInfo = [PSCustomObject][ordered]@{
    'OS' = 'Oracle Server'
    'Version' = '8'
    'Build' = '8.2'
    'Edition' = 'Enterprise'
}

$example8 = & {
    <#
        A SubGraph allows you to group objects in a container, creating a graph within a graph.
        SubGraph, Node, and Edge have attributes for setting background color, label, border color, style, etc.
        (SubGraph is a reserved word in the PSGraph module)
        https://psgraph.readthedocs.io/en/latest/Command-SubGraph/
    #>

    SubGraph 3tier -Attributes @{Label = '3 Tier Concept'; fontsize = 22; penwidth = 1.5; labelloc = 't'; style = 'dashed,rounded'; color = 'darkgray' } {

        $WebServerFarm = @(
            @{
                Name = 'Web-Server-01';
                AdditionalInfo = [PSCustomObject][ordered]@{
                    'OS' = 'Redhat Linux'
                    'Version' = '10'
                    'Build' = '10.1'
                    'Edition' = 'Enterprise'
                }
            },
            @{
                Name = 'Web-Server-02';
                AdditionalInfo = [PSCustomObject][ordered]@{
                    'OS' = 'Redhat Linux'
                    'Version' = '10'
                    'Build' = '10.1'
                    'Edition' = 'Enterprise'
                }
            },
            @{
                Name = 'Web-Server-03';
                AdditionalInfo = [PSCustomObject][ordered]@{
                    'OS' = 'Ubuntu Linux'
                    'Version' = '24'
                    'Build' = '11'
                    'Edition' = 'Enterprise'
                }
            }
        )

        $WebServerAdditionalInfo = [ordered]@{
            'OS' = @($WebServerFarm | ForEach-Object { $_.AdditionalInfo.OS })
            'Version' = @($WebServerFarm | ForEach-Object { $_.AdditionalInfo.Version })
            'Build' = @($WebServerFarm | ForEach-Object { $_.AdditionalInfo.Build })
            'Edition' = @($WebServerFarm | ForEach-Object { $_.AdditionalInfo.Edition })
        }

        <#

                                _________________________________ _______________
                                |               |               |               |
                                |               |     Icon      |               |
                                |_______________|_______________|_______________|
                                |               |               |               |
                                | Web-Server-01 | Web-Server-02 | Web-Server-03 |
                                |_______________|_______________|_______________|
                                |               |               |               |
                                |   Properties  |   Properties  |   Properties  |
                                |_______________|_______________|_______________|
                                |               |               |               |
                                | Web-Server-04 | Web-Server-05 | Web-Server-06 |
                                |_______________|_______________|_______________|
                                |               |               |               |
                                |   Properties  |   Properties  |   Properties  |
                                |_______________|_______________|_______________|

            ** The $Images object and IconType "Server" must be defined earlier in the script **

            -AdditionalInfo parameter accepts a custom object with properties to display in the node label.
            -AdditionalInfoIconType maps each additional-information key to an icon type from $Images.
            -AdditionalInfoImageSizePercent controls the independent size of those row icons.
            -columnSize parameter sets the number of columns in the table layout.
            -inputObject parameter accepts an array of names for the nodes in the table.
            -Subgraph parameter creates a subgraph container around the table.
            -SubgraphLabel parameter sets the label for the subgraph container.
            -SubgraphLabelPos parameter sets the position of the subgraph label (top, bottom).
            -SubgraphTableStyle parameter sets the style of the subgraph border (dashed, rounded, solid).
            -TableBorderColor parameter sets the color of the table border.
            -TableBorder sets the thickness of the table border.
            -SubgraphLabelFontSize parameter sets the font size of the subgraph label.
            -FontSize parameter sets the font size of the node labels.
            -DraftMode parameter enables draft mode for faster rendering.
            -FontBold parameter makes the node labels bold.
            -SubgraphFontBold parameter makes the subgraph label bold.
            -NodeObject parameter outputs the node object for further manipulation if needed.
        #>

        Add-HtmlNodeTable -Name 'Web-Server-Farm' -ImagesObj $Images -inputObject $WebServerFarm.Name -iconType $WebServerIconType -ColumnSize 3 -MultiIcon -AdditionalInfo $WebServerAdditionalInfo -AdditionalInfoIconType $AdditionalInfoIconType -AdditionalInfoImageSizePercent 20 -IconPath $IconPath -Subgraph -SubgraphLabel 'Web Server Farm' -SubgraphLabelPos 'top' -SubgraphTableStyle 'dashed,rounded' -TableBorderColor 'gray' -TableBorder '1' -SubgraphLabelFontSize 20 -FontSize 18 -DraftMode:$DraftMode -FontBold -SubgraphFontBold -NodeObject


        Add-NodeIcon -Name 'App-Server-01' -AdditionalInfo $AppServerInfo -ImagesObj $Images -IconType 'Server' -Align 'Center' -FontSize 18 -DraftMode:$DraftMode -NodeObject
        Add-NodeIcon -Name 'Db-Server-01' -AdditionalInfo $DBServerInfo -ImagesObj $Images -IconType 'Server' -Align 'Center' -FontSize 18 -DraftMode:$DraftMode -NodeObject

        <#
            This section creates connections between the nodes in a hierarchical layout.
            The Add-NodeEdge cmdlet creates connections between the nodes. (Part of AsBuiltReport.Diagram module)
            https://github.com/AsBuiltReport/AsBuiltReport.Diagram
        #>

        Add-NodeEdge -From 'Web-Server-Farm' -To 'App-Server-01' -EdgeLabel 'gRPC' -EdgeColor 'black' -EdgeLabelFontSize 14 -EdgeLabelFontColor 'black' -EdgeLength 3 -EdgeThickness 3 -EdgeStyle 'dashed'
        Add-NodeEdge -From 'App-Server-01' -To 'Db-Server-01' -EdgeLabel 'SQL' -EdgeColor 'black' -EdgeLabelFontSize 14 -EdgeLabelFontColor 'black' -EdgeLength 3 -EdgeThickness 3 -EdgeStyle 'dashed'

        <#
            The Rank cmdlet is used to place nodes at the same hierarchical level.
            In this example, App-Server-01 and Db-Server-01 are aligned horizontally.
        #>
        Rank -Nodes 'App-Server-01', 'Db-Server-01'
    }
}

<#
    This command generates the diagram using the New-AbrDiagram cmdlet (part of AsBuiltReport.Diagram).
#>

New-AbrDiagram -InputObject $example8 -OutputFolderPath $OutputFolderPath -Format $Format -MainDiagramLabel $MainGraphLabel -Filename Example8 -LogoName 'Main_Logo' -Direction top-to-bottom -IconPath $IconPath -ImagesObj $Images -DraftMode:$DraftMode

