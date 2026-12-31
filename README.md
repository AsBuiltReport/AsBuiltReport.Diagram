<p align="center">
    <a href="https://www.asbuiltreport.com/">
        <img src="https://raw.githubusercontent.com/AsBuiltReport/.github/main/assets/repo-banners/AsBuiltReport.Diagram.png" alt="AsBuiltReport.Diagram" width="880"></a>
</p>
<p align="center">
    <a href="https://www.powershellgallery.com/packages/AsBuiltReport.Diagram/" alt="PowerShell Gallery Version">
        <img src="https://img.shields.io/powershellgallery/v/AsBuiltReport.Diagram.svg?color=1F5FD0" /></a>
    <a href="https://www.powershellgallery.com/packages/AsBuiltReport.Diagram/" alt="PS Gallery Downloads">
        <img src="https://img.shields.io/powershellgallery/dt/AsBuiltReport.Diagram.svg?color=012456" /></a>
    <a href="https://www.powershellgallery.com/packages/AsBuiltReport.Diagram/" alt="PS Platform">
        <img src="https://img.shields.io/powershellgallery/p/AsBuiltReport.Diagram.svg?color=FFD02B" /></a>
</p>
<p align="center">
    <a href="https://github.com/AsBuiltReport/AsBuiltReport.Diagram/graphs/commit-activity" alt="GitHub Last Commit">
        <img src="https://img.shields.io/github/last-commit/rebelinux/AsBuiltReport.Diagram/master.svg" /></a>
    <a href="https://raw.githubusercontent.com/rebelinux/AsBuiltReport.Diagram/master/LICENSE" alt="GitHub License">
        <img src="https://img.shields.io/github/license/rebelinux/AsBuiltReport.Diagram.svg" /></a>
    <a href="https://github.com/AsBuiltReport/AsBuiltReport.Diagram/graphs/contributors" alt="GitHub Contributors">
        <img src="https://img.shields.io/github/contributors/rebelinux/AsBuiltReport.Diagram.svg?color=012456"/></a>
</p>
<p align="center">
    <a href="https://twitter.com/rebelinux" alt="Twitter">
            <img src="https://img.shields.io/twitter/follow/rebelinux.svg?style=social"/></a>
</p>

<p align="center">
    <a href='https://ko-fi.com/F1F8DEV80' target='_blank'><img height='36' style='border:0px;height:36px;' src='https://ko-fi.com/img/githubbutton_sm.svg' border='0' alt='Want to keep alive this project? Support me on Ko-fi' /></a>
</p>

AsBuiltReport.Diagram is a PowerShell module that provides a foundational framework for creating sophisticated diagrams. It serves as a required dependency for individual diagram modules, which generate diagrams tailored to specific products or technologies.

# <img src="https://raw.githubusercontent.com/AsBuiltReport/.github/main/assets/section-icons/getting-started.svg" alt="" width="28" height="28" align="top"> Getting Started

The following simple list of instructions will get you started with the AsBuiltReport.Diagram module.

## <img src="https://raw.githubusercontent.com/AsBuiltReport/.github/main/assets/section-icons/supported-versions.svg" alt="" width="24" height="24" align="top"> Supported Versions
### **PowerShell**
This module is compatible with the following PowerShell versions;

| Windows PowerShell 5.1 | Windows/Linux/MacOs PowerShell 7 |
| :--------------------: | :------------------------------: |
|   :white_check_mark:   |        :white_check_mark:        |

## <img src="https://raw.githubusercontent.com/AsBuiltReport/.github/main/assets/section-icons/system-requirements.svg" alt="" width="24" height="24" align="top"> System Requirements

PowerShell 5.1/7, and the following PowerShell modules are required for generating a AsBuiltReport.Diagram diagram.

