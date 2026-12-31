BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath '_InitializeTests.ps1')
}

Describe Example20 {
    BeforeAll {
        $RunFile = & $ProjectRoot\Examples\Example20.ps1 -Path $TestDrive -Format @('dot')
        $DotContent = Get-Content -Path $RunFile.FullName -Raw
    }

    It 'creates the DOT output' {
        $RunFile.FullName | Should -Exist
    }

    It 'contains the routing point nodes and rank' {
        $DotContent | Should -Match 'LineStart'
        $DotContent | Should -Match 'LineProxy'
        $DotContent | Should -Match 'LineRepository'
        $DotContent | Should -Match 'shape=point'
        $DotContent | Should -Match 'rank=same'
    }

    It 'connects diagram components to the point line' {
        $DotContent | Should -Match 'BackupServer.*LineProxy|LineProxy.*BackupServer'
        $DotContent | Should -Match 'LineRepository.*Repository|Repository.*LineRepository'
        $DotContent | Should -Match 'style=dashed'
    }
}
