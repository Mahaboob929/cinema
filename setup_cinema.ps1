# 1. Configuration
$InstallDir = "C:\Services\CinemaService"
$MegaLink = "https://mega.nz/file/D3wElbaI#1BfSrDKeh7WZ7XwMNkZwkv61UYZrNRIxbEwV2Ww5M7M"
$WinSWExeSource = "C:\Path\To\Your\Downloaded\WinSW.exe" # <-- UPDATE THIS PATH to where you downloaded the WinSW executable
$TargetExeName = "software.exe"

# 2. Setup Directory
if (!(Test-Path $InstallDir)) { New-Item -Path $InstallDir -ItemType Directory -Force }
Set-Location -Path $InstallDir

# 3. Download from Mega (Ensure megatools is in your PATH)
Write-Host "Downloading software..."
megatools dl $MegaLink --path $InstallDir
# Note: Rename the downloaded file to your target name
Rename-Item "$InstallDir\*" $TargetExeName -ErrorAction SilentlyContinue

# 4. Setup Service Wrapper (Renaming WinSW to cinema.exe)
Copy-Item $WinSWExeSource -Destination "$InstallDir\cinema.exe"

# 5. Create Configuration XML (Targeting 'cinema')
$XmlContent = @"
<service>
  <id>cinema</id>
  <name>cinema</name>
  <description>Auto-start wrapper for cinema application</description>
  <executable>$InstallDir\$TargetExeName</executable>
  <startmode>Automatic</startmode>
</service>
"@
$XmlContent | Out-File -FilePath "$InstallDir\cinema.xml" -Encoding utf8

# 6. Install and Start Service
& "$InstallDir\cinema.exe" install
& "$InstallDir\cinema.exe" start

# 7. Setup Time-Based Execution (Example: Start at 08:00 AM daily)
schtasks /create /tn "Cinema_Daily_Start" /tr "'$InstallDir\cinema.exe' start" /sc daily /st 08:00

Write-Host "Service 'cinema' installed and Scheduled Task created."
