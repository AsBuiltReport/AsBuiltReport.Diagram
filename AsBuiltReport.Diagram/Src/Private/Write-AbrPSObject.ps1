function Write-AbrPSObject {
    <#
    .SYNOPSIS
        Writes objects as a colored table.

    .DESCRIPTION
        Supports colors for headers, body rows, alternating rows, selected
        columns, and values matching an exact value or regular expression.
    #>
    [CmdletBinding()]
    [OutputType('Void')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('O', 'I')]
        [object]$Object,

        [Parameter(Position = 1)]
        [Alias('MM', 'M')]
        [ValidateSet('Exact', 'Match')]
        [string[]]$MatchMethod,

        [Parameter(Position = 2)]
        [Alias('Format-TableC', 'Format-Table', 'F')]
        [switch]$FormatTableColor,

        [Parameter(Position = 3)]
        [Alias('C')]
        [string[]]$Column = '*',

        [Parameter(Position = 4)]
        [Alias('V')]
        [string[]]$Value,

        [Parameter(Position = 5)]
        [Alias('VFC')]
        [ConsoleColor[]]$ValueForeColor,

        [Parameter(Position = 6)]
        [Alias('VBC')]
        [ConsoleColor[]]$ValueBackColor,

        [Parameter(Position = 7)]
        [Alias('RFC')]
        [ConsoleColor]$RowForeColor,

        [Parameter(Position = 8)]
        [Alias('RBC')]
        [ConsoleColor]$RowBackColor,

        [Parameter(Position = 9)]
        [Alias('OLFC')]
        [ConsoleColor]$OddRowForeColor = (Get-Host).UI.RawUI.ForegroundColor,

        [Parameter(Position = 10)]
        [Alias('OLBC')]
        [ConsoleColor]$OddRowBackColor = (Get-Host).UI.RawUI.BackgroundColor,

        [Parameter(Position = 11)]
        [Alias('ELFC')]
        [ConsoleColor]$EvenRowForeColor = (Get-Host).UI.RawUI.ForegroundColor,

        [Parameter(Position = 12)]
        [Alias('ELBC')]
        [ConsoleColor]$EvenRowBackColor = (Get-Host).UI.RawUI.BackgroundColor,

        [Parameter(Position = 13)]
        [Alias('HFC')]
        [ConsoleColor]$HeadersForeColor = (Get-Host).UI.RawUI.ForegroundColor,

        [Parameter(Position = 14)]
        [Alias('HBC')]
        [ConsoleColor]$HeadersBackColor = (Get-Host).UI.RawUI.BackgroundColor,

        [Parameter(Position = 15)]
        [Alias('BFC')]
        [ConsoleColor]$BodyForeColor = (Get-Host).UI.RawUI.ForegroundColor,

        [Parameter(Position = 16)]
        [Alias('BBC')]
        [ConsoleColor]$BodyBackColor = (Get-Host).UI.RawUI.BackgroundColor,

        [Parameter(Position = 17)]
        [Alias('CC')]
        [string[]]$ColoredColumns,

        [Parameter(Position = 18)]
        [Alias('CFC')]
        [ConsoleColor[]]$ColumnForeColor,

        [Parameter(Position = 19)]
        [Alias('CBC')]
        [ConsoleColor[]]$ColumnBackColor,

        [Parameter(Position = 20)]
        [Alias('FC')]
        [string[]]$FlagColumns,

        [Parameter(Position = 21)]
        [Alias('FFC')]
        [ConsoleColor[]]$FlagsForeColor,

        [Parameter(Position = 22)]
        [Alias('FBC')]
        [ConsoleColor[]]$FlagsBackColor
    )

    function Write-Line {
        param (
            [Parameter(Mandatory = $true)]
            [object]$Value,
            [ConsoleColor]$ForegroundColor = (Get-Host).UI.RawUI.ForegroundColor,
            [ConsoleColor]$BackgroundColor = (Get-Host).UI.RawUI.BackgroundColor,
            [switch]$NoNewline
        )

        Write-Host -Object $Value -ForegroundColor $ForegroundColor -BackgroundColor $BackgroundColor -NoNewline:$NoNewline
    }

    $items = @($input)
    if ($items.Count -eq 0) {
        $items = @($Object)
    }

    if ($items.Count -eq 0) {
        return
    }

    $lines = @($items | Format-Table -AutoSize | Out-String).Split("`r`n") |
        Where-Object { $_.Trim() -ne '' }

    if ($lines.Count -eq 0) {
        return
    }

    $colorColumns = $MatchMethod.Count -gt 0 -or $ColoredColumns.Count -gt 0
    if ($MatchMethod.Count -gt 0) {
        if ($Column.Count -ne $Value.Count) {
            throw 'The count of Column must match the count of Value.'
        }

        if ($MatchMethod.Count -eq 1 -and $Column.Count -gt 1) {
            $MatchMethod = @($MatchMethod[0]) * $Column.Count
        } elseif ($MatchMethod.Count -ne $Column.Count) {
            throw 'The count of MatchMethod must match the count of Column.'
        }
    }

    if ($ColoredColumns.Count -gt 0) {
        if ($null -ne $ColumnForeColor -and $ColumnForeColor.Count -eq 1 -and $ColoredColumns.Count -gt 1) {
            $ColumnForeColor = @($ColumnForeColor[0]) * $ColoredColumns.Count
        }

        if ($null -ne $ColumnBackColor -and $ColumnBackColor.Count -eq 1 -and $ColoredColumns.Count -gt 1) {
            $ColumnBackColor = @($ColumnBackColor[0]) * $ColoredColumns.Count
        }
    }

    if ($FlagColumns.Count -gt 0) {
        if ($null -ne $FlagsForeColor -and $FlagsForeColor.Count -eq 1 -and $FlagColumns.Count -gt 1) {
            $FlagsForeColor = @($FlagsForeColor[0]) * $FlagColumns.Count
        }

        if ($null -ne $FlagsBackColor -and $FlagsBackColor.Count -eq 1 -and $FlagColumns.Count -gt 1) {
            $FlagsBackColor = @($FlagsBackColor[0]) * $FlagColumns.Count
        }
    }

    $columns = @()
    $headersPos = @()
    $headersLen = @()

    if ($colorColumns) {
        $header = $lines[0]
        $separator = $lines[1]
        $headerNames = @($separator -split ' ' | Where-Object { $_.Trim() -ne '' })
        $propertyNames = @($items[0].PSObject.Properties.Name)
        $columns = $propertyNames | Select-Object -First $headerNames.Count

        $headersPos = @(0) * $columns.Count
        $headersLen = @(0) * $columns.Count
        $position = 0

        for ($i = 0; $i -lt $columns.Count; $i++) {
            $headerLength = $headerNames[$i].Length
            $valueLength = ($items | ForEach-Object {
                    $property = $_.PSObject.Properties[$columns[$i]]
                    if ($null -ne $property -and $null -ne $property.Value) {
                        $property.Value.ToString().Length
                    } else {
                        0
                    }
                } | Measure-Object -Maximum).Maximum

            $headersLen[$i] = [Math]::Max($headerLength, $valueLength)
            $headersPos[$i] = $position
            $position += $headersLen[$i] + 1
        }
    }

    $maxLength = ($lines | Measure-Object -Property Length -Maximum).Maximum
    for ($lineIndex = 0; $lineIndex -lt $lines.Count; $lineIndex++) {
        $line = $lines[$lineIndex].PadRight($maxLength)

        if ($lineIndex -lt 2) {
            Write-Line -Value $line -ForegroundColor $HeadersForeColor -BackgroundColor $HeadersBackColor
            continue
        }

        $bodyForeColor = $BodyForeColor
        $bodyBackColor = $BodyBackColor
        if ($FormatTableColor) {
            if (($lineIndex + 1) % 2 -eq 0) {
                $bodyForeColor = $EvenRowForeColor
                $bodyBackColor = $EvenRowBackColor
            } else {
                $bodyForeColor = $OddRowForeColor
                $bodyBackColor = $OddRowBackColor
            }
        }

        if (-not $colorColumns) {
            Write-Line -Value $line -ForegroundColor $bodyForeColor -BackgroundColor $bodyBackColor
            continue
        }

        $item = $items[$lineIndex - 2]
        $values = @($columns | ForEach-Object {
                $property = $item.PSObject.Properties[$_]
                if ($null -ne $property) { $property.Value } else { $null }
            })
        $foregroundColors = @($bodyForeColor) * $columns.Count
        $backgroundColors = @($bodyBackColor) * $columns.Count

        for ($columnIndex = 0; $columnIndex -lt $columns.Count; $columnIndex++) {
            $coloredColumnIndex = -1
            if ($ColoredColumns.Count -gt 0) {
                $coloredColumnIndex = [Array]::IndexOf(
                    @($ColoredColumns | ForEach-Object { $_.ToLowerInvariant() }),
                    $columns[$columnIndex].ToLowerInvariant()
                )
            }

            if ($coloredColumnIndex -ge 0) {
                if ($coloredColumnIndex -lt $ColumnForeColor.Count) {
                    $foregroundColors[$columnIndex] = $ColumnForeColor[$coloredColumnIndex]
                }
                if ($coloredColumnIndex -lt $ColumnBackColor.Count) {
                    $backgroundColors[$columnIndex] = $ColumnBackColor[$coloredColumnIndex]
                }
            }
        }

        $matchFound = $false
        $flaggedColumns = @($false) * $columns.Count
        for ($conditionIndex = 0; $conditionIndex -lt $MatchMethod.Count; $conditionIndex++) {
            for ($columnIndex = 0; $columnIndex -lt $columns.Count; $columnIndex++) {
                if ($Column[$conditionIndex] -ne '*' -and
                    $Column[$conditionIndex] -ine $columns[$columnIndex]) {
                    continue
                }

                $actualValue = [string]$values[$columnIndex]
                $expectedValue = [string]$Value[$conditionIndex]
                $isMatch = if ($MatchMethod[$conditionIndex] -eq 'Exact') {
                    $actualValue -eq $expectedValue
                } else {
                    $actualValue -match $expectedValue
                }

                if (-not $isMatch) {
                    continue
                }

                $matchFound = $true
                if ($conditionIndex -lt $ValueForeColor.Count) {
                    $foregroundColors[$columnIndex] = $ValueForeColor[$conditionIndex]
                } elseif ($null -ne $RowForeColor) {
                    $foregroundColors[$columnIndex] = $RowForeColor
                }

                if ($conditionIndex -lt $ValueBackColor.Count) {
                    $backgroundColors[$columnIndex] = $ValueBackColor[$conditionIndex]
                } elseif ($null -ne $RowBackColor) {
                    $backgroundColors[$columnIndex] = $RowBackColor
                }

                if ($conditionIndex -lt $FlagColumns.Count) {
                    foreach ($flagColumn in @($FlagColumns[$conditionIndex] -split ',')) {
                        $flagIndex = [Array]::IndexOf(
                            @($columns | ForEach-Object { $_.ToLowerInvariant() }),
                            $flagColumn.Trim().ToLowerInvariant()
                        )
                        if ($flagIndex -lt 0) {
                            continue
                        }

                        $flaggedColumns[$flagIndex] = $true
                        if ($conditionIndex -lt $FlagsForeColor.Count) {
                            $foregroundColors[$flagIndex] = $FlagsForeColor[$conditionIndex]
                        }
                        if ($conditionIndex -lt $FlagsBackColor.Count) {
                            $backgroundColors[$flagIndex] = $FlagsBackColor[$conditionIndex]
                        }
                    }
                }
            }
        }

        if ($matchFound) {
            for ($columnIndex = 0; $columnIndex -lt $columns.Count; $columnIndex++) {
                if (-not $flaggedColumns[$columnIndex]) {
                    if ($null -ne $RowForeColor) {
                        $foregroundColors[$columnIndex] = $RowForeColor
                    }
                    if ($null -ne $RowBackColor) {
                        $backgroundColors[$columnIndex] = $RowBackColor
                    }
                }
            }
        }

        for ($columnIndex = 0; $columnIndex -lt $columns.Count; $columnIndex++) {
            if ($columnIndex -gt 0) {
                Write-Line -Value ' ' -NoNewline -BackgroundColor $backgroundColors[$columnIndex]
            }

            $valueText = $line.Substring($headersPos[$columnIndex], $headersLen[$columnIndex])
            Write-Line -Value $valueText -NoNewline `
                -ForegroundColor $foregroundColors[$columnIndex] `
                -BackgroundColor $backgroundColors[$columnIndex]
        }
        Write-Host
    }
}
