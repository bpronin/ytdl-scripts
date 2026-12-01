param(
    [Parameter(Position = 0)]
    [System.Uri] $URL,
    [System.IO.FileInfo] $OutputDir = "c:\temp\~",
    [System.IO.FileInfo] $FfmpegHome = "c:\opt\ffmpeg\bin",
    [System.IO.FileInfo] $YtdlHome = "c:\opt\yt-download"
)

$ytdlp = "$YtdlHome\yt-dlp.exe"

function ExtractClipUri {
    param (
        [System.Uri] $uri
    )

    if ($uri.AbsolutePath.EndsWith("watch")) {        
        $params = [System.Web.HttpUtility]::ParseQueryString($uri.Query)

        $kept = [System.Web.HttpUtility]::ParseQueryString("")
        $kept["v"] = $params["v"]

        $builder = [System.UriBuilder]$uri
        $builder.Query = $kept.ToString()

        return $builder.Uri.AbsoluteUri
    }
    else {
        return $uri.GetLeftPart([System.UriPartial]::Path) # drop query
    }

}

$Error.Clear()

if (-not $URL) {
    $clip = $(Get-Clipboard) -as [System.Uri]
    if ($clip.AbsoluteURI -and $clip.Scheme -match '[http|https]') {
        $clip = ExtractClipUri -uri $clip
        if (-not ($URL = Read-Host "URL [$clip]")) { 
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

# Write-Host "Starting" -ForegroundColor Green
# [System.IO.FileInfo] $outputFile = & $ytdlp $URL `
#     --output "$OutputDir\%(title)s.%(ext)s" `
#     --get-filename
# $outputFile

& $ytdlp $URL `
    --format "bestaudio[ext=m4a]" `
    --output "$OutputDir\%(title)s.%(ext)s" `
    --no-part `
    --cookies-from-browser firefox `
$(
    if ($maxSize) { "--max-filesize", $maxSize }
) `
    --add-metadata `
    --embed-thumbnail `
    --ppa "EmbedThumbnail+ffmpeg_o:-vf crop='if(gt(ih,iw),iw,ih):if(gt(iw,ih),ih,iw)',scale=400:400" `
    --js-runtimes node `
    --ffmpeg-location $FfmpegHome

    # --cookies "$YtdlHome\cookies.txt" `

    # $metadata = & $ytdlp $URL --skip-download --skip-download --dump-json | ConvertFrom-Json
# $metadata

# fixing m4a container if file truncated
# if ($maxSize) {
#     $fixedFile = Join-Path $outputFile.Directory "_$($outputFile.Name)"
#     & $ffmpeg -i $outputFile -c copy $fixedFile -loglevel error -y
# }

if ($Error.Count -eq 0) {
    Write-Host "Done" -ForegroundColor Green
    exit
}
else {
    Write-Host "Press Enter..."
    Read-Host
}