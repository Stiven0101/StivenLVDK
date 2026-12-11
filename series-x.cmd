@echo off
rem Abre o jogo como Xbox Series X com o MFG Super Motion (DLSS FG, ate 4x no nucleo VODKA). ETAPA 39.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\launch.ps1" -Sm86 %*
pause
