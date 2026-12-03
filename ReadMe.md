# CleanupScript

**LAB RESET & ANTI-VIRUS UTILITY**

## What This Tool Does

1. **Immunization**: Disables Windows Script Host to stop VBS/JS viruses.
2. **XAMPP Clean**: Wipes student web projects and custom databases (keeps phpMyAdmin and system tables safe).
3. **Virus Removal**: Hunts and deletes hidden/system files in user folders.
4. **Restoration**: Wipes the Desktop/Start Menu and replaces them with "Master" shortcuts.
5. **USB FIX**: Automatically repairs "Shortcut Viruses" on connected USB drives.

## How to Use

1. Place the 'CleanupScript' folder on the C: drive.
2. Double-click 'RESET Profile.cmd'.
3. Wait for the beeps and for the Desktop to reappear.

## How to Update Master Shortcuts

1. Set up one PC exactly how you want it (Icons, Shortcuts).
2. Open 'CleanupProfile.ps1' in Notepad.
3. Change `$CaptureMode = $false` to `$CaptureMode = $true`.
4. Run 'RESET Profile.cmd'. It will backup your icons to the MasterShortcuts folder.
5. Change `$CaptureMode` back to `$false` and save.

## Maintenance

- Logs are saved to C:\ and auto-delete after 7 days.
- If XAMPP doesn't start, ensure the service names are 'Apache2.4' and 'mysql'.