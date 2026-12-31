BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath '_InitializeTests.ps1')
    . (Join-Path -Path $PrivateFolder -ChildPath 'Add-PointLine.ps1')
}

Describe Add-PointLine {
    It 'creates point nodes, a shared rank, and adjacent edges' {
        [string]$Output = Add-PointLine -NodeNames 'Start', 'Middle', 'End' -LineColor 'blue' -LineLength 3

        $Output | Should -Match '"Start" \[.*shape="point"'
        $Output | Should -Match '"Middle" \[.*shape="point"'
        $Output | Should -Match '"End" \[.*shape="point"'
        $Output | Should -Match '\{ rank=same;.*"Start";.*"Middle";.*"End";'
        $Output | Should -Match '"Start"->"Middle"'
        $Output | Should -Match '"Middle"->"End"'
        $Output | Should -Match 'color="blue"'
        $Output | Should -Match 'minlen="3"'
    }

    It 'supports debug mode and custom edge attributes' {
        [string]$Output = Add-PointLine -NodeNames 'Start', 'End' -IconDebug $true `
            -GraphvizAttributes @{ style = 'dashed' }

        $Output | Should -Match '"Start" \[.*shape="plain"'
        $Output | Should -Match '"End" \[.*shape="plain"'
        $Output | Should -Match 'fillcolor="red"'
        $Output | Should -Match 'color="red"'
        $Output | Should -Match 'style="dashed"'
    }

    It 'supports DraftMode as an alias for debug mode' {
        [string]$Output = Add-PointLine -NodeNames 'Start', 'End' -DraftMode $true

        $Output | Should -Match '"Start" \[.*shape="plain"'
        $Output | Should -Match '"End" \[.*shape="plain"'
        $Output | Should -Match 'fillcolor="red"'
        $Output | Should -Match 'color="red"'
    }

    It 'requires at least two point nodes' {
        { Add-PointLine -NodeNames 'OnlyNode' } | Should -Throw '*At least two node names*'
    }

    It 'can omit the shared rank' {
        [string]$Output = Add-PointLine -NodeNames 'Start', 'End' -Rank:$false

        $Output | Should -Not -Match 'rank=same'
        $Output | Should -Match '"Start"->"End"'
    }
}
