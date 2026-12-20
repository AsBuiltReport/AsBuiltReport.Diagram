BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath '_InitializeTests.ps1')
    . (Join-Path -Path $PrivateFolder -ChildPath 'Add-NodeCard.ps1')
    . (Join-Path -Path $PrivateFolder -ChildPath 'Format-NodeObject.ps1')
    . (Join-Path -Path $PrivateFolder -ChildPath 'Join-Hashtable.ps1')
}

Describe Add-NodeCard {
    BeforeAll {
        $Script:Card = Add-NodeCard -Name 'Web01' -Label 'Web-Server-01' -Subtitle 'Red Hat Linux 10' -AdditionalInfo ([ordered]@{
                IP   = '10.0.0.1'
                Role = 'Web'
            })
    }

    It 'Creates a rounded Graphviz HTML table' {
        $Card | Should -Match '^<TABLE PORT="EdgeDot" STYLE="ROUNDED" BORDER="1" CELLBORDER="0"'
    }

    It 'Renders a card title, subtitle, and metadata rows' {
        $Card | Should -Match '<B>Web-Server-01</B>'
        $Card | Should -Match 'Red Hat Linux 10'
        $Card | Should -Match 'IP: 10.0.0.1'
        $Card | Should -Match 'Role: Web'
    }

    It 'Escapes HTML-sensitive content' {
        $escapedCard = Add-NodeCard -Name 'Escaped' -Label 'App & API' -Subtitle 'Version <2>'

        $escapedCard | Should -Match 'App &amp; API'
        $escapedCard | Should -Match 'Version &lt;2&gt;'
    }

    It 'Resolves logical icons from ImagesObj' {
        $card = Add-NodeCard -Name 'LogicalIcon' -Label 'Server' -ImagesObj @{ Server = 'Server.png' } -IconType Server

        $card | Should -Match '<IMG SRC="Server.png"/>'
        $card | Should -Not -Match ([regex]::Escape((Get-Location).Path))
    }

    It 'Supports card styling and alignment options' {
        $card = Add-NodeCard -Name 'Styled' -Label 'Server' -Subtitle 'Healthy' `
            -TableStyle DASHED -TitleAlign CENTER -RowAlign RIGHT `
            -AdditionalInfo ([ordered]@{ Status = 'Ready' })

        $card | Should -Match 'STYLE="DASHED"'
        $card | Should -Match '<TD ALIGN="CENTER"'
        $card | Should -Match 'ALIGN="RIGHT".*Status: Ready'
    }

    It 'Rejects scalar metadata values' {
        { Add-NodeCard -Name 'Invalid' -Label 'Server' -AdditionalInfo 'not-a-row' } |
            Should -Throw '*must be a dictionary or object with properties*'
    }

    It 'Supports arrays of ordered metadata objects' {
        $card = Add-NodeCard -Name 'ArrayRows' -Label 'Server' -AdditionalInfo @(
            [pscustomobject][ordered]@{ OS = 'Linux' }
            [pscustomobject][ordered]@{ Role = 'Web' }
        )

        $card | Should -Match 'OS: Linux'
        $card | Should -Match 'Role: Web'
    }

    It 'Registers a node object and forwards Graphviz attributes' {
        $node = Add-NodeCard -Name 'GraphNode' -Label 'Server' -GraphvizAttributes @{ color = 'blue' } -NodeObject

        $node | Should -Match 'GraphNode'
        $node | Should -Match 'color="blue"'
        $node | Should -Match 'shape="plain"'
    }
}
