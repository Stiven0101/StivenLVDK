# Starts the game with the program in this folder, in its window, and waits for it to end. Started by
# the StivenLarp launcher (bin\launcher.ps1) or series-x/s-mvfg6x.cmd. -SeriesS: Xbox Series S;
# -Sm86 / -NativeFg / -Mvfg: frame generator mode; -Intro keeps the game's intro video.
#
# The game's folder is read from game-dir.txt (configure.cmd writes it), the frame-rate cap and the
# stream budget from options.ini, both in the package's folder, at each launch. The shader cache, the
# game's saves and settings, and the log stay there too: cache\, data\, logs\play.log (written anew at
# each launch).
param([switch]$Intro, [switch]$SeriesS, [switch]$Mvfg, [switch]$Sm86, [switch]$NativeFg)
$ErrorActionPreference = 'Stop'
$bin = $PSScriptRoot
$here = Split-Path -Parent $bin

# ETAPA 26: sem o larp.exe, quase sempre e o codigo-fonte do GitHub (Code > Download ZIP) no lugar do pacote da Release.
if (-not (Test-Path (Join-Path $bin 'larp.exe'))) {
    Write-Host ''
    Write-Host '  Falta o bin\larp.exe: esta pasta e o codigo-fonte do StivenLarp, nao o pacote para jogar.' -ForegroundColor Yellow
    Write-Host '  Baixe o StivenLarp-vX.Y.zip em Assets, nesta pagina, e use a pasta dele:' -ForegroundColor Yellow
    Write-Host '  https://github.com/Stiven0101/StivenLarpVI/releases/latest' -ForegroundColor Cyan
    Write-Host '  (o "Source code" e o botao Code > Download ZIP nao trazem o jogo pronto.)'
    Write-Host ''
    exit 1
}
$gameFile = Join-Path $here 'game-dir.txt'
if (-not (Test-Path $gameFile)) { throw 'no game-dir.txt: run configure.cmd first' }
$gameDir = (Get-Content $gameFile -TotalCount 1).Trim()
$title = Join-Path $gameDir 'game_scarlett_master.exe'
if (-not (Test-Path $title)) { throw "no game at ${title}: run configure.cmd again" }

# options.ini: `key = value` lines, `;` starts a comment. A key left out keeps the value below.
$ini = Join-Path $here 'options.ini'
$opt = @{ frame_rate = '60'; stream_budget = 'default' }
if (Test-Path $ini) {
    foreach ($line in Get-Content $ini) {
        $t = ($line -replace '[;#].*$', '').Trim()
        if (-not $t) { continue }
        $k, $v = $t -split '=', 2 | ForEach-Object { $_.Trim().ToLowerInvariant() }
        if ($null -eq $v -or -not $opt.ContainsKey($k)) { throw "${ini}: not an option: $line" }
        $opt[$k] = $v
    }
}
if ($opt['frame_rate'] -notin '30', '40', '60') {
    throw "${ini}: frame_rate is 30, 40 or 60, not $($opt['frame_rate'])"
}
if ($opt['stream_budget'] -notmatch '^(default|[1-9][0-9]{0,6})$') {
    throw "${ini}: stream_budget is default or a number of MB (as 2000), not $($opt['stream_budget'])"
}

