# :arrows_clockwise: AsBuiltReport.Diagram Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.15] - Unreleased

### :toolbox: Added

- Add logical icon support and styling options to Add-NodeCard; include example and tests
- Add bsky-post job to Release workflow for automated release announcements
- Add support for setting custom icons for nodes additionalinfo section in the diagram
- Add new icon images for CPU, RAM, RedHat, and Ubuntu
- Add Add-PointLine function and corresponding examples and tests

### :arrows_clockwise: Changed

- Bump module version to v1.0.15
- Update itext and itext.bouncy-castle-adapter packages to version 9.8.2
- Corrected 'AditionalInfo' to 'AdditionalInfo' in Example06.ps1, Example07.ps1, Example08.ps1, Example09.ps1, Example10.ps1, Example11.ps1, Example12.ps1, Example13.ps1, Example14.ps1, Example15.ps1, Example16.ps1.
- Updated tests in Add-HtmlNodeTable.Tests.ps1, Add-HtmlSubGraph.Tests.ps1, Add-NodeIcon.Tests.ps1, and Example05.Tests.ps1 to reflect the spelling correction.
- Added backward compatibility for the misspelled 'AditionalInfo' parameter in tests to ensure existing functionality remains intact.
- Update example scripts with enhanced SYNOPSIS and DESCRIPTION sections for clarity and usability

### :wrench: Fixed

