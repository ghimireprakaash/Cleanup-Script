# --- MODE SELECTION ---
$CaptureMode = $false   # Set to $true once to backup "Perfect" shortcuts
$DryRun      = $true   # Set to $true to test without deleting
$DoShutdown  = $false  

# --- CONFIGURATION ---
$LogFile = "C:\PurgeLog_$(Get-Date -Format 'yyyyMMdd_HHmm').log"
$MasterBase = Join-Path -Path $PSScriptRoot -ChildPath "MasterShortcuts"
$HtdocsPath = "C:\xampp\htdocs"
$MysqlDataPath = "C:\xampp\mysql\data"

# Preservation Lists
$KeepInHtdocs = @("dashboard", "img", "webalizer", "xampp", "index.php", "favicon.ico", "applications.html")
$KeepInMysql  = @("mysql", "performance_schema", "phpmyadmin", "test", "ibdata1", "ib_logfile0", "ib_logfile1", "multi-master.info")
$RootExclusions = @("Windows", "Program Files", "Program Files (x86)", "Users", "PerfLogs", "AppData", "Recovery", "System Volume Information", "Intel", "Drivers", "Script", "xampp", "MSOCache", "Config.msi", "ProgramData", "$Recycle.Bin", "$WinREAgent", "bootmgr", "BOOTNXT")

# Processes to Kill
$AppsToClose = @("chrome", "msedge", "outlook", "winword", "excel", "powerpnt", "explorer", "teams", "officeclicktorun", "wscript", "cscript", "cmd", "httpd", "mysqld")

function Write-Log {
    param([string]$Message, [ConsoleColor]$Color = "White")
    $Full = "[$(Get-Date -Format 'HH:mm:ss')] $Message"
    Write-Host $Full -ForegroundColor $Color
    $Full | Out-File -FilePath $LogFile -Append
}

# Ensure Admin
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "CRITICAL: RUN AS ADMINISTRATOR!" -ForegroundColor Red; exit
}

# --- 2. HARVESTER MODE (AUTO-BACKUP) ---
if ($CaptureMode) {
    Write-Log "!!! CAPTURE MODE: BACKING UP MASTER SHORTCUTS !!!" -Color Magenta
    $M_Desk = New-Item (Join-Path $MasterBase "Desktop") -ItemType Directory -Force
    $M_Start = New-Item (Join-Path $MasterBase "StartMenu") -ItemType Directory -Force
    Get-ChildItem "$env:USERPROFILE\Desktop" -Filter *.lnk | Copy-Item -Destination $M_Desk -Force
    Get-ChildItem "C:\ProgramData\Microsoft\Windows\Start Menu\Programs" -Recurse -Include *.lnk | Copy-Item -Destination $M_Start -Force
    Write-Log "SUCCESS: Master backup complete." -Color Green; pause; exit
}

# --- 3. IMMUNIZATION & LOCKDOWN ---
Write-Log "Immunizing System..." -Color Cyan
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows Script Host\Settings" -Name "Enabled" -Value 0 -ErrorAction SilentlyContinue

# Clean Connected USBs
Get-Volume | Where-Object { $_.DriveType -eq 'Removable' -and $_.DriveLetter -ne $null } | ForEach-Object {
    $Root = "$($_.DriveLetter):\"
    Get-ChildItem $Root -Filter *.lnk | Remove-Item -Force -ErrorAction SilentlyContinue
    attrib -s -h -r /s /d "$($Root)*.*"
}

# --- 4. PURGE START ---
Write-Log "Stopping Web Services & Releasing Locks..." -Color Yellow
$Services = @("Apache2.4", "mysql")
foreach ($Svc in $Services) {
    if (Get-Service -Name $Svc -ErrorAction SilentlyContinue) {
        Stop-Service -Name $Svc -Force -ErrorAction SilentlyContinue
        $timeout = 0
        while ((Get-Service $Svc).Status -ne 'Stopped' -and $timeout -lt 10) { Start-Sleep -Seconds 1; $timeout++ }
    }
}

foreach ($App in $AppsToClose) { Stop-Process -Name $App -Force -ErrorAction SilentlyContinue }
Start-Sleep -Seconds 1

if (-not $DryRun) {
    # XAMPP Cleaning
    Write-Log "Cleaning XAMPP Assets..." -Color Gray
    Get-ChildItem $HtdocsPath -Force | Where-Object { $KeepInHtdocs -notcontains $_.Name } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Get-ChildItem $MysqlDataPath -Force | Where-Object { $KeepInMysql -notcontains $_.Name } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item "C:\xampp\php\logs\*.log", "C:\xampp\mysql\data\*.err" -Force -ErrorAction SilentlyContinue

    # Root C:\ Cleaning
    Write-Log "Cleaning Root C:\" -Color Gray
    Get-ChildItem "C:\" -Force | Where-Object { $RootExclusions -notcontains $_.Name } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

    # User Profile Deep Clean (Hidden Malware Removal)
    $TargetProfiles = Get-ChildItem "C:\Users" -Directory | Where-Object { $_.Name -like "Lab*" }
    foreach ($Profile in $TargetProfiles) {
        Write-Log "Deep Cleaning Profile: $($Profile.Name)" -Color Green
        $Zones = @{ "Desktop" = "$($Profile.FullName)\Desktop"; "StartMenu" = "$($Profile.FullName)\AppData\Roaming\Microsoft\Windows\Start Menu\Programs"; "Documents" = "$($Profile.FullName)\Documents" }
        
        foreach ($Z in $Zones.Keys) {
            $Path = $Zones[$Z]
            if (Test-Path $Path) {
                # Kill hidden/system malware files (Anti-Shortcut Virus)
                Get-ChildItem $Path -Force -Recurse | Where-Object { $_.Attributes -match "Hidden" -or $_.Attributes -match "System" } | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
                
                # Replace Desktop/StartMenu with Master
                if ($Z -ne "Documents") {
                    Get-ChildItem $Path -Recurse | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
                    if (Test-Path (Join-Path $MasterBase $Z)) { 
                        Copy-Item "$(Join-Path $MasterBase $Z)\*" $Path -Force -Recurse 
                    }
                }
            }
        }
    }
}

# --- 5. RESTART & LOG MAINTENANCE ---
Write-Log "Restarting Shell & Services..." -Color Cyan
net start Apache2.4 2>$null
net start mysql 2>$null
if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { start explorer.exe }

# Refresh Public Desktop Shortcut
$Launcher = Join-Path $PSScriptRoot "RESET_LAB.cmd"
$WshShell = New-Object -ComObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("C:\Users\Public\Desktop\RESET_LAB.lnk")
$Shortcut.TargetPath = $Launcher
$Shortcut.IconLocation = "shell32.dll, 238"
$Shortcut.Save()

# Self-Clean Logs (Keep 7 days)
Get-ChildItem "C:\PurgeLog_*.log" | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } | Remove-Item -Force

Write-Log "LAB RESET COMPLETE." -Color Green
for($i=0; $i -lt 3; $i++) { [Console]::Beep(1000, 200); Start-Sleep -Milliseconds 100 }
if ($DoShutdown) { Stop-Computer -Force }