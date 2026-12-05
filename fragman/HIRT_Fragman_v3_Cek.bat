@echo off
chcp 65001 >nul
title HIRT - Fragman v3 Cekimi (gercek 1080p/4K + gercek dikey 1080x1920)
REM ============================================================
REM  HIRT Fragman v3 - gercek oyun goruntusu kaydi (Trailer Director, v0.90.1)
REM  Yenilik: goruntu pencere boyutundan bagimsiz, istenen cozunurlukte kare kare kaydedilir.
REM  Kareler: %APPDATA%\HIRT\fragman\kareler (ve kareler_dikey). FFmpeg bunlari MP4 yapar.
REM  Kayit dosyalarina dokunmaz. Cekim sirasinda pencere siyah gorunebilir, bu normaldir.
REM  Bos disk: 1080p icin ~6 GB, 4K icin ~18 GB gecici alan gerekir (MP4 sonrasi silinir).
REM ============================================================
set "OYUN=%~dp0.."
if exist "%~dp0HIRT.exe" set "OYUN=%~dp0"
if not exist "%OYUN%\HIRT.exe" (
  echo HIRT.exe bulunamadi. Bu dosyayi HIRT_Fragman klasorunde calistirin.
  pause & exit /b 1
)
where ffmpeg >nul 2>nul
if errorlevel 1 (
  echo FFmpeg bulunamadi. Bu cekim icin FFmpeg gerekli. Kurup tekrar deneyin.
  pause & exit /b 1
)
set "CIKTI=%~dp0cikti_v3"
if not exist "%CIKTI%" mkdir "%CIKTI%"
set "FR=%APPDATA%\HIRT\fragman"
set "TL=%FR%\timeline.json"

echo.
echo Steam cozunurlugu secin:
echo   1 = 1920x1080 (onerilen)
echo   2 = 3840x2160 4K (cok daha uzun surer, ~18 GB gecici alan)
set /p SEC="Seciminiz (1/2): "
set "RES=1920x1080"
if "%SEC%"=="2" set "RES=3840x2160"

set "STEAM=01_kus_bakisi,02_cay_ocagi,03_minare,04_hirt_yuruyus,05_necmi,06_dovus,08_kovalamaca,09_kovalamaca_on,10_agir_yumruk,11_drift,12_ekip,13_final,14_sahilkent_hava,15_fener_gecis,16_sahil_yolu,17_sk_kapi,18_iskele,19_sanayi_gece,20_gece_sehir,21_yakin_plan"
set "DIKEY=02_cay_ocagi,04_hirt_yuruyus,05_necmi,06_dovus,08_kovalamaca,10_agir_yumruk,12_ekip,14_sahilkent_hava,15_fener_gecis,16_sahil_yolu,19_sanayi_gece,20_gece_sehir,21_yakin_plan"

echo.
echo [1/4] STEAM cekimi (%RES%, 60 FPS). 20-60 dk surebilir, bilgisayari kapatmayin...
if exist "%TL%" del "%TL%"
pushd "%OYUN%"
HIRT.exe --main-pack HIRT.pck --fixed-fps 60 -- --trailer --trailer-cikti=%RES% --trailer-shot=%STEAM%
popd
if not exist "%TL%" (
  echo Steam cekimi tamamlanmamis - timeline.json yok.
  pause & exit /b 1
)
copy /y "%TL%" "%CIKTI%\steam_timeline.json" >nul

echo.
echo [2/4] Steam kareleri MP4'e cevriliyor...
ffmpeg -y -v error -framerate 60 -i "%FR%\kareler\%%05d.jpg" -c:v libx264 -preset slow -crf 14 -pix_fmt yuv420p "%CIKTI%\steam_ham.mp4"
if exist "%CIKTI%\steam_ham.mp4" rmdir /s /q "%FR%\kareler"

echo.
echo [3/4] TIKTOK dikey cekimi (1080x1920, 60 FPS)...
if exist "%TL%" del "%TL%"
pushd "%OYUN%"
HIRT.exe --main-pack HIRT.pck --fixed-fps 60 -- --trailer --trailer-dikey --trailer-cikti=1080x1920 --trailer-shot=%DIKEY%
popd
if exist "%TL%" copy /y "%TL%" "%CIKTI%\dikey_timeline.json" >nul

echo.
echo [4/4] Dikey kareler MP4'e cevriliyor...
ffmpeg -y -v error -framerate 60 -i "%FR%\kareler_dikey\%%05d.jpg" -c:v libx264 -preset slow -crf 14 -pix_fmt yuv420p "%CIKTI%\dikey_ham.mp4"
if exist "%CIKTI%\dikey_ham.mp4" rmdir /s /q "%FR%\kareler_dikey"

echo.
echo Bitti. Dosyalar: %CIKTI%
echo Claude'a "cekim bitti" yazmaniz yeterli.
pause
