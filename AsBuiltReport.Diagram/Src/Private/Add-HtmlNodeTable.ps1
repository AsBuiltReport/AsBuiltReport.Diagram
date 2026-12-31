function Add-HtmlNodeTable {
    <#
    .SYNOPSIS
        Converts an array to an HTML table for Graphviz node labels, including icons.

    .DESCRIPTION
        This function takes an array and converts it into an HTML table, which can be used as a label for Graphviz nodes.
        The table can include icons and additional information for each element.

    .EXAMPLE
        # Array of String *6 Objects*
        $DCsArray = @("Server-dc-01v","Server-dc-02v","Server-dc-03v","Server-dc-04v","Server-dc-05v","Server-dc-06v")

        $Images = @{
            "Microsoft_Logo" = "Microsoft_Logo.png"
            "ForestRoot" = "Forrest_Root.png"
            "AD_LOGO_Footer" = "DMAD_Logo.png"
            "AD_DC" = "DomainController.png"
            "AD_Domain" = "ADDomain.png"
            "AD_Site" = "Site.png"
            "AD_Site_Subnet" = "SubNet.png"
            "AD_Site_Node" = "SiteNode.png"
        }

        Add-HtmlNodeTable -ImagesObj $Images -inputObject $DCsArray -Columnsize 3 -Align 'Center' -IconType "AD_DC" -MultiIcon -IconDebug $True

        ________________________________ _______________
        |               |               |               |
        |      Icon     |     Icon      |      Icon     |
        ________________________________|_______________|
        |               |               |               |
        | Server-DC-01V | Server-DC-02V | Server-DC-02V |
        ________________________________|________________
        ________________________________ _______________
        |               |               |               |
        |      Icon     |     Icon      |      Icon     |
        ________________________________|_______________|
        |               |               |               |
        | Server-DC-04V | Server-DC-05V | Server-DC-06V |
        ________________________________|________________

    .NOTES
        Version:        0.2.36
        Author:         Jonathan Colon
        Bluesky:        @jcolonfpr.bsky.social
        Github:         rebelinux

    .PARAMETER inputObject
        The array of objects to process.

    .PARAMETER Align
        Align content inside table cell. Default is 'Center'.

    .PARAMETER TableBorder
        The width of the table border line. Default is 0.

    .PARAMETER CellBorder
        The width of the table cell border. Default is 0.

    .PARAMETER CellPadding
        The padding inside the table cell. Default is 5.

    .PARAMETER CellSpacing
        The spacing between table cells. Default is 5.

    .PARAMETER FontSize
        The cell text font size. Default is 14.

    .PARAMETER FontName
        The cell text font name. Default is "Segoe Ui".

    .PARAMETER FontColor
        The text font color used inside the cell. Default is #000000.

    .PARAMETER IconType
        Node icon type. This parameter is mandatory if ImagesObj is specified.
        With -MultiIcon, provide one icon type per inputObject element to render a distinct
        image for each object. A scalar value continues to use the same image for every object.

    .PARAMETER ColumnSize
        The number of columns to split the object inside the HTML table. Default is 1.

    .PARAMETER Port
        Used inside Graphviz to modify the head or tail of an edge, so that the end attaches directly to the object. Default is "EdgeDot".

    .PARAMETER MultiIcon
        Allow to draw an icon for each table element. If not set, the table shares a single icon.
        When IconType contains multiple values, its value count must match inputObject count.
        Each element's icon cell gets its own PORT="Icon_{Element}" (in addition to the label cell's existing
        PORT="{Element}"), so an edge can be routed onto the icon specifically via Add-NodeEdge's -HeadPort/-TailPort.

    .PARAMETER ImagesObj
        Hashtable with the IconName to IconPath translation.

    .PARAMETER IconDebug
        Enable the icon debug mode.

    .PARAMETER AdditionalInfo
        Hashtable (or array of PSCustomObject/hashtable, one per inputObject element) used to add more
        information to the table elements.
        When used with -MultiIcon, each key's value must be an array with one entry per inputObject
        element (e.g. @{ 'Address Space' = @('10.3.0.0/16'); 'Role' = @('Spoke') } for a single-node
        group) - this is how a distinct value per node is supplied. A scalar (non-array) value is only

    .PARAMETER AdditionalInfoIconType
        A dictionary mapping additional information keys to icon types or image filenames.
        Values are resolved through ImagesObj; missing keys, NoIcon, or empty values render without an image.

    .PARAMETER AdditionalInfoImageSizePercent
        Sets the image size in percent (10-100) for additional information icons.
        Default is 100. If less than 100, IconPath must be provided. A scalar (non-array) value is only

    .PARAMETER IconPath
        Path to the directory containing icon image files, required when AdditionalInfoImageSizePercent is less than 100. A scalar (non-array) value is only
        appropriate for the non-MultiIcon, single-node case.

    .PARAMETER Subgraph
        Create the table that can be used as a Subgraph replacement with the hashtable inside it.

    .PARAMETER SubgraphIconType
        Allow to set the subgraph table icon. This parameter is mandatory if ImagesObj is specified.

    .PARAMETER SubgraphLabel
        Allow to set the subgraph table label.

    .PARAMETER SubgraphLabelFontsize
        Allow to set the subgraph table label font size. Default is 14.

    .PARAMETER SubgraphLabelPos
        Allow to set the subgraph label position. Valid values are 'top' and 'down'. Default is 'down'.

    .PARAMETER SubgraphTableStyle
        Allow to set a table style (ROUNDED, RADIAL, SOLID, INVISIBLE, INVIS, DOTTED, and DASHED).

    .PARAMETER TableBorderColor
        Allow to set a table border color. Default is #000000.

    .PARAMETER SubgraphIconWidth
        Allow to set a subgraph icon width.

    .PARAMETER SubgraphIconHeight
        Allow to set a subgraph icon height.

    .PARAMETER IconWidth
        Allow to set the icon width. When combined with IconHeight, the icon's table cell is fixed to that size and the image is scaled to fit.

    .PARAMETER IconHeight
        Allow to set the icon height. When combined with IconWidth, the icon's table cell is fixed to that size and the image is scaled to fit.

    .PARAMETER TableBackgroundColor
        Allow to set a table background color (Hex format EX: #FFFFFF).

    .PARAMETER CellBackgroundColor
        Allow to set a cell background color (Hex format EX: #FFFFFF).
    #>

    [CmdletBinding()]
    [OutputType([System.String])]
    param(
        [Parameter(
            Mandatory = $true,
            HelpMessage = 'Please provide input object to process'
        )]
        [string[]] $inputObject,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Please provide the Image Hashtable Object'
        )]
        [Hashtable] $ImagesObj,

        [Parameter(
            Mandatory = $true,
            HelpMessage = 'Please provide the icon type or icon type array'
        )]
        [ValidateScript({
                if ($ImagesObj) {
                    $true
                } else {
                    throw 'ImagesObj table needed if IconType option is especified.'
                }
            })]
        [string[]] $iconType,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the text align'
        )]
        [string] $Align = 'Center',

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the width of the html table border'
        )]
        [int] $TableBorder = 0,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the width of the html cell border'
        )]
        [int] $CellBorder = 0,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the padding of the html cell border'
        )]
        [int] $CellPadding = 5,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the spacing of the html cell border'
        )]
        [int] $CellSpacing = 5,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'The cell text font size'
        )]
        [int] $FontSize = 14,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'The cell text font name'
        )]
        [string] $FontName = 'Segoe Ui',

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'The cell text font color'
        )]
        [string] $FontColor = '#000000',

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font bold'
        )]
        [switch] $FontBold,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font italic'
        )]
        [switch] $FontItalic,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font underline'
        )]
        [switch] $FontUnderline,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font overline'
        )]
        [switch] $FontOverline,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font subscript'
        )]
        [switch] $FontSubscript,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font superscript'
        )]
        [switch] $FontSuperscript,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font strikethrough'
        )]
        [switch] $FontStrikeThrough,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'This value is used to specified a int used to split the object inside the HTML table'
        )]
        [int] $ColumnSize = 1,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Used inside Graphviz to modify the head or tail of an edge, so that the end attaches directly to the object'
        )]
        [string] $Port = 'EdgeDot',

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Used inside Graphviz to modify the head or tail of an edge, so that the end attaches directly to the object'
        )]
        [string] $SubgraphPort = 'EdgeDot',

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'This value enable the option to assign a unique icon per node object'
        )]
        [Switch]$MultiIcon,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Enable the icon debug mode'
        )]
        [Alias('DraftMode')]
        [bool] $IconDebug,

        [Parameter(
            ParameterSetName = 'AdditionalInfo',
            Mandatory = $false,
            HelpMessage = 'Hashtable used to add more information to the table elements'
        )]
        [Alias('AditionalInfo', 'RowsOrdered', 'Rows', 'AditionalInfoOrdered')]
        $AdditionalInfo,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'A dictionary mapping additional information keys to icon types or image filenames.'
        )]
        [System.Collections.IDictionary] $AdditionalInfoIconType = @{},

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Set the additional information image size in percent (100% is default)'
        )]
        [ValidateRange(10, 100)]
        [int] $AdditionalInfoImageSizePercent = 100,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Path to the directory containing icon image files.'
        )]
        [string] $IconPath,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Create the table with that can be used as a Subgraph replacement with the hashtable inside it'
        )]
        [Switch]$Subgraph,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the subgraph table icon'
        )]
        [ValidateScript({
                if ($ImagesObj) {
                    $true
                } else {
                    throw 'ImagesObj table needed if SubgraphIconType option is especified.'
                }
            })]
        [string]$SubgraphIconType,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the subgraph table label'
        )]
        [string]$SubgraphLabel,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'The cell text font name'
        )]
        [string] $SubgraphFontName = 'Segoe Ui',

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the subgraph table label font size'
        )]
        [int]$SubgraphLabelFontSize = 14,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the subgraph table label font size'
        )]
        [string]$SubgraphLabelFontColor = '#000000',

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font bold'
        )]
        [switch] $SubgraphFontBold,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font italic'
        )]
        [switch] $SubgraphFontItalic,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font underline'
        )]
        [switch] $SubgraphFontUnderline,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font overline'
        )]
        [switch] $SubgraphFontOverline,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font subscript'
        )]
        [switch] $SubgraphFontSubscript,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font superscript'
        )]
        [switch] $SubgraphFontSuperscript,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the font strikethrough'
        )]
        [switch] $SubgraphFontStrikeThrough,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the subgraph label'
        )]
        [ValidateSet('top', 'down')]
        [string]$SubgraphLabelPos = 'top',

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set a table style (ROUNDED, RADIAL, SOLID, INVISIBLE, INVIS, DOTTED, and DASHED)'
        )]
        [string]$SubgraphTableStyle = 'SOLID',

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set a table border color'
        )]
        [string]$TableBorderColor = '#FFFFFF',

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set a subgraph icon width'
        )]
        [string] $SubgraphIconWidth,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set a subgraph icon height'
        )]
        [string] $SubgraphIconHeight,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the icon width'
        )]
        [string] $IconWidth,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the icon height'
        )]
        [string] $IconHeight,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set a table background color'
        )]
        [string] $TableBackgroundColor = '#FFFFFF',

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set a cell background color'
        )]
        [string] $CellBackgroundColor = '#FFFFFF',

        [Parameter(
            Mandatory,
            HelpMessage = 'Specifies the name of the node.'
        )]
        [String]$Name,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Allow to set the text align'
        )]
        [ValidateScript({
                if ($Name) {
                    $true
                } else {
                    throw 'Name parameter is required when NodeObject is set.'
                }
            })]
        [switch] $NodeObject,

        [Parameter(
            Mandatory = $false,
            HelpMessage = 'Additional Graphviz attributes to add to the node (e.g., style=filled,color=lightgrey)'
        )]
        [hashtable] $GraphvizAttributes = @{}
    )

    if ($iconType.Count -gt 1 -and $iconType.Count -ne $inputObject.Count) {
        throw "IconType must contain one value per inputObject element when multiple icon types are specified. Received $($iconType.Count) icon types for $($inputObject.Count) objects."
    }

    if ($inputObject.Count -le 1) {
        $Group = $inputObject
    } else {
        $Group = Split-ArrayElement -inArray $inputObject -size $columnSize
    }

    if ($AdditionalInfo) {
        $RowsGroupHTs = @()
        $isPSCustomObj = $AdditionalInfo.GetType().Name -eq 'PSCustomObject' -or
        ($AdditionalInfo.GetType().Name -eq 'Object[]' -and $AdditionalInfo[0].GetType().Name -eq 'PSCustomObject')

        $Filter = if ($isPSCustomObj) {
            $AdditionalInfo | ForEach-Object { $_.PSObject.Properties.name } | Select-Object -Unique
        } else {
            $AdditionalInfo.keys | Select-Object -Unique
        }

        # Tracks whether any AdditionalInfo value is array-typed (the shape MultiIcon uses to carry
        # one value per group element), so rendering below can route array-valued rows through the
        # Split-ArrayElement branch instead of the single-scalar-value branches, which stringify a
        # wrapped array as its .NET type name (e.g. "System.Object[]") rather than its contents.
        $AdditionalInfoHasArrayValues = $false

        foreach ($RepoObj in $Filter) {
            $RepoObjValue = $AdditionalInfo.$RepoObj
            if ($RepoObjValue -is [array]) {
                $AdditionalInfoHasArrayValues = $true
            }
            $RowsGroupHTs += @{ $RepoObj = $RepoObjValue }
        }
    }

    $FormatAdditionalInfoCell = {
        param(
            [string] $Key,
            [string] $Value
        )

        $content = '{0}: {1}' -f $Key, $Value
        $imageSource = $null
        $hasConfiguredImage = $AdditionalInfoIconType.Contains($Key)

        if ($hasConfiguredImage) {
            $configuredIconType = [string] $AdditionalInfoIconType[$Key]
            if (-not [string]::IsNullOrWhiteSpace($configuredIconType) -and $configuredIconType -notlike 'NoIcon') {
                $imageSource = if ($ImagesObj.ContainsKey($configuredIconType) -and $ImagesObj[$configuredIconType]) {
                    [string] $ImagesObj[$configuredIconType]
                } else {
                    $configuredIconType
                }
            }
        } else {
            $imageMatch = [regex]::Match($Value, '(?i)\[image:\s*(?<source>[^\]]+?)\]')
            if ($imageMatch.Success) {
                $imageSource = $imageMatch.Groups['source'].Value.Trim()
                $content = '{0}: {1}' -f $Key, ([regex]::Replace($Value, '(?i)\[image:\s*[^\]]+?\]', '').Trim())
            }
        }

        if (-not $imageSource) {
            return '<TD ALIGN="{0}" colspan="1"><FONT POINT-SIZE="{1}">{2}</FONT></TD>' -f $Align, $FontSize, $content
        }

        if ($IconDebug) {
            $imageCell = '<TD BGCOLOR="#FFCCCC" ALIGN="{0}"><FONT FACE="{1}" Color="{2}" POINT-SIZE="{3}">{4}</FONT></TD>' -f $Align, $FontName, $FontColor, $FontSize, $imageSource
        } else {
            $imageSize = $null
            if ($AdditionalInfoImageSizePercent -lt 100) {
                if (-not $IconPath) {
                    throw 'IconPath is required when AdditionalInfoImageSizePercent is less than 100.'
                }
                $imageSize = Get-ImagePercent -ImageInput (Join-Path -Path $IconPath -Child $imageSource) -Percent $AdditionalInfoImageSizePercent
            }

            if ($imageSize) {
                $imageCell = '<TD ALIGN="{0}" FIXEDSIZE="true" WIDTH="{1}" HEIGHT="{2}"><IMG SRC="{3}"/></TD>' -f $Align, $imageSize.Width, $imageSize.Height, $imageSource
            } else {
                $imageCell = '<TD ALIGN="{0}"><IMG SRC="{1}"/></TD>' -f $Align, $imageSource
            }
        }

        $cellSpacing = if ($hasConfiguredImage) { 5 } else { 0 }
        $cellSeparator = if ($hasConfiguredImage) { '<TD WIDTH="5"></TD>' } else { '' }
        return '<TD ALIGN="{0}" colspan="1"><TABLE BORDER="0" CELLBORDER="0" CELLSPACING="{1}" CELLPADDING="0"><TR>{2}{3}<TD ALIGN="{0}"><FONT POINT-SIZE="{4}">{5}</FONT></TD></TR></TABLE></TD>' -f $Align, $cellSpacing, $imageCell, $cellSeparator, $FontSize, $content
    }

    $FontBold = $true

    if ($ImagesObj) {
        if ($iconType.Count -gt 1) {
            $Icon = @()
            foreach ($i in $iconType) {
                if ($ImagesObj[$i]) {
                    $Icon += $ImagesObj[$i]
                } else {
                    $Icon += $ImagesObj['No_Icon']
                }
            }
            $iconGroup = Split-ArrayElement -inArray $Icon -size $columnSize
        } else {
            if ($ImagesObj[$iconType[0]]) {
                $Icon = $ImagesObj[$iconType[0]]
            } else { $Icon = $null }
            $iconGroup = $Icon
        }
    }

    if ($SubgraphIconType) {
        if ($ImagesObj[$SubgraphIconType]) {
            $SubgraphIcon = $ImagesObj[$SubgraphIconType]
        } else { $SubgraphIcon = $null }
    }

    $fontParams = @{
        FontSize = $FontSize
        FontColor = $FontColor
        FontBold = $FontBold
        FontItalic = $FontItalic
        FontUnderline = $FontUnderline
        FontName = $FontName
        FontSubscript = $FontSubscript
        FontSuperscript = $FontSuperscript
        FontStrikeThrough = $FontStrikeThrough
        FontOverline = $FontOverline
    }

    $Number = 0
    $iconNumber = 0

    if ($Icon) {
        if ($IconDebug) {
            if ($MultiIcon) {
                while ($Number -ne $Group.Count) {
                    $TDIconNumber = 0
                    foreach ($Element in $Group[$Number]) {
                        $TDIconMatch = if ($Icon.Count -eq 1) { $Icon } else { $iconGroup[$Number][$TDIconNumber] }
                        $TDICON += '<TD PORT="Icon_{0}" bgcolor="#FFCCCC" ALIGN="{1}" colspan="1"><FONT FACE="{2}" Color="{3}" POINT-SIZE="{4}">{5}</FONT></TD>' -f $Element, $Align, $FontName, $FontColor, $FontSize, $TDIconMatch

                        $TDIconNumber++
                    }
                    $TR += '<TR>{0}</TR>' -f $TDICON
                    $TDICON = ''

                    foreach ($Element in $Group[$Number]) {
                        $FormattedName = Format-HtmlFontProperty @fontParams -Text $Element

                        $TDName += '<TD PORT="{0}" ALIGN="{1}" colspan="1">{2}</TD>' -f $Element, $Align, $FormattedName
                    }
                    $TR += '<TR>{0}</TR>' -f $TDName
                    $TDName = ''

                    if ($AdditionalInfo) {
                        if ((-not $AdditionalInfoHasArrayValues) -and ($RowsGroupHTs.Keys.Count -le 1 ) -and ($RowsGroupHTs.Values.Count -le 1) -and ($inputObject.Count -le 1)) {
                            # $RowsGroupHT is Single key with Single Values
                            #  Keys: Path - Values: C:\Backup
                            #
                            foreach ($Element in $RowsGroupHTs[$Number]) {
                                $TDInfo += & $FormatAdditionalInfoCell ([string]$Element.Keys) ([string]$Element.values)
                            }

                            $TR += '<TR>{0}</TR>' -f $TDInfo
                            $TDInfo = ''
                        } elseif ((-not $AdditionalInfoHasArrayValues) -and ($RowsGroupHTs.Keys.Count -gt 1) -and ($RowsGroupHTs.Values.Count -gt 1) -and ($inputObject.Count -le 1)) {
                            # $RowsGroupHT is Multiple key and each key have a Single Values
                            #       Keys:        Values:
                            #       Path:          C:\Backup
                            #       OBjStor:       True$RowsGroupHTs$RowsGroupHTs
                            #

                            foreach ($RowsGroupHT in $RowsGroupHTs) {
                                foreach ($Element in $RowsGroupHT) {
                                    $TDInfo += & $FormatAdditionalInfoCell ([string]$Element.Keys) ([string]$Element.Values)
                                }
                                $TR += '<TR>{0}</TR>' -f $TDInfo
                                $TDInfo = ''
                            }

                        } else {
                            # $RowsGroupHT is Single key and each key have Multiple Values
                            #  Keys: Path - Values: {C:\Backup, F:\Backup}
                            #
                            foreach ($RowsGroupHT in $RowsGroupHTs) {
                                $RowsGroup = Split-ArrayElement -inArray @($RowsGroupHT.GetEnumerator() | ForEach-Object { $_.value }) -size $columnSize
                                foreach ($Element in $RowsGroup[$Number]) {
                                    $TDInfo += & $FormatAdditionalInfoCell ([string]$RowsGroupHT.Keys) ([string]$Element)
                                }
                                $TR += '<TR>{0}</TR>' -f $TDInfo
                                $TDInfo = ''
                            }
                        }
                    }

                    $Number++
                }
            } else {

                if ($Icon.Count -eq 1) {
                    $TDICONMatch = $Icon
                } else {
                    $TDICONMatch = $Icon[0]
                }

                $TDICON += '<TD bgcolor="#FFCCCC" ALIGN="{0}" colspan="{1}"><FONT FACE="{2}" Color="{3}" POINT-SIZE="{4}">{5}</FONT></TD>' -f $Align, $inputObject.Count, $FontName, $FontColor, $FontSize, $TDICONMatch

                $TR += '<TR>{0}</TR>' -f $TDICON

                while ($Number -ne $Group.Count) {
                    foreach ($Element in $Group[$Number]) {
                        $FormattedName = Format-HtmlFontProperty @fontParams -Text $Element

                        $TDName += '<TD PORT="{0}" ALIGN="{1}" colspan="1">{2}</TD>' -f $Element, $Align, $FormattedName
                    }

                    $TR += '<TR>{0}</TR>' -f $TDName

                    $TDName = ''

                    if ($AdditionalInfo) {
                        if ((-not $AdditionalInfoHasArrayValues) -and ($RowsGroupHTs.Keys.Count -le 1 ) -and ($RowsGroupHTs.Values.Count -le 1) -and ($inputObject.Count -le 1)) {
                            # $RowsGroupHT is Single key with Single Values
                            #  Keys: Path - Values: C:\Backup
                            #
                            foreach ($Element in $RowsGroupHTs[$Number]) {
                                $TDInfo += & $FormatAdditionalInfoCell ([string]$Element.Keys) ([string]$Element.values)
                            }

                            $TR += '<TR>{0}</TR>' -f $TDInfo
                            $TDInfo = ''
                        } elseif ((-not $AdditionalInfoHasArrayValues) -and ($RowsGroupHTs.Keys.Count -gt 1) -and ($RowsGroupHTs.Values.Count -gt 1) -and ($inputObject.Count -le 1)) {
                            # $RowsGroupHT is Multiple key and each key have a Single Values
                            #       Keys:        Values:
                            #       Path:          C:\Backup
                            #       OBjStor:       True
                            #
                            foreach ($RowsGroupHT in $RowsGroupHTs) {
                                foreach ($Element in $RowsGroupHT) {
                                    $TDInfo += & $FormatAdditionalInfoCell ([string]$Element.Keys) ([string]$Element.Values)
                                }
                                $TR += '<TR>{0}</TR>' -f $TDInfo
                                $TDInfo = ''
                            }

                        } else {
                            # $RowsGroupHT is Single key and each key have Multiple Values
                            #  Keys: Path - Values: {C:\Backup, F:\Backup}
                            #
                            foreach ($RowsGroupHT in $RowsGroupHTs) {
                                $RowsGroup = Split-ArrayElement -inArray @($RowsGroupHT.GetEnumerator() | ForEach-Object { $_.value }) -size $columnSize
                                foreach ($Element in $RowsGroup[$Number]) {
                                    $TDInfo += & $FormatAdditionalInfoCell ([string]$RowsGroupHT.Keys) ([string]$Element)
                                }
                                $TR += '<TR>{0}</TR>' -f $TDInfo
                                $TDInfo = ''
                            }
                        }
                    }
                    $Number++
                }
            }
        } else {
            $IconSizeAttr = if ($IconWidth -and $IconHeight) { ' fixedsize="true" width="{0}" height="{1}"' -f $IconWidth, $IconHeight } else { '' }
            if ($MultiIcon) {
                while ($Number -ne $Group.Count) {
                    if ($Icon.Count -gt 1) {
                        foreach ($Element in $Group[$Number]) {
                            $TDICON += '<TD PORT="Icon_{0}" ALIGN="{1}" colspan="1"{2}><img src="{3}"/></TD>' -f $Element, $Align, $IconSizeAttr, $Icon[$iconNumber]
                            $iconNumber++
                        }
                    } else {
                        foreach ($Element in $Group[$Number]) {
                            $TDICON += '<TD PORT="Icon_{0}" ALIGN="{1}" colspan="1"{2}><img src="{3}"/></TD>' -f $Element, $Align, $IconSizeAttr, $Icon
                        }
                    }
                    $TR += '<TR>{0}</TR>' -f $TDICON
                    $TDICON = ''

                    foreach ($Element in $Group[$Number]) {
                        # Format the name with the specified font properties
                        $FormattedName = Format-HtmlFontProperty @fontParams -Text $Element

                        if ($CellBackgroundColor) {
                            $TDName += '<TD BGCOLOR="{0}" PORT="{1}" ALIGN="{2}" colspan="1">{3}</TD>' -f $CellBackgroundColor, $Element, $Align, $FormattedName
                        } else {
                            $TDName += '<TD PORT="{0}" ALIGN="{1}" colspan="1">{2}</TD>' -f $Element, $Align, $FormattedName
                        }
                    }
                    $TR += '<TR>{0}</TR>' -f $TDName
                    $TDName = ''

                    if ($AdditionalInfo) {
                        if ((-not $AdditionalInfoHasArrayValues) -and ($RowsGroupHTs.Keys.Count -le 1 ) -and ($RowsGroupHTs.Values.Count -le 1) -and ($inputObject.Count -le 1)) {
                            # $RowsGroupHT is Single key with Single Values
                            #  Keys: Path - Values: C:\Backup
                            #
                            foreach ($Element in $RowsGroupHTs[$Number]) {
                                $TDInfo += & $FormatAdditionalInfoCell ([string]$Element.Keys) ([string]$Element.values)
                            }

                            $TR += '<TR>{0}</TR>' -f $TDInfo
                            $TDInfo = ''
                        } elseif ((-not $AdditionalInfoHasArrayValues) -and ($RowsGroupHTs.Keys.Count -gt 1) -and ($RowsGroupHTs.Values.Count -gt 1) -and ($inputObject.Count -le 1)) {
                            # $RowsGroupHT is Multiple key and each key have a Single Values
                            #       Keys:          Values:
                            #       Path:          C:\Backup
                            #       OBjStor:       True
                            #

                            foreach ($RowsGroupHT in $RowsGroupHTs) {
                                foreach ($Element in $RowsGroupHT) {
                                    $TDInfo += & $FormatAdditionalInfoCell ([string]$Element.Keys) ([string]$Element.Values)
                                }
                                $TR += '<TR>{0}</TR>' -f $TDInfo
                                $TDInfo = ''
                            }

                        } else {
                            # $RowsGroupHT is Single key and each key have Multiple Values
                            #  Keys: Path - Values: {C:\Backup, F:\Backup}
                            #
                            foreach ($RowsGroupHT in $RowsGroupHTs) {
                                $RowsGroup = Split-ArrayElement -inArray @($RowsGroupHT.GetEnumerator() | ForEach-Object { $_.value }) -size $columnSize
                                foreach ($Element in $RowsGroup[$Number]) {
                                    $TDInfo += & $FormatAdditionalInfoCell ([string]$RowsGroupHT.Keys) ([string]$Element)
                                }
                                $TR += '<TR>{0}</TR>' -f $TDInfo
                                $TDInfo = ''
                            }
                        }
                    }

                    $Number++
                }
            } else {

                $TDICONMatch = if ($Icon.Count -eq 1) { $Icon } else { $Icon[0] }
                $TDICON += '<TD ALIGN="{0}" colspan="{1}"{2}><img src="{3}"/></TD>' -f $Align, $inputObject.Count, $IconSizeAttr, $TDICONMatch

                $TR += '<TR>{0}</TR>' -f $TDICON

                while ($Number -ne $Group.Count) {
                    foreach ($Element in $Group[$Number]) {
                        # Format the name with the specified font properties
                        $FormattedName = Format-HtmlFontProperty @fontParams -Text $Element

                        if ($CellBackgroundColor) {
                            $TDName += '<TD BGCOLOR="{0}" PORT="{1}" ALIGN="{2}" colspan="1">{3}</TD>' -f $CellBackgroundColor, $Element, $Align, $FormattedName
                        } else {
                            $TDName += '<TD PORT="{0}" ALIGN="{1}" colspan="1">{2}</TD>' -f $Element, $Align, $FormattedName
                        }
                    }
                    $TR += '<TR>{0}</TR>' -f $TDName
                    $TDName = ''

                    if ($AdditionalInfo) {
                        if ((-not $AdditionalInfoHasArrayValues) -and ($RowsGroupHTs.Keys.Count -le 1 ) -and ($RowsGroupHTs.Values.Count -le 1) -and ($inputObject.Count -le 1)) {
                            # $RowsGroupHT is Single key with Single Values
                            #  Keys: Path - Values: C:\Backup
                            #
                            foreach ($Element in $RowsGroupHTs[$Number]) {
                                $TDInfo += & $FormatAdditionalInfoCell ([string]$Element.Keys) ([string]$Element.values)
                            }

                            $TR += '<TR>{0}</TR>' -f $TDInfo
                            $TDInfo = ''
                        } elseif ((-not $AdditionalInfoHasArrayValues) -and ($RowsGroupHTs.Keys.Count -gt 1) -and ($RowsGroupHTs.Values.Count -gt 1) -and ($inputObject.Count -le 1)) {
                            # $RowsGroupHT is Multiple key and each key have a Single Values
                            #  Keys:        Values:
                            #       Path:          C:\Backup
                            #       OBjStor:       True
                            #

                            foreach ($RowsGroupHT in $RowsGroupHTs) {
                                foreach ($Element in $RowsGroupHT) {
                                    $TDInfo += & $FormatAdditionalInfoCell ([string]$Element.Keys) ([string]$Element.Values)
                                }
                                $TR += '<TR>{0}</TR>' -f $TDInfo
                                $TDInfo = ''
                            }

                        } else {
                            # $RowsGroupHT is Single key and each key have Multiple Values
                            #  Keys: Path - Values: {C:\Backup, F:\Backup}
                            #
                            foreach ($RowsGroupHT in $RowsGroupHTs) {
                                $RowsGroup = Split-ArrayElement -inArray @($RowsGroupHT.GetEnumerator() | ForEach-Object { $_.value }) -size $columnSize
                                foreach ($Element in $RowsGroup[$Number]) {
                                    $TDInfo += & $FormatAdditionalInfoCell ([string]$RowsGroupHT.Keys) ([string]$Element)
                                }
                                $TR += '<TR>{0}</TR>' -f $TDInfo
                                $TDInfo = ''
                            }
                        }
                    }
                    $Number++
                }
            }
        }
    } else {
        throw "Error: $IconType IconType not found in Images object"

    }

    # This part set the capability to emulate Graphviz Subgraph
    if ($Subgraph) {
        $subgraphFontParams = @{
            FontSize = $SubgraphLabelFontSize
            FontColor = $SubgraphLabelFontColor
            FontBold = $SubgraphFontBold
            FontItalic = $SubgraphFontItalic
            FontUnderline = $SubgraphFontUnderline
            FontName = $SubgraphFontName
            FontSubscript = $SubgraphFontSubscript
            FontSuperscript = $SubgraphFontSuperscript
            FontStrikeThrough = $SubgraphFontStrikeThrough
            FontOverline = $SubgraphFontOverline
        }
        $FormattedSubGraphLabel = Format-HtmlFontProperty @subgraphFontParams -Text $SubGraphLabel

        if ($SubgraphIcon) {
            if ($IconDebug) {
                $TDSubgraphIcon = '<TD PORT="{0}" bgcolor="#FFCCCC" ALIGN="{1}" colspan="{2}"><FONT FACE="{3}" Color="{4}" POINT-SIZE="{5}"><B>{6}</B></FONT></TD>' -f $SubgraphPort, $Align, $columnSize, $FontName, $FontColor, $SubgraphLabelFontSize, $SubGraphIcon
            } elseif ($SubgraphIconWidth -and $SubgraphIconHeight) {
                $TDSubgraphIcon = '<TD PORT="{0}" ALIGN="{1}" colspan="{2}" fixedsize="true" width="{3}" height="{4}"><IMG src="{5}"></IMG></TD>' -f $SubgraphPort, $Align, $columnSize, $SubGraphIconWidth, $SubGraphIconHeight, $SubGraphIcon
            } else {
                $TDSubgraphIcon = '<TD PORT="{0}" ALIGN="{1}" colspan="{2}" fixedsize="true" width="40" height="40"><IMG src="{3}"></IMG></TD>' -f $SubgraphPort, $Align, $columnSize, $SubGraphIcon
            }

            $TDSubgraph = '<TD ALIGN="{0}" colspan="{1}">{2}</TD>' -f $Align, $columnSize, $FormattedSubGraphLabel

            if ($SubgraphLabelPos -eq 'down') {
                $TR += '<TR>{0}</TR>' -f $TDSubgraphIcon
                $TR += '<TR>{0}</TR>' -f $TDSubgraph
            } else {
                $TRTemp += '<TR>{0}</TR>' -f $TDSubgraphIcon
                $TRTemp += '<TR>{0}</TR>' -f $TDSubgraph
                $TRTemp += $TR
                $TR = $TRTemp
            }
        } else {
            if ($IconDebug) {
                $TDSubgraph = '<TD PORT="{0}" bgcolor="#FFCCCC" ALIGN="{1}" colspan="{2}"><FONT FACE="{3}" POINT-SIZE="{4}" Color="{5}"><B>{6}</B></FONT></TD>' -f $SubgraphPort, $Align, $columnSize, $FontName, $SubgraphLabelFontSize, $FontColor, [string]$SubgraphLabel
            } else {
                $TDSubgraph = '<TD PORT="{0}" ALIGN="{1}" colspan="{2}">{3}</TD>' -f $SubgraphPort, $Align, $columnSize, $FormattedSubGraphLabel
            }

            if ($SubgraphLabelPos -eq 'down') {
                $TR += '<TR>{0}</TR>' -f $TDSubgraph
            } else {
                $TRTemp = '<TR>{0}</TR>' -f $TDSubgraph
                $TRTemp += $TR
                $TR = $TRTemp
            }
        }
    }

    if ($IconDebug) {
        $HTML = Format-HtmlTable -Port $Port -TableBackgroundColor $TableBackgroundColor -TableStyle $SubgraphTableStyle -TableBorderColor 'red' -CellSpacing $CellSpacing -CellPadding $CellPadding -TableRowContent $TR

        Format-NodeObject -Name $Name -HtmlObject $HTML -GraphvizAttributes $GraphvizAttributes -AsHtml:(-not $NodeObject)
    } else {
        $HTML = Format-HtmlTable -Port $Port -TableBackgroundColor $TableBackgroundColor -TableStyle $SubgraphTableStyle -TableBorderColor $TableBorderColor -CellSpacing $CellSpacing -CellPadding $CellPadding -TableRowContent $TR -TableBorder $TableBorder -CellBorder $CellBorder

        Format-NodeObject -Name $Name -HtmlObject $HTML -GraphvizAttributes $GraphvizAttributes -AsHtml:(-not $NodeObject)
    }
}
