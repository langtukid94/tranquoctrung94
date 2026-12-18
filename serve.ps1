# Mini web server cho Teddy (khong can cai gi them). Mo trang o http://localhost:8765
param([int]$Port = 8765, [string]$Page = "english_24_3.html")
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
try { $listener.Start() } catch {
  Write-Host "Khong mo duoc cong $Port. Hay dong cua so Teddy cu roi chay lai." -ForegroundColor Red
  Read-Host "Nhan Enter de thoat"; exit 1
}
Write-Host "Teddy dang chay tai http://localhost:$Port/$Page" -ForegroundColor Green
Write-Host "Dong cua so nay de tat." -ForegroundColor DarkGray
Start-Process "http://localhost:$Port/$Page"
$mime = @{ ".html"="text/html; charset=utf-8"; ".js"="text/javascript; charset=utf-8"; ".css"="text/css; charset=utf-8";
           ".json"="application/json; charset=utf-8"; ".png"="image/png"; ".jpg"="image/jpeg"; ".jpeg"="image/jpeg";
           ".svg"="image/svg+xml"; ".ico"="image/x-icon"; ".mp3"="audio/mpeg"; ".mp4"="video/mp4"; ".webp"="image/webp" }
while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  try {
    $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
    if ([string]::IsNullOrEmpty($rel)) { $rel = $Page }
    $file = [IO.Path]::GetFullPath((Join-Path $root $rel))
    if ($file.StartsWith($root) -and (Test-Path -LiteralPath $file -PathType Leaf)) {
      $bytes = [IO.File]::ReadAllBytes($file)
      $ext = [IO.Path]::GetExtension($file).ToLower()
      $ctx.Response.ContentType = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { "application/octet-stream" }
      $ctx.Response.ContentLength64 = $bytes.Length
      $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else { $ctx.Response.StatusCode = 404 }
  } catch { try { $ctx.Response.StatusCode = 500 } catch {} }
  finally { try { $ctx.Response.Close() } catch {} }
}
