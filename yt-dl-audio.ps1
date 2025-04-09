param(
    [Parameter(Position = 0)]
    [System.Uri] $URL,
    [String] $Username = "boris.i.pronin@gmail.com",
    [String] $Password = "moon2*Drive",
    [System.IO.FileInfo] $OutputDir = "c:\temp",
    [System.IO.FileInfo] $FfmpegHome = "c:\opt\ffmpeg\bin",
    [System.IO.FileInfo] $YtdlHome = "c:\opt\yt-download"
)

$ErrorActionPreference = "Stop"

if (-not $URL) {
    $clip = $(Get-Clipboard) -as [System.Uri]
    if ($clip.AbsoluteURI -and $clip.Scheme -match '[http|https]') {
        if (-not ($URL = Read-Host "URL [$Clip]")) { 
            $URL = $clip
        }            
    }
    else {
        $URL = Read-Host "URL"
    }
}

if ($maxSize = Read-Host "Max file size [all]") { 
    $maxSizeOption = "--max-filesize $maxSize"
} else {
    $maxSizeOption = ""
}

Invoke-Expression ("$YtdlHome\yt-dlp " + 
	"--username $Username " + 
	"--password $Password " + 
	"--format bestaudio[ext=m4a] " +
    "--output `"$OutputDir\%(title)s.%(ext)s`" $URL " + 
	"--no-part " +
	"--no-warnings " +
    # "--cookies-from-browser chrome " +
    # "--cookies-from-browser firefox " +
	"--cookies `"$YtdlHome\cookies.txt`"" + 
	"--ffmpeg-location $FfmpegHome " +
    "$maxSizeOption " + 
    "--add-metadata  " +
	"--write-thumbnail " +
	"--convert-thumbnails jpg"
)

Write-Host "Done" -ForegroundColor Green