# Only these switches: none taken over from the shell this is started in.
Get-ChildItem env:LARP_* | ForEach-Object { Remove-Item "env:$($_.Name)" }
$env:LARP_CACHE_DIR = Join-Path $here 'cache'
$env:LARP_DATA_DIR = Join-Path $here 'data'
$env:LARP_FRAME_RATE = $opt['frame_rate']
$env:LARP_DLSS_PATH = Join-Path $bin 'dlss'
$env:LARP_FSR_PATH = Join-Path $bin 'fsr'
$env:LARP_DLSS_PRESET = 'K'   # DLSS K. Etapa 11: E -> K (E deu menos fluidez). Original do larp: M.
# ETAPA 1 (2026-12-07, docs larpcity/larp): menos engasgos. Para voltar, apague estas 3 linhas.
$env:LARP_PIPELINE_WAIT_MS = '8'   # espera ate 8 ms por quadro pelos shaders novos (engasgo dirigindo)
# $env:LARP_KEEP_WORLD_LOAD = '1'    # ETAPA 13: desligado, segurava shaders extras na RAM (16 GB ficava sem RAM livre)
$env:LARP_PRELOAD_THREADS = '4'      # ETAPA 30/31: 4 threads compilando shaders, como o larp original (mais rapido; usa mais RAM ao compilar). Faltou RAM? Use '2'.
$env:LARP_SKIP_INTRO = '1'         # pula o filme de abertura
# ETAPA 2: resolucao interna fina. 0.5 = performance (atual). Tire o # e teste 0.45 (mais FPS) ou 0.55 (mais nitido).
# $env:LARP_UPSCALER_SCALE = '0.5'
$env:LARP_DS_TRIGGERS = '1'
$env:LARP_PROMPTS = 'auto'
$env:LARP_TRAINER = '1'
# MOD MFG 6x (RTX 30): DLSS Enabler 4.10.1 as the external MFG Unlocker (bin\mfg\dlss-enabler.dll)
# + NVIDIA Streamline 2.14.16 (bin\streamline). The game sees DLSS frame generation; DLSS Enabler
# answers it with FSR3 frame generation, up to 6x. -Mvfg skips the mod and uses larp's own MVFG 6x.
if ($Sm86) {
    # ETAPA 14 (teste): dlssg_sm86 libera o DLSS Frame Generation na RTX 30 -> gerador 'dlss' no F10 (ate 6x).
    # Carregado pelo larp como MFG Unlocker externo (bin\sm86\version.dll + dlssg_sm86.ini + dlssg_sm86\).
    $env:LARP_MFG_UNLOCKER = '1'
    $env:LARP_MFG_UNLOCKER_DLL = Join-Path $bin 'sm86\version.dll'
    # o larp so carrega um unlocker externo com o Streamline presente, e usa o backend Streamline para ele
    $env:LARP_STREAMLINE_DIR = Join-Path $bin 'streamline'
    $env:LARP_FG_BACKEND = 'streamline'
} elseif ($NativeFg) {
    # ETAPA 18: DLSS Frame Generation nativo da NVIDIA (RTX 40/50), sem nenhum mod: so o Streamline.
    # O multiplicador maximo e o que a placa e o driver informam (RTX 50 ate 6x, RTX 40 2x).
    $env:LARP_MFG_UNLOCKER = '0'
    $env:LARP_STREAMLINE_DIR = Join-Path $bin 'streamline'
    $env:LARP_FG_BACKEND = 'streamline'
} elseif ($Mvfg) {
    # gerador e multiplicador livres no F10 (MVFG ate 6x, FSR 2x)
} else {
    # ETAPA 19: o modo antigo (DLSS Enabler, bin\mfg\winmm.dll) foi para antigos\. Sem chave nenhuma,
    # abre como -Mvfg (gerador do proprio larp). Para voltar o modo antigo, veja HISTORICO-MUDANCAS.txt.
}
# $env:LARP_HDR = '1'

$logs = Join-Path $here 'logs'
New-Item -ItemType Directory -Force $env:LARP_CACHE_DIR, $env:LARP_DATA_DIR, $logs | Out-Null
$log = Join-Path $logs 'play.log'
Set-Location $here
$args_ = @('run', "`"$title`"", '--execute')
if ($SeriesS) { $args_ += @('--console', 'series-s') }
if ($opt['stream_budget'] -ne 'default') { $args_ += @('--stream-budget', $opt['stream_budget']) }
$args_ += '--'
if (-not $Intro) { $args_ += '-skipToIIS' }
Write-Host "game: $title, as an Xbox Series $(if ($SeriesS) { 'S' } else { 'X' })"
Write-Host "options.ini: $($opt['frame_rate']) frames a second, stream budget $($opt['stream_budget'])"
Write-Host "log:  $log"
$p = Start-Process -FilePath (Join-Path $bin 'larp.exe') -ArgumentList $args_ -NoNewWindow -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError "$log.err"
$null = $p.Handle
$p.WaitForExit()
Get-Content "$log.err" | Add-Content $log
Remove-Item -LiteralPath "$log.err"
Write-Host "exit $($p.ExitCode)"
exit $p.ExitCode
