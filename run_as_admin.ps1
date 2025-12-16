# Script to run display_switcher.py with admin privileges in hidden mode
$scriptPath = $PSScriptRoot
$pythonScript = Join-Path $scriptPath "display_switcher.py"
$logFile = Join-Path $scriptPath "autostart.log"

# Function to write log
function Write-Log {
    param($Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$timestamp - $Message" | Out-File -FilePath $logFile -Append -Encoding UTF8
}

Write-Log "=== Script started ==="

# Check if running as administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Log "Not running as admin, requesting elevation..."
    # Not running as admin, restart with elevation
    $arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSCommandPath`""
    Start-Process powershell.exe -ArgumentList $arguments -Verb RunAs -WindowStyle Hidden
    exit
}

Write-Log "Running with admin privileges"

# Running as admin, now start the Python script
$pythonExe = "C:\Users\TBG\AppData\Local\Programs\Python\Python314\python.exe"

# Check if Python exists
if (-not (Test-Path $pythonExe)) {
    Write-Log "Python not found at default path: $pythonExe"
    Write-Log "Searching for Python in PATH..."

    # Try to find Python in PATH
    $pythonExe = $null
    $pythonCommands = @('python', 'python3', 'py')

    foreach ($cmd in $pythonCommands) {
        try {
            $pythonExe = (Get-Command $cmd -ErrorAction Stop).Source
            Write-Log "Found Python: $pythonExe"
            break
        }
        catch {
            continue
        }
    }

    if (-not $pythonExe) {
        Write-Log "ERROR: Python not found in PATH!"
        exit 1
    }
}

Write-Log "Using Python: $pythonExe"

# Check if Python script exists
if (-not (Test-Path $pythonScript)) {
    Write-Log "ERROR: display_switcher.py not found at $pythonScript"
    exit 1
}

Write-Log "Python script found: $pythonScript"

# Check if pynput is installed
try {
    $checkPynput = & $pythonExe -c "import pynput" 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Log "WARNING: pynput may not be installed. Installing..."
        & $pythonExe -m pip install pynput | Out-Null
    }
}
catch {
    Write-Log "WARNING: Could not verify pynput installation: $_"
}

# Start Python script hidden
try {
    $processInfo = New-Object System.Diagnostics.ProcessStartInfo
    $processInfo.FileName = $pythonExe
    $processInfo.Arguments = "`"$pythonScript`""
    $processInfo.WorkingDirectory = $scriptPath
    $processInfo.WindowStyle = [System.Diagnostics.ProcessWindowStyle]::Hidden
    $processInfo.CreateNoWindow = $true
    $processInfo.UseShellExecute = $false

    $process = New-Object System.Diagnostics.Process
    $process.StartInfo = $processInfo
    $success = $process.Start()

    if ($success) {
        Write-Log "Python process started successfully (PID: $($process.Id))"
    } else {
        Write-Log "ERROR: Failed to start Python process"
    }
}
catch {
    Write-Log "ERROR: Exception while starting Python: $_"
    exit 1
}

Write-Log "Script completed successfully"
# Exit this script, let Python run in background
exit
