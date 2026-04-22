<#
Backup Script in PowerShell

Author: Marius Morf
Date: 05.01.2026
Version: 1.0

This script creates backups of files with a specific extension from a source folder
to a destination folder. It stores backup statistics in a SQLite database and writes
the number of processed files to a text file.

Requirements:
- Windows 7 or higher
- PowerShell 5 or higher
- SQLite ODBC Driver installed
- Existing database file "backup.db"
- Write permissions in script directory

Usage:
1. Start terminal
2. Switch to directory where the script is
3. Start the script
#>

# Get script directory
$scriptDir = $PSScriptRoot

# Check if backup.db file exists
$dbFile = Join-Path $scriptDir "backup.db"

if(!(Test-Path $dbFile)) {
    Write-Host "Database not found. Creating new database..." -ForegroundColor Cyan
    New-Item -Path $dbFile -ItemType File | Out-Null
}

# Load SQLite ODBC assembly
Add-Type -AssemblyName System.Data

# Set database connection
$connectionSettings = "Driver={SQLite3 ODBC Driver};Database=backup.db;"
$connection = New-Object System.Data.Odbc.OdbcConnection($connectionSettings)

# Try to connect with database
try {
    $connection.Open()
}

catch {
    Write-Host "Database connection failed: $_" -ForegroundColor Red
    exit
}

# Check if table Backup exists
$sqlCreateTable = @"
CREATE TABLE IF NOT EXISTS Backups (
    ID INTEGER PRIMARY KEY AUTOINCREMENT,
    Files INTEGER NOT NULL,
    Date TEXT NOT NULL
);
"@

$cmd = $connection.CreateCommand()
$cmd.CommandText = $sqlCreateTable
$cmd.ExecuteNonQuery() | Out-Null

# Main loop
do {
    $menuInput = Read-Host "1) Create backup (manual)`n2) Show stats`n3) Show last entry`n4) Exit"

    if($menuInput -notmatch '^[1-4]$') {
        Write-Host "Menu input invalid" -ForegroundColor Red
        break
    }

    switch($menuInput) {

        # Create backup
        1 {
            # Get file extension
            $fileExt = Read-Host "Enter file extension (ex. txt)"
            if ($fileExt -notmatch '^[A-Za-z0-9]{1,5}$') {
                Write-Host "Filetype invalid" -ForegroundColor Red
                break
            }

            # Get source path
            $source = Read-Host "Enter source path"
            if (!(Test-Path $source)) {
                Write-Host "Source path does not exist!" -ForegroundColor Red
                break
            }

            # Get files that match the extension
            $sourceFiles = Get-ChildItem -Path $source -File -Filter "*.$fileExt"
            if ($sourceFiles.Count -eq 0) {
                Write-Host "No files with extension $fileExt found in source folder." -ForegroundColor Yellow
                break
            }

            # Get destination path
            $destination = Read-Host "Enter destination path"
            if (!(Test-Path $destination)) {
                Write-Host "Destination path does not exist!" -ForegroundColor Red
                break
            }

            # Set file name for backup archive with current date
            $filename = "$(Get-Date -Format 'yyyy-MM-dd')_Backup.zip"
            $destination = Join-Path $destination $filename

            # Check if a backup was already created at this day and remove it
            if(Test-Path $destination) {
                Write-Host "Backup already existed. Removing old one..."
                Remove-Item $destination
            }

            # Compress archive and check if the creation was successful
            try {
                Compress-Archive -Path "$source\*.$fileExt" -DestinationPath $destination -Force
            }
            catch {
                Write-Host "Backup creation failed" -ForegroundColor Red
                break
            }

            # Count number of files backed up
            $numberOfFiles = $sourceFiles.Count

            # Insert into database
            $sqlInsert = "INSERT INTO Backups VALUES(NULL, $numberOfFiles, datetime('now'))"
            $cmd = $connection.CreateCommand()
            $cmd.CommandText = $sqlInsert
            $cmd.ExecuteNonQuery()

            # Write last entry to text file
            $textFile = Join-Path $scriptDir "file_count.txt"
            "Number of files in folder '$destination': $numberOfFiles" | Set-Content $textFile

            Write-Host "Backup completed: $numberOfFiles files backed up to $filename" -ForegroundColor Blue
        }

        # Show stats
        2 {
            $sql = "SELECT SUM(Files) AS Total FROM Backups"
            $cmd = $connection.CreateCommand()
            $cmd.CommandText = $sql
            $reader = $cmd.ExecuteReader()

            $total = 0
            if ($reader.Read() -and $reader["Total"] -ne [DBNull]::Value) {
                $total = $reader["Total"]
            }

            $reader.Close()
            Write-Host "Total number of files backed up: $total" -ForegroundColor Cyan
        }

        # Show last entry
        3 {
            $textFile = Join-Path $scriptDir "file_count.txt"
            if (!(Test-Path $textFile)) {
                Write-Host "File file_count.txt not found" -ForegroundColor Red
                break
            }
            $lastLine = Get-Item -Path $textFile | Get-Content -Tail 1
            Write-Host "Last entry in file_count.txt:`n$lastLine" -ForegroundColor Cyan
        }

        # Exit script
        4 {
            Write-Host "Exit script..." -ForegroundColor Blue
        }
    }
} while ($menuInput -ne 4)

# Close the database connection
$connection.Close()