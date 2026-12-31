# Xbox package generation

## Purpose

The Xbox GDK packaging stage uses the MakePkg tool to turn an already-built and
properly staged Xbox title into installable package output.

The supplied command is:

```powershell
makepkg.exe pack /f chunks.xml /d .\\Build\\Xbox /pd .\\Output\\Packages
```

Run it from the repository or packaging working directory for which those relative
paths are valid.

## Inputs and output

- `chunks.xml`: title package/chunk configuration. It must match the title's
  authorized GDK packaging configuration.
- `Build\\Xbox`: staged Xbox title content produced by the Xbox GDK build.
- `Output\\Packages`: destination directory for generated package files.

The command does not compile the game, create missing staged assets, configure a
PlayFab title, or provision Xbox deployment permissions.

## PowerShell preflight

Run this preflight from the directory containing `chunks.xml`:

```powershell
$ErrorActionPreference = "Stop"

$makepkg = Get-Command "makepkg.exe" -ErrorAction Stop
$chunks = Join-Path (Get-Location) "chunks.xml"
$source = Join-Path (Get-Location) "Build\\Xbox"
$destination = Join-Path (Get-Location) "Output\\Packages"

if (-not (Test-Path -LiteralPath $chunks -PathType Leaf)) {
    throw "Missing Xbox package configuration: $chunks"
}
if (-not (Test-Path -LiteralPath $source -PathType Container)) {
    throw "Missing staged Xbox build directory: $source"
}

New-Item -ItemType Directory -Force -Path $destination | Out-Null

& $makepkg.Source pack /f $chunks /d $source /pd $destination
if ($LASTEXITCODE -ne 0) {
    throw "makepkg.exe failed with exit code $LASTEXITCODE"
}
```

## Build boundary and validation

- Run only on a Windows runner or development machine with the licensed Xbox GDK
  packaging tools installed and available on PATH.
- Keep this step in an optional Xbox-specific packaging job. It must not run in
  Linux, Android, Flutter-only, PSP, PS3, PS4, or PS5 jobs.
- Do not commit generated packages, signing material, partner credentials, or
  platform secrets.
- Treat successful package creation as a packaging result only. Validate the
  package with the applicable GDK validation tools and deploy only through an
  authorized Xbox development environment.
- Do not add this command to the current generic native CI until the repository
  has an Xbox GDK title project, a real staged build output, and the required
  licensed runner/toolchain. The current portable CMake project does not produce
  an Xbox title package.

## Current status

This documents the requested MakePkg command and its build boundary. No Xbox GDK
package was generated in this repository environment, and no GDK toolchain or
title package inputs are present in the current checkout.
