BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath '_InitializeTests.ps1')
    . (Join-Path -Path $PrivateFolder -ChildPath 'Add-NodeIcon.ps1')
    . (Join-Path -Path $PrivateFolder -ChildPath 'Format-HtmlFontProperty.ps1')
    . (Join-Path -Path $PrivateFolder -ChildPath 'Format-HtmlTable.ps1')
    . (Join-Path -Path $PrivateFolder -ChildPath 'Format-NodeObject.ps1')
}

Describe Add-NodeIcon {
    BeforeAll {
        $Images = @{
            'Main_Logo' = 'AsBuiltReport.png'
            'ForestRoot' = 'RootDomain.png'
        }
        $IconPath = Join-Path -Path $TestsFolder -ChildPath 'Icons'
        $DC = 'Server-DC-01v'
        $DCRows = [ordered]@{
            Memory = '4GB'
        }
        $HTMLOutPut = Add-NodeIcon -Name $DC -IconType 'ForestRoot' -Align 'Center' -Rows $DCRows -ImagesObj $Images
        $HTMLOutPutDebug = Add-NodeIcon -Name $DC -IconType 'ForestRoot' -Align 'Center' -Rows $DCRows -ImagesObj $Images -IconDebug $true

        $HTMLOutPutTableStyle = Add-NodeIcon -Name $DC -IconType 'ForestRoot' -Align 'Center' -Rows $DCRows -ImagesObj $Images -TableStyle 'rounded,dashed' -TableBorder 1
        $HTMLOutPutTableStyleDebug = Add-NodeIcon -Name $DC -IconType 'ForestRoot' -Align 'Center' -Rows $DCRows -ImagesObj $Images -IconDebug $true -TableStyle 'rounded,dashed' -TableBorder 1

        $HTMLOutPutTableStyle = Add-NodeIcon -Name $DC -IconType 'ForestRoot' -Align 'Center' -Rows $DCRows -ImagesObj $Images -TableStyle 'rounded,dashed' -TableBorder 1 -TableBackgroundColor 'red' -CellBackgroundColor 'darkgray'
    }

    It 'Should return a HTML table' {
        $HTMLOutPut | Should -BeExactly '<TABLE PORT="EdgeDot" STYLE="solid" BORDER="0" CELLBORDER="0" CELLSPACING="5" CELLPADDING="5" BGCOLOR="#FFFFFF" COLOR="#FFFFFF"><TR><TD ALIGN="Center" colspan="1" rowspan="1" valign="Middle"><img src="RootDomain.png"/></TD></TR><TR><TD bgcolor="#FFFFFF" ALIGN="Center"><FONT FACE="Segoe Ui" POINT-SIZE="14" COLOR="#000000"><B>Server-DC-01v</B></FONT></TD></TR><TR><TD PORT="Memory" BGCOLOR="#FFFFFF" ALIGN="Center" colspan="1"><FONT POINT-SIZE="14">Memory: 4GB</FONT></TD></TR></TABLE>'
    }

    It 'Should return a HTML table with TableStyle rounded,dashed and Border 1' {
        $HTMLOutPutDebug | Should -BeExactly '<TABLE PORT="EdgeDot" STYLE="solid" BORDER="1" CELLBORDER="1" CELLSPACING="5" CELLPADDING="5" BGCOLOR="white" COLOR="red"><TR><TD bgcolor="#FFCCCC" ALIGN="Center" colspan="1" rowspan="1" valign="Middle"><FONT FACE="Segoe Ui" Color="#000000" POINT-SIZE="14">RootDomain.png</FONT></TD></TR><TR><TD bgcolor="#FFFFFF" ALIGN="Center"><FONT FACE="Segoe Ui" POINT-SIZE="14" COLOR="#000000"><B>Server-DC-01v</B></FONT></TD></TR><TR><TD PORT="Memory" BGCOLOR="#FFFFFF" ALIGN="Center" colspan="1"><FONT POINT-SIZE="14">Memory: 4GB</FONT></TD></TR></TABLE>'
    }

    It 'Should return a HTML table with TableStyle rounded,dashed Border set to 1, TableBackgroundColor red and CellBackgroundColor darkgray' {
        $HTMLOutPutTableStyle | Should -BeExactly '<TABLE PORT="EdgeDot" STYLE="rounded,dashed" BORDER="1" CELLBORDER="0" CELLSPACING="5" CELLPADDING="5" BGCOLOR="red" COLOR="#FFFFFF"><TR><TD ALIGN="Center" colspan="1" rowspan="1" valign="Middle"><img src="RootDomain.png"/></TD></TR><TR><TD bgcolor="darkgray" ALIGN="Center"><FONT FACE="Segoe Ui" POINT-SIZE="14" COLOR="#000000"><B>Server-DC-01v</B></FONT></TD></TR><TR><TD PORT="Memory" BGCOLOR="darkgray" ALIGN="Center" colspan="1"><FONT POINT-SIZE="14">Memory: 4GB</FONT></TD></TR></TABLE>'
    }

    It 'Should return a HTML table with the IMG tag' {
        [string]$HTMLOutPut | Should -Match 'img src="RootDomain.png"'
    }
    It 'Should return a HTML table with red colored table' {
        $HTMLOutPutDebug | Should -Match 'color="red"'
    }
    It 'Should return a HTML table without the IMG tag' {
        $HTMLOutPutDebug | Should -Not -Match "<img src='RootDomain.png'/>"
    }

    It 'Should keep the misspelled AditionalInfo parameter as a backward-compatible alias' {
        $output = Add-NodeIcon -Name $DC -IconType 'NoIcon' -AditionalInfo ([ordered]@{
                Status = 'Online'
            })

        $output | Should -Match 'Status: Online'
    }

    It 'Should render an image marker in additional information' {
        $output = Add-NodeIcon -Name $DC -IconType 'NoIcon' -Rows ([ordered]@{
                Process = '[image: Process.png]'
            })

        $output | Should -Match '<TR><TD PORT="Process" BGCOLOR="#FFFFFF" ALIGN="Center" colspan="1"><TABLE BORDER="0" CELLBORDER="0" CELLSPACING="0" CELLPADDING="0"><TR><TD ALIGN="Center"><IMG SRC="Process.png"/></TD><TD ALIGN="Center"><FONT POINT-SIZE="14">Process:</FONT></TD></TR></TABLE></TD></TR>'
    }

    It 'Should place multiple image markers before additional information text' {
        $output = Add-NodeIcon -Name $DC -IconType 'NoIcon' -Rows ([ordered]@{
                Status = 'Current [image: Process.png] process [image: Server.png]'
            })

        $output | Should -Match '<TD ALIGN="Center"><IMG SRC="Process.png"/></TD><TD ALIGN="Center"><IMG SRC="Server.png"/></TD><TD ALIGN="Center"><FONT POINT-SIZE="14">Status: Current  process</FONT></TD>'
    }

    It 'Should use unique additional information icons and allow cells without images' {
        $output = Add-NodeIcon -Name $DC -IconType 'NoIcon' -ImagesObj @{
            ProcessIcon = 'Server.png'
            MemoryIcon = 'Cloud.png'
        } -AdditionalInfoIconType ([ordered]@{
            Process = 'ProcessIcon'
            Memory = 'MemoryIcon'
            Status = 'NoIcon'
        }) -Rows ([ordered]@{
            Process = 'Running'
            Memory = '4GB'
            Status = 'Stopped'
            Other = 'No image'
        })

        $output | Should -Match '<TABLE BORDER="0" CELLBORDER="0" CELLSPACING="5" CELLPADDING="0"><TR><TD ALIGN="Center"><IMG SRC="Server.png"/></TD><TD WIDTH="5"></TD><TD ALIGN="Center"><FONT POINT-SIZE="14">Process: Running</FONT></TD>'
        $output | Should -Match '<TD ALIGN="Center"><IMG SRC="Cloud.png"/></TD><TD WIDTH="5"></TD><TD ALIGN="Center"><FONT POINT-SIZE="14">Memory: 4GB</FONT></TD>'
        $output | Should -Match '<TR><TD PORT="Status" BGCOLOR="#FFFFFF" ALIGN="Center" colspan="1"><FONT POINT-SIZE="14">Status: Stopped</FONT></TD></TR>'
        $output | Should -Match '<TR><TD PORT="Other" BGCOLOR="#FFFFFF" ALIGN="Center" colspan="1"><FONT POINT-SIZE="14">Other: No image</FONT></TD></TR>'
    }

    It 'Should render additional information icons as filenames in IconDebug mode' {
        $output = Add-NodeIcon -Name $DC -IconType 'NoIcon' -ImagesObj @{
            ProcessIcon = 'Server.png'
            MemoryIcon = 'Cloud.png'
        } -AdditionalInfoIconType @{
            Process = 'ProcessIcon'
            Memory = 'MemoryIcon'
        } -Rows ([ordered]@{
            Process = 'Running'
            Memory = '4GB'
        }) -IconDebug $true

        $output | Should -Match '<TD BGCOLOR="#FFCCCC" ALIGN="Center"><FONT FACE="Segoe Ui" Color="#000000" POINT-SIZE="14">Server.png</FONT></TD><TD WIDTH="5"></TD><TD ALIGN="Center"><FONT POINT-SIZE="14">Process: Running</FONT></TD>'
        $output | Should -Match '<TD BGCOLOR="#FFCCCC" ALIGN="Center"><FONT FACE="Segoe Ui" Color="#000000" POINT-SIZE="14">Cloud.png</FONT></TD><TD WIDTH="5"></TD><TD ALIGN="Center"><FONT POINT-SIZE="14">Memory: 4GB</FONT></TD>'
        $output | Should -Not -Match '<IMG SRC="(Server|Cloud).png"/>'
    }

    It 'Should scale additional information images independently from the main image' {
        $output = Add-NodeIcon -Name $DC -IconType 'ForestRoot' -ImagesObj @{ ForestRoot = 'Server.png' } -Rows ([ordered]@{
                Process = '[image: Server.png]'
            }) -IconPath $IconPath -ImageSizePercent 75 -AdditionalInfoImageSizePercent 50
        $mainImageSize = Get-ImagePercent -ImageInput (Join-Path -Path $IconPath -ChildPath 'Server.png') -Percent 75
        $additionalImageSize = Get-ImagePercent -ImageInput (Join-Path -Path $IconPath -ChildPath 'Server.png') -Percent 50

        $output | Should -Match ('FIXEDSIZE="true" WIDTH="{0}" HEIGHT="{1}" colspan="1" rowspan="1" valign="Middle"><IMG SRC="Server.png"/></TD>' -f $mainImageSize.Width, $mainImageSize.Height)
        $output | Should -Match ('<TD ALIGN="Center" FIXEDSIZE="true" WIDTH="{0}" HEIGHT="{1}"><IMG SRC="Server.png"/></TD><TD ALIGN="Center"><FONT POINT-SIZE="14">Process:</FONT></TD>' -f $additionalImageSize.Width, $additionalImageSize.Height)
    }
}