Project Name:
PowerShell Backup Script with SQLite Logging

Author:
Marius Morf

Date:
December 2025 / January 2026

Description:
This PowerShell script is used to create backups of files from a specified source directory.
The backup is created as a ZIP archive and stored in a user-defined destination directory.
The user can specify a file extension to determine which files should be included in the backup.

Each backup operation is logged in a local SQLite database, storing the number of backed up
files and the creation date. Additionally, the script is able to display statistics about
previous backups and show the number of files from the last backup using a text file.

The script is menu-driven and runs interactively in the PowerShell console.

------------------------------------------------------------

Features:
- Create ZIP backups of files with a specific file extension
- Automatic naming of backup archives using the current date (YYYY-MM-DD)
- Validation of user input (paths, file extension)
- Logging of backup statistics in a SQLite database
- Display total number of backed up files
- Display number of files from the last backup
- Error handling for invalid input and empty directories

------------------------------------------------------------

Requirements:
- Windows 7 or newer (Windows 10 / 11 recommended)
- PowerShell (PowerShell 5.1)
- SQLite ODBC Driver installed (https://www.ch-werner.de/sqliteodbc/)
- Existing SQLite database file: backup.db
- Read and write permissions for source, destination and script directory

------------------------------------------------------------

Files used by the script:
- backup.ps1           -> Main PowerShell script
- backup.db            -> SQLite database for logging backup entries
- file_count.txt       -> Text file storing the number of files from the last backup
- README.txt           -> This documentation file

------------------------------------------------------------

Menu Options:
1) Create Backup
   - Prompts the user for:
     - File extension
     - Source directory
     - Destination directory
   - Creates a ZIP archive and logs the backup in the database

2) Show Statistics
   - Displays the total number of files backed up across all backups
   - Data is read from the SQLite database

3) Show Last Backup Entry
   - Displays the number of files from the most recent backup
   - Data is read from the file file_count.txt

4) Exit
   - Terminates the script

------------------------------------------------------------

Usage:
1. Open PowerShell
2. Navigate to the script directory
3. Run the script:
   powershell -ExecutionPolicy Bypass -File backup.ps1
4. Follow the on-screen menu instructions

------------------------------------------------------------

Notes:
- The database file "backup.db" must already exist before running the script.
- The script will automatically create the file "file_count.txt" if it does not exist.
- No backup is created if the source directory is empty or no files match the given extension.
- Screenshots and test cases are documented separately in the project documentation.

------------------------------------------------------------

License:
This script was created for educational purposes.
No warranty is provided.