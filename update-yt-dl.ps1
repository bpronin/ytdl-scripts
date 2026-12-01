$Url = "https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe"
$Destination = "C:\opt\yt-download\yt-dlp.exe"

Write-Host "Downloading $Url ..."
Invoke-WebRequest -Uri $Url -OutFile $Destination 
Write-Host "Done."
