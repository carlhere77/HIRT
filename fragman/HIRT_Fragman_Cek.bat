@echo off
chcp 65001 >nul
title HIRT - Steam Fragmani Cekimi
REM ============================================================
REM  HIRT Fragman Cekimi (Trailer Director)
REM  1) Oyunu fragman modunda acar, 13 cekimi otomatik oynatir,
REM     Godot Movie Maker ile 1920x1080 60 FPS kaydeder (fragman_ham.avi).
REM  2) Python + FFmpeg varsa kurguyu yapar: HIRT_Fragman_1080p60.mp4
REM  Kayit dosyalarina dokunmaz (fragman modunda kayit kapali).
REM  Cekim sirasinda pencereye dokunmayin; bitince oyun kendi kapanir.
REM ============================================================
set "OYUN=%~dp0.."
if exist "%~dp0HIRT.exe" set "OYUN=%~dp0"
if not exist "%OYUN%\HIRT.exe" (
  echo HIRT.exe bulunamadi. Bu klasoru oyun klasorunun icine koyun.
  pause & exit /b 1
)
set "CIKTI=%~dp0cikti"
if not exist "%CIKTI%" mkdir "%CIKTI%"
echo [1/2] Oyun fragman modunda aciliyor (60 sn'lik kayit, bilgisayara gore 3-15 dk surebilir)...
pushd "%OYUN%"
HIRT.exe --main-pack HIRT.pck --write-movie "%CIKTI%\fragman_ham.avi" --fixed-fps 60 --resolution 1920x1080 -- --trailer
popd
set "TL=%APPDATA%\HIRT\fragman\timeline.json"
if not exist "%TL%" (
  echo timeline.json olusmadi - cekim tamamlanmamis olabilir.
  pause & exit /b 1
)
copy /y "%TL%" "%CIKTI%\timeline.json" >nul
where ffmpeg >nul 2>nul || (echo FFmpeg bulunamadi. https://www.gyan.dev/ffmpeg/builds/ adresinden "release essentials" indirip PATH'e ekleyin. & pause & exit /b 1)
where python >nul 2>nul || (echo Python bulunamadi. python.org'dan Python 3 kurun, sonra: python -m pip install pillow numpy scipy & pause & exit /b 1)
python -c "import PIL, numpy, scipy" 2>nul || (echo Python paketleri eksik. Komut isteminde calistirin: python -m pip install pillow numpy scipy & pause & exit /b 1)
echo [2/2] Kurgu yapiliyor (FFmpeg)...
python "%~dp0fragman_kurgu.py" --ham "%CIKTI%\fragman_ham.avi" --timeline "%CIKTI%\timeline.json" --ses "%~dp0ses" --cikti "%CIKTI%\HIRT_Fragman_1080p60.mp4" --fps 60
echo.
echo Bitti: %CIKTI%\HIRT_Fragman_1080p60.mp4
pause