- Fix [#57](https://github.com/AsBuiltReport/AsBuiltReport.Diagram/issues/57)

## :x: Removed

- Remove example scripts for ChartForgeX DSL from Examples directory

## [1.0.14] - 2026-12-15

### :toolbox: Added

- Add platform-specific SkiaSharp native asset packages for Linux, macOS, and Windows

### :arrows_clockwise: Changed

- Bump the module version to v1.0.14
- Replace the default AsBuiltReport logo (`AsBuiltReport.png`) used for diagram main logos and signatures with the updated AsBuiltReport branding
- Update .NET dependencies to their latest compatible versions
- Migrate .NET image processing from SixLabors.ImageSharp to SkiaSharp
- Use image dimension cmdlets for Unix image resizing and validate rotated image dimensions in tests
- Upgrade workflow actions to their latest versions and add cross-platform AbrDiagrammer builds for Linux, Windows, and macOS so native SkiaSharp assets are packaged in release artifacts

### :x: Removed

- Remove SixLabors.ImageSharp from .NET projects because of its licensing constraints

## [1.0.13] - 2026-11-10

### :toolbox: Added

- Add SixLabors.ImageSharp community license secret variable to the Release workflow to allow the AbrDiagrammer project to build successfully
- Improve draftmode to include
  - Graphviz version
  - Display font properties (Size, Color, Family, Style)

### :arrows_clockwise: Changed

- Bump module version v1.0.13
- Update SixLabors.ImageSharp .Net library to fix multiple security vulnerabilities in the library
- Update required module versions in Invoke-Tests.ps1

### :x: Removed

- Remove ChartForgeX dependency from the module manifest and update the FunctionsToExport entry to remove the cmdlets that were dependent on it

## [1.0.12] - 2026-09-18

### :arrows_clockwise: Changed

- Bump module version v1.0.12
- Update .Net dependencies to latest versions
- Refactor graph attributes handling in New-AbrDiagram function
- Update version to 1.0.12 in AbrDiaConvertImageToPDF/AbrDiagrammer project files

## [1.0.11] - 2026-09-14

### :arrows_clockwise: Changed

- Bump module version v1.0.11
- Update Graphviz binaries to v16.1.0
- Update test to correctly handle the new output format for the `Add-HtmlNodeTable -MultiIcon` cmdlet

### :wrench: Fixed

- Fix `Add-HtmlNodeTable -MultiIcon` with multi-key `-AditionalInfo` rendering each array value as its .NET type name (e.g. `System.Object[]`) instead of its content when the group being rendered has exactly 1 item

## [1.0.10] - 2026-08-03

### :arrows_clockwise: Changed

- Bump module version v1.0.10

### :wrench: Fixed

- Fix for hidden nodes in the diagram output interfering with the layout of the graph, causing some nodes to be misplaced or not displayed correctly

## [1.0.9] - 2026-07-27

### :toolbox: Added

- Add a dedicated `PORT="Icon_{Element}"` port to each icon cell in `Add-HtmlNodeTable -MultiIcon` output (both normal and `-IconDebug` rendering), so edges can target the icon directly instead of only the label cell

### :arrows_clockwise: Changed

- Bump module version v1.0.9
- Update Graphviz binaries to v15.1.0

### :wrench: Fixed

- Fix for hidden nodes in the diagram output interfering with the layout of the graph, causing some nodes to be misplaced or not displayed correctly

## [1.0.8] - 2026-06-16

### :toolbox: Added

- Add `-Dpi` parameter to `New-AbrDiagram`, allowing the raster output resolution (PNG/JPG) to be set directly via the Graphviz `dpi` graph attribute instead of being fixed at the Graphviz default of 96
- Add `-IconWidth`/`-IconHeight` parameters to `Add-HtmlNodeTable`, allowing the rendered icon size in a node's HTML table to be set explicitly instead of being derived solely from the source image's pixel dimensions

### :arrows_clockwise: Changed

- Improve the name resolutions in `Get-AbrNodeIP` cmdlet

### :wrench: Fixed

- Fix missing TableBorderColor parameter in `Add-HtmlSignatureTable` calls in `New-AbrDiagram` function
- Fix missing TableBorderColor parameter in Main Logo section calls in `New-AbrDiagram` function


## [1.0.7] - 2026-05-02

### :arrows_clockwise: Changed

- Update module version to v1.0.7
- Enhance Add-HtmlSignatureTable with background color parameters
- refactor: streamline Add-HtmlSignatureTable function and improve logo handling
- refactor: optimize Add-HtmlLabel function for improved readability and maintainability
- refactor: simplify AditionalInfo handling and consolidate font parameter usage in Add-HtmlNodeTable function
- refactor: add IconPath parameter and improve icon handling in Add-HtmlSubGraph function
- refactor: streamline font parameter handling and improve subgraph icon logic in Add-HtmlTable function
- refactor: enhance icon handling and streamline additional info processing in Add-NodeIcon function
- refactor: optimize HTML table generation and streamline parameter handling in Add-NodeImage function
- refactor: streamline font parameter handling in Add-NodeText function

### :wrench: Fixed

- Fix duplicate pester test names in AdvancedExample02.Tests tests

## [1.0.6] - 2026-04-23

### :arrows_clockwise: Changed

- Update module version to v1.0.6
- Update Graphviz binary to version 14.1.5
- Update AbrDiaConvertImageToPDF c# dependencies to latest release
- Update AbrDiagrammer c# dependencies to latest release

## [1.0.5] - 2026-03-24

### :toolbox: Added

- Add Format-HtmlCell cmdlet to the module to format HTML table cells with specified background color, text color, and font size
- Add Set-ImageOpacity cmdlet to the module to set the opacity of an image file
- Add new parameters to Add-NodeImage cmdlet to set image opacity for node images
- Add WaterMark support to SVG output format
  - Use the DiaConvertImageToPDF c# net4.8 package to add watermark support to SVG output format

### :arrows_clockwise: Changed

- Update module version to v1.0.5
- Update edge length validation range, and help message to reflect the new range of 0 to 50 in Add-NodeEdge function
- Update Pester workflow to run tests and upload results with code coverage support
- Optimize aspect ratio calculation in Get-BestImageAspectRatio function

### :wrench: Fixed

- Fix pester tests failing in Windows Pwsh 5.1+

## [1.0.4] - 2026-03-17

### :arrows_clockwise: Changed

- Update module version to v1.0.4

### :wrench: Fixed

- Fix missing Convert-TableToHTML file in the module manifest and update the FunctionsToExport entry to include the correct file name

## [1.0.3] - 2026-03-16

### :arrows_clockwise: Changed

- Update module version to v1.0.3
- Migrate more cmdlets to unique names to avoid conflicts with Diagrammer.Core cmdlets

## [1.0.2] - 2026-03-15

### :arrows_clockwise: Changed

- Update module version to v1.0.2
- Migrate cmdlet to a unique name to avoid conflicts with Diagrammer.Core cmdlets

## [1.0.1] - 2026-03-15

### :toolbox: Added

- Add PSGraph to the module dependencies in the module manifest

### :arrows_clockwise: Changed

- Update module version to v1.0.1

### :wrench: Fixed

- Add missing PSGraph dependency to the Pester tests

### :x: Removed

- Remove PSgraph cmdlets from the module

## [1.0.0] - 2026-03-15

### :toolbox: Added

- Add WaterMark support to SVG output format
  - Use the Diagrammer c# package to add watermark support to SVG output format

### :arrows_clockwise: Changed

- Update module version to v1.0.0
- Migrated source code to new repository structure
  - Moved source code to AsBuiltReport.Diagram directory
  - Updated module manifest to reflect new structure
- Update Graphviz binary to version 14.1.3
- Migrate namespace from Diagrammer/DiaConvertImageToPDF to AsBuiltReportDiagram in all source files
- Change cmdlet name from New-WatermarkToImage to Add-AbrWatermarkToImage in all source files
- Change cmdlet name from New-WatermarkToSvg to Add-WatermarkToSvg in all source files
- Change default Main_Logo image from Diagrammer.png to AsBuiltReport.png
- Integrate PSGraph cmdlets to the module (Project without active maintenance)
- Update assembly references and add new project files for AbrDiagrammer and AbrDiaConvertImageToPDF

### :wrench: Fixed

- Fix initialization of $TRAditionalInfo array in Add-NodeIcon function
