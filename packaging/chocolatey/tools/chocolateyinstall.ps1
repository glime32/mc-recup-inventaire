$ErrorActionPreference = 'Stop'
$tools = Split-Path -Parent $MyInvocation.MyCommand.Definition

Install-ChocolateyZipPackage -PackageName 'mc-recup-inventaire' `
    -Url64bit 'https://github.com/glime32/mc-recup-inventaire/releases/download/v1.1.0/mc-recup-inventaire-1.1.0-windows-x86_64.zip' `
    -Checksum64 '2ebbb09e904f09a60534971601f2a1a970ccbd7b5d41f64f2efc51b1ae5d8123' -ChecksumType64 'sha256' `
    -UnzipLocation $tools

# keeps Chocolatey from putting the bundled Python on the PATH
Get-ChildItem "$tools\runtime" -Filter *.exe | ForEach-Object { Set-Content -Path "$($_.FullName).ignore" -Value '' }
