# install.ps1 — install the latest podstack release on Windows.
#
#   irm https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.ps1 | iex
#
# Installs podstack.exe to %LOCALAPPDATA%\Podstack\bin and adds that
# directory to the user PATH.
#
# Environment:
#   PODSTACK_VERSION      tag to install, e.g. v1.1.0 (default: latest release)
#   PODSTACK_INSTALL_DIR  install directory

$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

$Repo = 'Podstack-ai/podstack-cli-releases'
$Api = "https://api.github.com/repos/$Repo"
$Download = "https://github.com/$Repo/releases/download"

function Note([string]$Message) { Write-Host "==> $Message" }

$Arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64' -or $env:PROCESSOR_ARCHITEW6432 -eq 'ARM64') {
  'arm64'
} elseif ($env:PROCESSOR_ARCHITECTURE -eq 'AMD64' -or $env:PROCESSOR_ARCHITEW6432 -eq 'AMD64') {
  'amd64'
} else {
  throw "install.ps1: unsupported architecture: $env:PROCESSOR_ARCHITECTURE"
}

$Version = $env:PODSTACK_VERSION
if ([string]::IsNullOrWhiteSpace($Version)) {
  Note 'Fetching latest release tag'
  $Release = Invoke-RestMethod -Uri "$Api/releases/latest"
  $Version = $Release.tag_name
  if ([string]::IsNullOrWhiteSpace($Version)) { throw 'install.ps1: could not determine the latest release tag' }
}

$ZipName = "podstack_windows_$Arch.zip"
Note "Installing podstack $Version for windows/$Arch"

$Dest = if ([string]::IsNullOrWhiteSpace($env:PODSTACK_INSTALL_DIR)) {
  Join-Path $env:LOCALAPPDATA 'Podstack\bin'
} else {
  $env:PODSTACK_INSTALL_DIR
}
New-Item -ItemType Directory -Force -Path $Dest | Out-Null

$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("podstack-" + [guid]::NewGuid().ToString('n'))
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null
try {
  $ZipPath = Join-Path $Tmp $ZipName
  Note "Downloading $ZipName"
  Invoke-WebRequest -Uri "$Download/$Version/$ZipName" -OutFile $ZipPath -UseBasicParsing

  Note 'Downloading checksums.txt'
  $SumsPath = Join-Path $Tmp 'checksums.txt'
  Invoke-WebRequest -Uri "$Download/$Version/checksums.txt" -OutFile $SumsPath -UseBasicParsing
  $Expected = $null
  foreach ($Line in [System.IO.File]::ReadAllLines($SumsPath)) {
    $Trimmed = $Line.Trim().TrimStart([char]0xFEFF)
    if ($Trimmed.EndsWith($ZipName)) {
      $Expected = $Trimmed.Split(@(' ', "`t"), [System.StringSplitOptions]::RemoveEmptyEntries)[0].ToLowerInvariant()
    }
  }
  if (-not $Expected) {
    $Preview = [System.IO.File]::ReadAllText($SumsPath)
    if ($Preview.Length -gt 180) { $Preview = $Preview.Substring(0, 180) }
    throw "install.ps1: no checksum entry for $ZipName. checksums preview: $Preview"
  }
  $Actual = (Get-FileHash -Algorithm SHA256 -Path $ZipPath).Hash.ToLowerInvariant()
  if ($Actual -ne $Expected) { throw "install.ps1: checksum mismatch: expected $Expected got $Actual" }

  Note 'Extracting'
  Expand-Archive -Path $ZipPath -DestinationPath $Tmp -Force
  $Exe = Get-ChildItem -Path $Tmp -Recurse -Filter 'podstack.exe' | Select-Object -First 1
  if (-not $Exe) { throw 'install.ps1: zip did not contain podstack.exe' }
  Copy-Item -Force $Exe.FullName (Join-Path $Dest 'podstack.exe')
}
finally {
  Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}

$UserPath = [Environment]::GetEnvironmentVariable('Path', 'User')
$Parts = @()
if ($UserPath) { $Parts = $UserPath.Split(';') | Where-Object { $_ -ne '' } }
$DestKey = $Dest.TrimEnd('\')
$Already = $false
foreach ($Part in $Parts) {
  if ($Part.TrimEnd('\') -ieq $DestKey) { $Already = $true }
}
if (-not $Already) {
  $NewPath = if ([string]::IsNullOrEmpty($UserPath)) { $Dest } else { "$Dest;$UserPath" }
  [Environment]::SetEnvironmentVariable('Path', $NewPath, 'User')
  Note "Added $Dest to the user PATH. Open a new terminal to use podstack."
}
$env:Path = "$Dest;" + $env:Path

Note "Installed: $(Join-Path $Dest 'podstack.exe')"
& (Join-Path $Dest 'podstack.exe') version
