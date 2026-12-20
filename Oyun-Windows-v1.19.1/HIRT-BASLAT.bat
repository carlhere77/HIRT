@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo HIRT hazirlaniyor...
copy /b HIRT.exe.part00+HIRT.exe.part01 HIRT.exe >nul
copy /b HIRT.pck.part00+HIRT.pck.part01+HIRT.pck.part02 HIRT.pck >nul
if exist HIRT.exe if exist HIRT.pck (
  echo Hazir! Oyun aciliyor...
  start "" HIRT.exe
) else (
  echo Hata: parcalar eksik. Klasoru tekrar indir.
  pause
)
