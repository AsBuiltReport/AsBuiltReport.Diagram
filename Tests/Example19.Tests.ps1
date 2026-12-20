BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath '_InitializeTests.ps1')
}

Describe Example19 {
    BeforeAll {
        $RunFile = & $ProjectRoot\Examples\Example19.ps1 -Path $TestDrive -Format @('dot')
        $DotContent = Get-Content -Path $RunFile.FullName -Raw
    }

    It 'creates the DOT output' {
        $RunFile.FullName | Should -Exist
    }

    It 'contains both card nodes and their metadata' {
        $DotContent | Should -Match 'Web-Server'
        $DotContent | Should -Match 'Database'
        $DotContent | Should -Match 'Linux'
        $DotContent | Should -Match 'PostgreSQL 16'
        $DotContent | Should -Match '10.0.0.10'
        $DotContent | Should -Match '10.0.0.20'
        $DotContent | Should -Match 'Healthy'
        $DotContent | Should -Match 'Ready'
    }

    It 'contains logical card icons and the connection' {
        $DotContent | Should -Match 'Server.png'
        $DotContent | Should -Match 'Router.png'
        $DotContent | Should -Match '"Web-Server" -> Database'
        $DotContent | Should -Match 'SQL/TLS'
        $DotContent | Should -Match 'STYLE="DASHED"'
    }
}