- [PSGraph Module](https://github.com/KevinMarquette/PSGraph)

## <img src="https://raw.githubusercontent.com/AsBuiltReport/.github/main/assets/section-icons/module-installation.svg" alt="" width="24" height="24" align="top"> Module Installation

### PowerShell
#### Online Installation

For an online installation, install the `AsBuiltReport.Diagram` module using the [PowerShell Gallery](https://www.powershellgallery.com/packages?q=AsBuiltReport.Diagram);

```powershell
# Install AsBuiltReport.Diagram module
Install-Module -Name 'AsBuiltReport.Diagram' -Repository 'PSGallery' -Scope 'CurrentUser'
```

#### Offline Installation

For an offline installation, perform the following steps from a machine with internet connectivity;

Save the required `AsBuiltReport.Diagram` module to a specified folder.

```powershell
# Save AsBuiltReport.Diagram module
Save-Module -Name 'AsBuiltReport.Diagram' -Repository 'PSGallery' -Path '<Folder Path>'
```

Copy the downloaded `AsBuiltReport.Diagram` module folder to a location that can be made accessible to the offline system.
e.g. USB Flash Drive, Internal File Share etc.

On the offline system, open a PowerShell console window and run the following command to determine the PowerShell module path.

**Windows**

```powershell title=""
$env:PSModulePath -Split ';'
```

Copy the downloaded `AsBuiltReport.Diagram` module folder to a folder specified in the `$env:PSModulePath` output.

#### Graphviz Linux/MacOS Installation

Linux & MacOs require the installation of Graphviz to be able to generate the diagram:

**Linux**

##### "Debian*, Ubuntu*"


```bash title="Debian*, Ubuntu*"
sudo apt install graphviz
```

##### "Fedora project*, Rocky Linux, Redhat Enterprise Linux, or CentOS*"

```bash title="Fedora project*, Rocky Linux, Redhat Enterprise Linux, or CentOS*"
sudo dnf install graphviz
```

**MacOs**

##### "MacPorts* provides both stable and development versions of Graphviz and the Mac GUI Graphviz.app. These can be obtained via the ports graphviz, graphviz-devel, graphviz-gui and graphviz-gui-devel."


```bash title="MacPorts"
sudo port install graphviz
```

##### "Homebrew* has a Graphviz port."

```bash title="Homebrew"
brew install graphviz
```

### <img src="https://raw.githubusercontent.com/AsBuiltReport/.github/main/assets/section-icons/example-index.svg" alt="" width="20" height="20" align="top"> Examples

The [`Examples`](./Examples) directory contains runnable scripts that introduce PSGraph and
AsBuiltReport.Diagram features progressively. Each script accepts `-Path`, `-Format`, and
`-DraftMode` parameters. `-Path` must point to an existing output directory; the default is
`~/Desktop`. Use `-Format dot` first when troubleshooting labels or layout.

#### Running an example

From the repository root, install the module dependencies and run an example with PowerShell:

```powershell
# Generate a PNG in the specified directory
./Examples/Example05.ps1 -Path ./output -Format png

# Generate DOT output for inspection
./Examples/Example08.ps1 -Path ./output -Format dot -DraftMode $true
```

Graphviz is required to render formats such as `png`, `jpg`, `svg`, and `pdf`. DOT output is
useful for checking generated Graphviz markup without opening an image. Examples that use icons
load them from [`Examples/Icons`](./Examples/Icons); keep the icon names and paths unchanged when
adapting those scripts.

#### Example index

| Example | Demonstrates | Primary module |
| --- | --- | --- |
| [Example01](./Examples/Example01.ps1) | Basic nodes and a three-tier diagram | PSGraph |
| [Example02](./Examples/Example02.ps1) | Basic edges | PSGraph |
| [Example03](./Examples/Example03.ps1) | Edge `minlen` layout control | PSGraph |
| [Example04](./Examples/Example04.ps1) | Grouping nodes with `SubGraph` | PSGraph |
| [Example05](./Examples/Example05.ps1) | Icon nodes and ordered metadata with `Add-NodeIcon` | AsBuiltReport.Diagram |
| [Example06](./Examples/Example06.ps1) | Draft-mode table borders | AsBuiltReport.Diagram |
| [Example07](./Examples/Example07.ps1) | Aligning nodes with `Rank` | PSGraph |
| [Example08](./Examples/Example08.ps1) | Multi-column tables with `Add-HtmlNodeTable` | AsBuiltReport.Diagram |
| [Example09](./Examples/Example09.ps1) | Multiple icons in `Add-HtmlNodeTable` | AsBuiltReport.Diagram |
| [Example10](./Examples/Example10.ps1) | Image nodes with `Add-NodeImage` | AsBuiltReport.Diagram |
| [Example11](./Examples/Example11.ps1) | HTML tables with `Add-HtmlTable` | AsBuiltReport.Diagram |
| [Example12](./Examples/Example12.ps1) | Watermarks on rendered output | AsBuiltReport.Diagram |
| [Example13](./Examples/Example13.ps1) | Diagram signatures | AsBuiltReport.Diagram |
| [Example14](./Examples/Example14.ps1) | Styled endpoint nodes with `Add-NodeShape` | AsBuiltReport.Diagram |
| [Example15](./Examples/Example15.ps1) | Spacing nodes with `Add-NodeSpacer` | AsBuiltReport.Diagram |
| [Example16](./Examples/Example16.ps1) | Labeled and styled edges with `Add-NodeEdge` | AsBuiltReport.Diagram |
| [Example17](./Examples/Example17.ps1) | Geometric connector routing with `ShapeLine` | AsBuiltReport.Diagram |
| [Example18](./Examples/Example18.ps1) | Card-style nodes with `Add-NodeCard` | AsBuiltReport.Diagram |
| [Example19](./Examples/Example19.ps1) | Card nodes with subtitles, logical icons, and metadata | AsBuiltReport.Diagram |
| [AdvancedExample01](./Examples/AdvancedExample01.ps1) | Flexible HTML subgraph layouts with `Add-HtmlSubGraph` | AsBuiltReport.Diagram |
| [AdvancedExample02](./Examples/AdvancedExample02.ps1) | Text-box and annotation nodes with `Add-NodeText` | AsBuiltReport.Diagram |


## <img src="https://raw.githubusercontent.com/AsBuiltReport/.github/main/assets/section-icons/known-issues.svg" alt="" width="24" height="24" align="top"> Known Issues
