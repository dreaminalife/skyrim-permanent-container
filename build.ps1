# Compiles the scripts and packs the mod into build\Permanent Container-<version>.zip, for MO2 or Vortex.
# Usage: powershell -ExecutionPolicy Bypass -File .\build.ps1 -Version 0.2.0
param(
    [Parameter(Mandatory = $true)][string]$Version,
    [string]$GamePath = "D:\SteamLibrary\steamapps\common\Skyrim Special Edition",
    [string]$SkyUIPath = "D:\Modding\PapyrusDeps\SkyUI", # The SkyUI SDK, only for compiling
    [string]$Downloads = "" # A folder to copy the zip to, such as MO2's downloads
)
$ErrorActionPreference = "Stop"

$Repo = $PSScriptRoot
$Stage = Join-Path $Repo "build\stage"
$Zip = Join-Path $Repo "build\Permanent Container-$Version.zip"
$Dll = Join-Path $Repo "SKSE\Plugins\PermanentContainer.dll" # From the Build run on GitHub
$Imports = @(
    "$Repo\Scripts\Source",
    "$SkyUIPath\Scripts\Source",
    "$GamePath\Data\Scripts\Source", # SKSE, must come before the game's own
    "$GamePath\Data\Source\Scripts"
) -join ";"

if (-not (Test-Path $Dll)) { throw "SKSE\Plugins\PermanentContainer.dll is missing. Download it from the Build run on GitHub." }
if (Test-Path $Stage) { Remove-Item $Stage -Recurse -Force }
if (Test-Path $Zip) { Remove-Item $Zip -Force }
New-Item -ItemType Directory -Force "$Stage\Scripts\Source" | Out-Null

# The compiler writes the Windows user name and the PC's name into every script. The game doesn't use them, so they're overwritten
function Clear-BuildNames([string]$Path) {
    $bytes = [IO.File]::ReadAllBytes($Path)
    $at = 16 # After the fixed part of the header come three texts, each with its length first: source file, user, PC
    foreach ($field in "source", "user", "computer") {
        $length = $bytes[$at] * 256 + $bytes[$at + 1]
        $at += 2
        if ($field -ne "source") {
            for ($i = 0; $i -lt $length; $i++) { $bytes[$at + $i] = [byte][char]"x" }
        }
        $at += $length
    }
    [IO.File]::WriteAllBytes($Path, $bytes)
}

Push-Location "$Repo\Scripts\Source"
try {
    foreach ($source in Get-ChildItem "$Repo\Scripts\Source\*.psc") {
        & "$GamePath\Papyrus Compiler\PapyrusCompiler.exe" $source.Name -f="TESV_Papyrus_Flags.flg" -i="$Imports" -o="$Stage\Scripts" -q
        $compiled = Join-Path $Stage "Scripts\$($source.BaseName).pex"
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path $compiled)) { throw "$($source.Name) doesn't compile." }
        Clear-BuildNames $compiled
        Copy-Item $source.FullName "$Stage\Scripts\Source\"
    }
}
finally {
    Pop-Location
}
Copy-Item "$Repo\PermanentContainer.esp" $Stage
New-Item -ItemType Directory -Force "$Stage\SKSE\Plugins" | Out-Null
Copy-Item $Dll "$Stage\SKSE\Plugins\"

# The GPL requires the license and the notices to come with the download
Copy-Item "$Repo\LICENSE.txt", "$Repo\THIRD-PARTY-NOTICES.txt" $Stage
Copy-Item "$Repo\README.md" "$Stage\README.txt"

# Not Compress-Archive: Windows PowerShell's writes backslashes into the paths, which some tools can't read
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::Open($Zip, "Create")
try {
    foreach ($file in Get-ChildItem $Stage -Recurse -File) {
        $name = $file.FullName.Substring($Stage.Length + 1).Replace("\", "/")
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $file.FullName, $name) | Out-Null
    }
}
finally {
    $archive.Dispose()
}
Write-Host "Built $Zip"

if ($Downloads) {
    Copy-Item $Zip $Downloads
    Write-Host "Copied it to $Downloads"
}
