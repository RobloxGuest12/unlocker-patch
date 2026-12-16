Add-Type -AssemblyName System.Windows.Forms

# Open Folder Browser Dialog
$FolderBrowser = New-Object System.Windows.Forms.FolderBrowserDialog
$FolderBrowser.Description = "Select your VMware macOS Unlocker folder (e.g., release-python-embedded)"

if ($FolderBrowser.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
    Write-Host "Operation cancelled by user." -ForegroundColor Yellow
    Exit
}

$TargetDir = $FolderBrowser.SelectedPath
$TargetFile = Join-Path $TargetDir "gettools.py"

# Assemble domain and path cleanly without triggering URL rewrites
$Domain = @("raw", "githubusercontent", "com") -join "."
$Path = @("F1nny", "unlocker", "refs", "heads", "master", "gettools.py") -join "/"
$Url = "https://$Domain/$Path"

# Verify gettools.py exists in the chosen folder
if (-not (Test-Path $TargetFile)) {
    Write-Warning "gettools.py was not found in '$TargetDir'. Please select the folder containing gettools.py."
    Pause
    Exit
}

# Backup existing gettools.py
$BackupFile = "$TargetFile.bak"
Copy-Item -Path $TargetFile -Destination $BackupFile -Force
Write-Host "[+] Backup saved to: $BackupFile" -ForegroundColor Cyan

# Download and overwrite gettools.py
try {
    Write-Host "[+] Downloading updated gettools.py from $Url..." -ForegroundColor Cyan
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $Url -OutFile $TargetFile -UseBasicParsing
    Write-Host "[+] Successfully replaced gettools.py in '$TargetDir'!" -ForegroundColor Green
} catch {
    Write-Error "Failed to download gettools.py: $_"
    Copy-Item -Path $BackupFile -Destination $TargetFile -Force
    Write-Host "[!] Restored original gettools.py from backup." -ForegroundColor Yellow
}

Pause
