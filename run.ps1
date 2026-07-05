# Run FaceMatch Attendance (PowerShell)
Set-Location $PSScriptRoot
& "$PSScriptRoot\venv312\Scripts\python.exe" main.py
if ($LASTEXITCODE -ne 0) { Read-Host "Press Enter to close" }
