@echo off
rem MFG 6x sem o mod: gerador MVFG do proprio larp (qualquer placa)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\launch.ps1" -SeriesS -Mvfg %*
pause
