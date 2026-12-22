@echo off
cd /d "%~dp0"
echo Zip olusturuluyor...
copy /b HIRT-v1.35.0-Windows.zip.part00+HIRT-v1.35.0-Windows.zip.part01+HIRT-v1.35.0-Windows.zip.part02 HIRT-v1.35.0-Windows.zip >nul
if exist HIRT-v1.35.0-Windows.zip (echo Hazir: HIRT-v1.35.0-Windows.zip) else (echo Hata: parcalar eksik)
pause
