$port = 8000
$url = "http://localhost:$port/"

# 開啟預設瀏覽器
Start-Process $url

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($url)
$listener.Start()

Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host " 臺南市民日本友誼市優惠網 - Localhost 伺服器已啟動" -ForegroundColor Green
Write-Host " 網址: $url" -ForegroundColor Yellow
Write-Host " 說明: 請保持此黑底視窗開啟，按 Ctrl+C 可停止伺服器" -ForegroundColor Gray
Write-Host "=======================================================" -ForegroundColor Cyan

$baseDir = Split-Path -Parent $MyInvocation.MyCommand.Path

while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
        $req = $context.Request
        $res = $context.Response
        
        $localPath = $req.Url.LocalPath.TrimStart('/')
        if ([string]::IsNullOrEmpty($localPath)) {
            $localPath = "index.html"
        }
        
        $filePath = Join-Path $baseDir $localPath
        
        if (Test-Path $filePath -PathType Leaf) {
            $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
            switch ($ext) {
                ".html" { $res.ContentType = "text/html; charset=utf-8" }
                ".js"   { $res.ContentType = "application/javascript; charset=utf-8" }
                ".css"  { $res.ContentType = "text/css; charset=utf-8" }
                ".json" { $res.ContentType = "application/json; charset=utf-8" }
                ".png"  { $res.ContentType = "image/png" }
                ".jpg"  { $res.ContentType = "image/jpeg" }
                ".jpeg" { $res.ContentType = "image/jpeg" }
                ".svg"  { $res.ContentType = "image/svg+xml" }
                default { $res.ContentType = "application/octet-stream" }
            }
            
            $bytes = [System.IO.File]::ReadAllBytes($filePath)
            $res.ContentLength64 = $bytes.Length
            $res.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $res.StatusCode = 404
        }
        $res.OutputStream.Close()
    } catch {
        # 捕捉中斷事件
    }
}
