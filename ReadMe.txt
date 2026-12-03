==================================================
LAB RESET & ANTI-VIRUS UTILITY
==================================================

WHAT THIS TOOL DOES:
1.  IMMUNIZATION: Disables Windows Script Host to stop VBS/JS viruses.
2.  XAMPP CLEAN: Wipes student web projects and custom databases 
    (Keeps phpMyAdmin and system tables safe).
3.  VIRUS REMOVAL: Hunts and deletes hidden/system files in user folders.
4.  RESTORATION: Wipes the Desktop/Start Menu and replaces them with 
    your "Master" shortcuts.
5.  USB FIX: Automatically repairs "Shortcut Viruses" on connected USB drives.

HOW TO USE:
1.  Place the folder 'Script' on the C: drive.
2.  Double-click 'RESET Profile.cmd'.
3.  Wait for the beeps and for the Desktop to reappear.

HOW TO UPDATE MASTER SHORTCUTS:
1.  Set up one PC exactly how you want it (Icons, Shortcuts).
2.  Open 'ProfileCleanup.ps1' in Notepad.
3.  Change '$CaptureMode = $false' to '$CaptureMode = $true'.
4.  Run 'RESET Profile.cmd'. It will backup your icons to the MasterShortcuts folder.
5.  Change '$CaptureMode' back to '$false' and save.

MAINTENANCE:
- Logs are saved to C:\ and auto-delete after 7 days.
- If XAMPP doesn't start, ensure the service names are 'Apache2.4' and 'mysql'.
==================================================