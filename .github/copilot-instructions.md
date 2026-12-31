# AsBuiltReport.Diagram - Copilot Instructions

## What This Project Is

`AsBuiltReport.Diagram` is a PowerShell module used by downstream AsBuiltReport diagram modules. It combines PSGraph and Graphviz for graph construction/rendering and includes companion C# binary cmdlets for image processing and PDF conversion.

## Build

Build the binary assembly and copy it into the module tree before importing the module or running tests. The destination layout is platform-specific and must match the paths selected by `AsBuiltReport.Diagram.psm1`.

**PowerShell 7 (`pwsh`)**:

```powershell
# Use the RID for the target runner: win-x64, linux-x64, or osx-arm64/osx-x64.
dotnet restore ./Sources/Diagrammer
dotnet publish ./Sources/Diagrammer -c Release -r win-x64
New-Item -ItemType Directory -Force -Path ./AsBuiltReport.Diagram/Src/Bin/Assemblies/Core/windows-x64
Copy-Item ./Sources/Diagrammer/bin/Release/net10.0/win-x64/publish/* `
  ./AsBuiltReport.Diagram/Src/Bin/Assemblies/Core/windows-x64 -Recurse
```

For Linux use `linux-x64` and `Core/linux-x64`; for macOS use the matching architecture and `Core/mac-osx/osx-arm64` or `Core/mac-osx/osx-x64`.

**Windows PowerShell 5.1**:

```powershell
dotnet restore ./Sources/DiaConvertImageToPDF
dotnet publish ./Sources/DiaConvertImageToPDF -c Release
New-Item -ItemType Directory -Force -Path ./AsBuiltReport.Diagram/Src/Bin/Assemblies/net48
Copy-Item ./Sources/DiaConvertImageToPDF/bin/Release/net48/publish/* `
  ./AsBuiltReport.Diagram/Src/Bin/Assemblies/net48 -Recurse
```

The CI workflows in `.github/workflows/Pester.yml` and `Release.yml` are the authoritative examples for each OS/RID combination.

## Testing

Tests use Pester and PSGraph. Graphviz must be installed: `dot` is resolved from standard Unix paths on Linux/macOS, while Windows expects `AsBuiltReport.Diagram/Tools/Graphviz/bin/dot.exe`.

The repository runner installs or verifies Pester 6.2+, PSGraph 2.1.38.27+, and PSScriptAnalyzer 1.25+. It can run the complete suite and optional coverage/results output:

```powershell
.\Tests\Invoke-Tests.ps1
.\Tests\Invoke-Tests.ps1 -CodeCoverage -OutputFormat NUnitXml
```

For a focused test file, use Pester directly:

```powershell
Invoke-Pester ./Tests/Add-NodeIcon.Tests.ps1
```

Every test dot-sources `Tests/_InitializeTests.ps1`, which resolves repository/module paths, selects the binary assembly for the current PowerShell edition and platform, finds Graphviz, and imports the module. Example tests execute scripts from `Examples/` and validate generated Graphviz `.dot` content as well as output files.

## Linting

PSScriptAnalyzer runs against the PowerShell module. Use the repository settings file so the same exclusions as CI apply:

```powershell
Invoke-ScriptAnalyzer -Path ./AsBuiltReport.Diagram -Recurse `
  -Settings ./.github/workflows/PSScriptAnalyzerSettings.psd1
```

The excluded rules are `PSUseToExportFieldsInManifest`, `PSReviewUnusedParameter`, `PSUseDeclaredVarsMoreThanAssignments`, `PSAvoidGlobalVars`, and `AvoidUsingWriteHost`.

## Architecture

`AsBuiltReport.Diagram/AsBuiltReport.Diagram.psm1` is the module entry point. It selects and imports a binary assembly based on PowerShell edition and OS/architecture, then dot-sources all scripts under `Src/Public` and `Src/Private`. Despite the directory names, both sets of functions are exported; the manifest also maintains the published function list.

The normal flow is:

1. A caller creates a PSGraph graph/subgraph/node/edge object.
2. Node/table helpers such as `Add-NodeIcon`, `Add-HtmlNodeTable`, and `Add-HtmlTable` produce Graphviz HTML-like labels or register node objects through `Format-NodeObject`.
3. `New-AbrDiagram` applies diagram-level title/logo/signature/layout settings and delegates rendering to `Export-AbrDiagram`.
4. `Export-AbrDiagram` resolves Graphviz `dot`, writes DOT or raster/vector output, and routes image operations through `ConvertTo-*`, watermark, rotation, and PDF helpers.

`Sources/Diagrammer` targets .NET 10 for PowerShell Core and contains the cross-platform image/PDF cmdlets. `Sources/DiaConvertImageToPDF` targets .NET Framework 4.8 for Windows PowerShell 5.1 compatibility. Published binaries are copied into `AsBuiltReport.Diagram/Src/Bin/Assemblies/` and are not interchangeable between editions/platforms.

## Key Conventions

- Module-specific commands generally use the `Abr` prefix (`New-AbrDiagram`, `Export-AbrDiagram`, `Test-AbrLogo`); generic diagram-building helpers intentionally do not.
- Prefer the existing HTML-label helpers over constructing Graphviz HTML manually. Graphviz labels must preserve the helper-generated table/image escaping and structure.
- `IconType = 'NoIcon'` means render a node without an image. `NodeObject` switches node helpers from returning label text to registering a Graphviz node through `Format-NodeObject`.
- `AdditionalInfo` is the canonical parameter name; the misspelled `AditionalInfo` remains a compatibility alias, along with `Rows` and `RowsOrdered`. Supported input shapes include hashtables, ordered dictionaries, PSCustomObjects, and object arrays.
- `DraftMode`/`IconDebug` enables red table borders for visual debugging. Preserve these switches and aliases when changing label helpers.
- Supported diagram formats are `pdf`, `svg`, `png`, `dot`, `base64`, and `jpg`. Watermarks are applied through an intermediate image path and are not supported for DOT output.
- Default styling is font `Segoe Ui`, font color `#000000`, background `#FFFFFF`, and edge color `#71797E`.
- Use `[System.IO.Path]::DirectorySeparatorChar` or `Join-Path` for paths; the module runs on Windows PowerShell, PowerShell Core on Windows/Linux, and PowerShell Core on macOS.
- C# cmdlet classes follow the `{Verb}{Noun}Command` naming pattern. Keep PowerShell-facing binary cmdlet names and the platform-specific publish layout aligned with the module loader.
- CI tests PowerShell Core on Windows, Ubuntu, and macOS, and Windows PowerShell 5.1 on Windows only. Release packaging builds all three Core RIDs plus the net48 assembly before publishing the module.

## AI Diagram Creation Instructions

When creating or extending a diagram, use the scripts under `Examples/` as the primary implementation reference. Follow their structure and prefer composing existing PSGraph and AsBuiltReport.Diagram commands over inventing new Graphviz markup.

### Standard authoring pattern

1. Define script parameters for output path, output format, and `DraftMode`.
2. Resolve the output directory and, when icons are used, set `IconPath` to the directory containing the image files.
3. Create an `$Images` hashtable mapping logical icon names to filenames. Every filename referenced by `ImagesObj` must exist below `IconPath`; use image dimensions around 100-150 pixels when adding new icons.
4. Build the graph inside a scriptblock using `Node`, `Edge`, `SubGraph`, and `Rank`. Store the resulting object in a clearly named variable.
5. Finish with `New-AbrDiagram`, passing `InputObject`, `OutputFolderPath`, `Format`, `MainDiagramLabel`, `Filename`, `Direction`, `IconPath`, and `ImagesObj` as applicable.

Use `Examples/Example01.ps1` as the minimal no-icon node pattern. Use `Examples/Example05.ps1` for icon nodes with ordered metadata, `Examples/Example08.ps1` for multi-column node tables and `Rank`, `Examples/AdvancedExample01.ps1` for HTML-based subgraph layouts, and `Examples/AdvancedExample02.ps1` for text-box nodes. Use `Examples/Example17.ps1` when geometric L/T/Cross connector routing is required.

### Choosing diagram helpers

- Use plain `Node` with Graphviz attributes for simple rectangular or basic nodes.
- Use `Add-NodeIcon` when a node needs one icon and a label with properties. Pass metadata as an ordered `PSCustomObject` so displayed row order is deterministic.
- Use `Add-HtmlNodeTable` for farms, clusters, or repeated objects that must be arranged in columns. Use `-ColumnSize`, `-MultiIcon`, `-Subgraph`, and `-NodeObject` following the examples.
- Use `Add-HtmlSubGraph` to simulate a flexible subgraph when native Graphviz subgraphs do not provide the required table layout or edge connectivity.
- Use `Add-NodeText` for explanatory or annotation boxes, and `Add-NodeShape` for styled placeholder/endpoint nodes.
- Use `Add-NodeEdge` for labeled or styled module edges. Use native `Edge` only when direct Graphviz attributes or invisible routing junctions are needed.
- Use `Rank` to align nodes at the same layout level. Use the ShapeLine commands with invisible junction nodes for controlled L, T, inverted, or cross-shaped routing.

### Layout and output rules

- Give every Graphviz node a unique stable name; use separate display labels when the visible text differs from the node identifier.
- Group related nodes in `SubGraph` blocks with a label, border style, and color. For dense repeated layouts, prefer `Add-HtmlNodeTable`/`Add-HtmlSubGraph` over deeply nested native subgraphs.
- Use `top-to-bottom` or `left-to-right` explicitly through `New-AbrDiagram -Direction`.
- Keep icon references, logical names, and output filenames consistent with the example being adapted.
- Start with `-Format dot` while debugging layout and labels, then add `png`, `svg`, `jpg`, or `pdf` after the DOT output is correct. Use `-DraftMode` to expose table borders and routing nodes.
- Do not construct raw HTML labels when an existing helper supports the required layout. Preserve `ImagesObj`, `IconPath`, ordered metadata, and helper-generated escaping.

### Validation for generated diagrams

For a new diagram script, add a matching Pester test under `Tests/` when the behavior is intended to be maintained. Follow the example test pattern: execute the example with `-Format @('dot')`, assert that the generated file exists, and verify important node names, labels, icons, edges, and layout attributes in the DOT content. If the change is based on an existing example, update or extend its corresponding test rather than creating a duplicate test pattern.
