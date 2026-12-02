BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath '_InitializeTests.ps1')
    . (Join-Path -Path $PrivateFolder -ChildPath 'ConvertTo-RotateImage.ps1')
}

Describe ConvertTo-RotateImage {
    BeforeAll {
        # Force the redirect of TMP to the TestDrive folder
        # $env:TMP = $TestDrive

        $IconsPath = Join-Path -Path $TestsFolder -ChildPath 'Icons'

        # Create Rotated folder in TestDrive
        New-Item -Path (Join-Path -Path $TestDrive -ChildPath 'Rotated') -ItemType Directory

        $PassParamsValidParameters = @{
            ImageInput = Join-Path -Path $IconsPath -ChildPath 'AsBuiltReport.png'
            DestinationPath = Join-Path -Path $TestDrive -ChildPath 'Rotated'
            Angle = 90
        }
        $PassParamsInvalidImagePath = @{
            ImageInput = 'AsBuiltReport.png'
            DestinationPath = Join-Path -Path $TestDrive -ChildPath 'Rotated'
            Angle = 90
        }
        $PassParamsNoDestinationPath = @{
            ImageInput = Join-Path -Path $IconsPath -ChildPath 'AsBuiltReport.png'
            Angle = 90
        }
        $PassParamsDeleteImage = @{
            ImageInput = Join-Path -Path $IconsPath -ChildPath 'AsBuiltReport.png'
            DestinationPath = Join-Path -Path $TestDrive -ChildPath 'Rotated'
            Angle = 90
            DeleteImage = $true
        }
        $PassParamsAngleParameters = @{
            ImageInput = Join-Path -Path $IconsPath -ChildPath 'AsBuiltReport.png'
            DestinationPath = Join-Path -Path $TestDrive -ChildPath 'Rotated'
        }
    }

    AfterAll {
        # Delete files or perform other cleanup tasks
        if (Test-Path -Path (Join-Path -Path $TestsFolder -ChildPath 'AsBuiltReport_Rotated.png')) {
            Remove-Item (Join-Path -Path $TestsFolder -ChildPath 'AsBuiltReport_Rotated.png')
        }
    }

    It 'Should create AsBuiltReport_Rotated.png rotated file image' {
        ConvertTo-RotateImage @PassParamsValidParameters
        $RotatedImagePath = Join-Path -Path $PassParamsValidParameters.DestinationPath -ChildPath 'AsBuiltReport_Rotated.png'
        $RotatedImagePath | Should -Exist
    }
    It 'Should return rotated image FullName Path' {
        (ConvertTo-RotateImage @PassParamsNoDestinationPath).FullName | Should -Exist
    }
    It "Should throw 'ParameterBindingException' not found exception when ImagePath does not exist" {
        $scriptBlock = { ConvertTo-RotateImage @PassParamsInvalidImagePath -ErrorAction Stop }
        $scriptBlock | Should -Throw -ExceptionType ([System.Management.Automation.ParameterBindingException])
    }
    It 'Should delete the TempImageOutput temporary file when DeleteImage switch is used' {
        ConvertTo-RotateImage @PassParamsDeleteImage
        $RotatedImagePath = Join-Path -Path ([system.io.path]::GetTempPath()) -ChildPath 'AsBuiltReport_Rotated.png'
        $RotatedImagePath | Should -Not -Exist
    }
    It "Should not delete the TempImageOutput temporary file when DeleteImage switch isn't used" {
        ConvertTo-RotateImage @PassParamsValidParameters
        $RotatedImagePath = Join-Path -Path ([system.io.path]::GetTempPath()) -ChildPath 'AsBuiltReport_Rotated.png'
        $RotatedImagePath | Should -Exist
    }
    It 'Should rotated image to a 90 degree angle' {
        ConvertTo-RotateImage @PassParamsAngleParameters -Angle 90
        $RotatedImagePath = Join-Path -Path $PassParamsAngleParameters.DestinationPath -ChildPath 'AsBuiltReport_Rotated.png'
        Get-ImageWidthFromFile -SourceImageFilePath $RotatedImagePath | Should -Be 1896
        Get-ImageHeightFromFile -SourceImageFilePath $RotatedImagePath | Should -Be 3816
    }
    It 'Should rotated image to a 180 degree angle' {
        ConvertTo-RotateImage @PassParamsAngleParameters -Angle 180
        $RotatedImagePath = Join-Path -Path $PassParamsAngleParameters.DestinationPath -ChildPath 'AsBuiltReport_Rotated.png'
        Get-ImageWidthFromFile -SourceImageFilePath $RotatedImagePath | Should -Be 3816
        Get-ImageHeightFromFile -SourceImageFilePath $RotatedImagePath | Should -Be 1896
    }
    It 'Should rotated image to a 270 degree angle' {
        ConvertTo-RotateImage @PassParamsAngleParameters -Angle 270
        $RotatedImagePath = Join-Path -Path $PassParamsAngleParameters.DestinationPath -ChildPath 'AsBuiltReport_Rotated.png'
        Get-ImageWidthFromFile -SourceImageFilePath $RotatedImagePath | Should -Be 1896
        Get-ImageHeightFromFile -SourceImageFilePath $RotatedImagePath | Should -Be 3816
    }
}