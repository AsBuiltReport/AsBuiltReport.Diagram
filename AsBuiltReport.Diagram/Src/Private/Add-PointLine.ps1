function Add-PointLine {
    <#
    .SYNOPSIS
        Creates a multi-segment line using Graphviz point nodes.

    .DESCRIPTION
        Creates an ordered chain of point-shaped nodes and connects each adjacent
        node with an edge. The point nodes can be used as routing anchors for
        connecting diagram components to a shared line.

    .PARAMETER NodeNames
        Ordered names for the point nodes. At least two names are required.

    .PARAMETER LineStyle
        Graphviz style applied to each segment.

    .PARAMETER LineColor
        Color applied to each segment and point node.

    .PARAMETER LineWidth
        Width applied to each segment.

    .PARAMETER LineLength
        Minimum length applied to each segment.

    .PARAMETER Arrowtail
        Arrow style at the beginning of each segment.

    .PARAMETER Arrowhead
        Arrow style at the end of each segment.

    .PARAMETER PointSize
        Width and height of each point node in inches.

    .PARAMETER PointColor
        Color applied to point nodes. Defaults to LineColor.

    .PARAMETER Rank
        Places all point nodes in the same Graphviz rank.

    .PARAMETER GraphvizAttributes
        Additional Graphviz attributes applied to each segment.

    .PARAMETER IconDebug
        Renders point nodes as red labeled cells and line segments in red for troubleshooting. Alias: DraftMode.

    .EXAMPLE
        Add-PointLine -NodeNames 'Start', 'Proxy', 'Repository' -LineLength 3

        Creates a three-point routing line with two connected segments.

    .EXAMPLE
        Add-PointLine -NodeNames 'Start', 'Middle', 'End' -LineStyle dashed -DraftMode

        Creates a dashed routing line and highlights its point nodes for debugging.
    #>

    [CmdletBinding()]
    [OutputType([System.String])]
    param(
        [Parameter(
            Mandatory,
            HelpMessage = 'Ordered names for the point nodes. At least two names are required.'
        )]
        [ValidateNotNullOrEmpty()]
        [string[]] $NodeNames,

        [Parameter(Mandatory = $false)]
        [ValidateSet('dashed', 'dotted', 'solid', 'bold', 'invis', 'filled', 'tapered')]
        [string] $LineStyle = 'solid',

        [Parameter(Mandatory = $false)]
        [string] $LineColor = 'black',

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 10)]
        [int] $LineWidth = 1,

        [Parameter(Mandatory = $false)]
        [Alias('EdgeLength')]
        [ValidateRange(1, 50)]
        [double] $LineLength = 1,

        [Parameter(Mandatory = $false)]
        [ValidateSet('none', 'normal', 'inv', 'dot', 'invdot', 'odot', 'invodot', 'diamond', 'odiamond', 'ediamond', 'crow', 'box', 'obox', 'open', 'halfopen', 'empty', 'invempty', 'tee', 'vee')]
        [string] $Arrowtail = 'none',

        [Parameter(Mandatory = $false)]
        [ValidateSet('none', 'normal', 'inv', 'dot', 'invdot', 'odot', 'invodot', 'diamond', 'odiamond', 'ediamond', 'crow', 'box', 'obox', 'open', 'halfopen', 'empty', 'invempty', 'tee', 'vee')]
        [string] $Arrowhead = 'none',

        [Parameter(Mandatory = $false)]
        [ValidateRange(0.001, 10)]
        [double] $PointSize = 0.2,

        [Parameter(Mandatory = $false)]
        [string] $PointColor = '',

        [Parameter(Mandatory = $false)]
        [bool] $Rank = $true,

        [Parameter(Mandatory = $false)]
        [hashtable] $GraphvizAttributes = @{},

        [Parameter(Mandatory = $false)]
        [Alias('DraftMode')]
        [bool] $IconDebug = $false
    )

    if ($NodeNames.Count -lt 2) {
        throw 'At least two node names are required to create a point line.'
    }

    if (-not $PointColor) {
        $PointColor = $LineColor
    }

    if ($IconDebug) {
        $LineColor = 'red'
        $PointAttributes = @{
            color     = 'black'
            fillcolor = 'red'
            shape     = 'plain'
            style     = 'filled'
        }
    } else {
        $PointAttributes = @{
            color     = $PointColor
            fillcolor = $PointColor
            shape     = 'point'
            fixedsize = 'true'
            width     = $PointSize
            height    = $PointSize
            style     = 'filled'
        }
    }

    Node $NodeNames -Attributes $PointAttributes

    if ($Rank) {
        Rank $NodeNames
    }

    for ($Index = 0; $Index -lt ($NodeNames.Count - 1); $Index++) {
        Add-NodeEdge -From $NodeNames[$Index] -To $NodeNames[$Index + 1] `
            -EdgeStyle $LineStyle -EdgeColor $LineColor -EdgeThickness $LineWidth `
            -Arrowtail $Arrowtail -Arrowhead $Arrowhead -EdgeLength $LineLength `
            -GraphvizAttributes $GraphvizAttributes
    }
}
