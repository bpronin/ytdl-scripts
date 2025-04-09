param(
    [System.IO.FileInfo] $YtdlHome = "c:\opt\yt-download"
)

$ErrorActionPreference = "Stop"

Invoke-Expression ("$YtdlHome\yt-dlp " + 
    "--cookies-from-browser firefox " +
	"--cookies cookies.txt"
)

Write-Host "Done" -ForegroundColor Green