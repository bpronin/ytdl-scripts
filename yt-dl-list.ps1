param(
    [Parameter(Position = 0)]
    [System.Uri] $URL,
    [System.IO.FileInfo] $OutputDir = "c:\temp\~",
    [System.IO.FileInfo] $FfmpegHome = "c:\opt\ffmpeg\bin",
    [System.IO.FileInfo] $YtdlHome = "c:\opt\yt-download"
)

$URL =  "https://youtu.be/I0n3t7tl3-s"

$ytdlp = "$YtdlHome\yt-dlp.exe"

$Error.Clear()

& $ytdlp $URL `
    --list-formats `
    --js-runtimes node `
    --cookies-from-browser firefox

if ($Error.Count -eq 0) {
    Write-Host "Done" -ForegroundColor Green
    exit
}
else {
    Write-Host "Press Enter..."
    Read-Host
}