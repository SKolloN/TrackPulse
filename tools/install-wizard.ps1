param(
    [switch]$SkipServer
)

$ErrorActionPreference = 'Stop'
$ProjectRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Launcher = Join-Path $ProjectRoot 'server\launcher.ps1'
$ExtPath = $ProjectRoot

Write-Host ''
Write-Host '=== TrackPulse — быстрая установка ===' -ForegroundColor Cyan
Write-Host "Папка: $ExtPath"
Write-Host ''

if (-not $SkipServer) {
    Write-Host '[1/4] Запуск локального сервера (daemon)...' -ForegroundColor Yellow
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $Launcher -NoBrowser -Daemon
    Write-Host 'Сервер: http://127.0.0.1:18181/' -ForegroundColor Green
} else {
    Write-Host '[1/4] Запуск сервера пропущен.' -ForegroundColor DarkYellow
}

Write-Host '[2/4] Путь расширения в буфер обмена...' -ForegroundColor Yellow
Set-Clipboard -Value $ExtPath
Write-Host "Скопировано: $ExtPath" -ForegroundColor Green

Write-Host '[3/4] Открываю страницы расширений (Edge / Chrome / Opera)...' -ForegroundColor Yellow
$Opened = $false
foreach ($Pair in @(
    @{ Exe = 'msedge.exe'; Url = 'edge://extensions' },
    @{ Exe = 'chrome.exe'; Url = 'chrome://extensions' },
    @{ Exe = 'opera.exe'; Url = 'opera://extensions' }
)) {
    try {
        $Cmd = Get-Command $Pair.Exe -ErrorAction SilentlyContinue
        if ($null -ne $Cmd) {
            Start-Process $Pair.Exe $Pair.Url
            $Opened = $true
        }
    } catch {}
}
if (-not $Opened) {
    try { Start-Process 'edge://extensions' } catch {}
}

$Steps = @"
TrackPulse — почти готово

1) В браузере (Edge / Chrome / Opera) включите «Режим разработчика».
2) Нажмите «Загрузить распакованное» / Load unpacked.
3) Вставьте путь из буфера (Ctrl+V) и выберите эту папку:
   $ExtPath
4) Запустите музыку ТОЛЬКО в браузерной вкладке:
   music.yandex.ru / vk.com / open.spotify.com / music.youtube.com
   (не десктоп-приложение Яндекса/Spotify)
5) ОБЯЗАТЕЛЬНО обновите вкладку с музыкой (F5) после установки расширения.
6) Кликните иконку TrackPulse в панели расширений:
   должно быть «Сервер подключён» и название трека.
7) В OBS → Browser Source:
   URL: http://127.0.0.1:18181/
   Width 800 · Height 150 · FPS 30
   не включайте «Завершать работу источника, когда он не виден»

Сервер уже запущен (daemon).
Потом: start-daemon.bat (фон) или START.bat (трей). Стоп: STOP.bat.
Opera: страница расширений opera://extensions (тоже режим разработчика).
"@

Write-Host '[4/4] Показываю чеклист...' -ForegroundColor Yellow
try {
    Add-Type -AssemblyName PresentationFramework
    [System.Windows.MessageBox]::Show($Steps, 'TrackPulse — установка') | Out-Null
}
catch {
    Write-Host $Steps
}

Write-Host ''
Write-Host 'Готово. Не переносите эту папку после загрузки в браузер.' -ForegroundColor Green
