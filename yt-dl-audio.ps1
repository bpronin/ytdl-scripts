param(
    [Parameter(Position = 0)]
    [System.Uri] $URL,
    [System.IO.FileInfo] $OutputDir = "c:\temp",
    [System.IO.FileInfo] $FfmpegHome = "c:\opt\media\ffmpeg\bin",
    [System.IO.FileInfo] $YtdlHome = "c:\opt\yt-download"
)

$ytdlp = "$YtdlHome\yt-dlp.exe"
$ffmpeg = "$FfmpegHome\ffmpeg.exe"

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

$maxSize = Read-Host "Max file size [all]"

# $URL = "https://www.youtube.com/watch?v=ZkHeztKuY3g"
# $maxSize = "20M"

Write-Host "Start" -ForegroundColor Green

[System.IO.FileInfo] $outputFile = & $ytdlp $URL `
  --format "bestaudio[ext=m4a]" `
  --output "$OutputDir\%(title)s.%(ext)s" `
  --get-filename `
  --js-runtimes node

& $ytdlp $URL `
  --format "bestaudio[ext=m4a]" `
  --output $outputFile `
  --no-part `
  --cookies "$YtdlHome\cookies.txt" `
  $(
    if ($maxSize) { "--max-filesize", $maxSize }
  ) `
  --add-metadata `
  --write-thumbnail `
  --convert-thumbnails jpg `
  --js-runtimes node `
  --ffmpeg-location $FfmpegHome
    
# $metadata = & $ytdlp $URL --skip-download --skip-download --dump-json | ConvertFrom-Json
# $metadata

if ($maxSize) {
    # fixing m4a container if file truncated
    $fixedFile = Join-Path $outputFile.Directory "_$($outputFile.Name)"
    & $ffmpeg -i $outputFile -c copy $fixedFile -loglevel error -y
}

Write-Host "Done" -ForegroundColor Green
