$ErrorActionPreference = "Stop"
$ytdlp = "c:\opt\yt-download\yt-dlp"

& $ytdlp --cookies-from-browser firefox --cookies cookies.txt

Write-Host "Done" -ForegroundColor Green