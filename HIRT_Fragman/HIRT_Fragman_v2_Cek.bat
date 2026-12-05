@echo off
chcp 65001 >nul
title HIRT - Fragman v2 Cekimi (Steam 85 sn + TikTok 9:16)
REM ============================================================
REM  HIRT Fragman v2 - gercek oyun goruntusu kaydi (Trailer Director, v0.90.0)
REM  Oyunu fragman modunda acar, cekimleri kendi oynatir ve Godot Movie Maker ile
REM  sabit 60 FPS kaydeder. Kayit dosyalarina dokunmaz. Cekim sirasinda pencereye dokunmayin.
REM   1) Steam  : 20 cekim, yatay   -> cikti_v2\steam_ham.avi  + steam_timeline.json
REM   2) TikTok : 13 cekim, dikey   -> cikti_v2\dikey_ham.avi  + dikey_timeline.json
REM  FFmpeg kuruluysa AVI'ler otomatik olarak yuksek kaliteli MP4'e cevrilir (Claude'a gondermek icin).
REM ============================================================
set "OYUN=%~dp0.."
if exist "%~dp0HIRT.exe" set "OYUN=%~dp0"
if not exist "%OYUN%\HIRT.exe" (
  echo HIRT.exe bulunamadi. Bu dosyayi HIRT_Fragman klasorunde calistirin.
  pause & exit /b 1
)
set "CIKTI=%~dp0cikti_v2"
if not exist "%CIKTI%" mkdir "%CIKTI%"
set "TL=%APPDATA%\HIRT\fragman\timeline.json"

echo.
echo Cozunurluk secin:
echo   1 = 1920x1080 (onerilen, her bilgisayarda calisir)
echo   2 = 3840x2160 4K (guclu ekran karti gerekir, cok daha uzun surer)
set /p SEC="Seciminiz (1/2): "
set "RES=1920x1080"
set "RESV=1080x1920"
if "%SEC%"=="2" (
  set "RES=3840x2160"
  set "RESV=2160x3840"
)

set "STEAM=01_kus_bakisi,02_cay_ocagi,03_minare,04_hirt_yuruyus,05_necmi,06_dovus,08_kovalamaca,09_kovalamaca_on,10_agir_yumruk,11_drift,12_ekip,13_final,14_sahilkent_hava,15_fener_gecis,16_sahil_yolu,17_sk_kapi,18_iskele,19_sanayi_gece,20_gece_sehir,21_yakin_plan"
set "DIKEY=02_cay_ocagi,04_hirt_yuruyus,05_necmi,06_dovus,08_kovalamaca,10_agir_yumruk,12_ekip,14_sahilkent_hava,15_fener_gecis,16_sahil_yolu,19_sanayi_gece,20_gece_sehir,21_yakin_plan"

echo.
echo [1/2] STEAM cekimi basliyor (%RES%, 60 FPS). Bilgisayara gore 10-40 dk surebilir...
if exist "%TL%" del "%TL%"
pushd "%OYUN%"
HIRT.exe --main-pack HIRT.pck --write-movie "%CIKTI%\steam_ham.avi" --fixed-fps 60 --resolution %RES% -- --trailer --trailer-shot=%STEAM%
popd
if not exist "%TL%" (
  echo Steam cekimi tamamlanmamis gorunuyor - timeline.json yok.
  pause & exit /b 1
)
copy /y "%TL%" "%CIKTI%\steam_timeline.json" >nul

echo.
echo [2/2] TIKTOK dikey cekimi basliyor (%RESV%, 60 FPS)...
if exist "%TL%" del "%TL%"
pushd "%OYUN%"
HIRT.exe --main-pack HIRT.pck --write-movie "%CIKTI%\dikey_ham.avi" --fixed-fps 60 --resolution %RESV% -- --trailer --trailer-dikey --trailer-shot=%DIKEY%
popd
if exist "%TL%" copy /y "%TL%" "%CIKTI%\dikey_timeline.json" >nul

where ffmpeg >nul 2>nul
if errorlevel 1 (
  echo.
  echo FFmpeg bulunamadi; AVI dosyalari oldugu gibi birakildi. Claude bunlari Blender ile MP4'e cevirebilir.
  goto son
)
echo.
echo AVI dosyalari MP4'e cevriliyor (yuksek kalite)...
ffmpeg -y -v error -i "%CIKTI%\steam_ham.avi" -c:v libx264 -preset slow -crf 14 -pix_fmt yuv420p "%CIKTI%\steam_ham.mp4"
if exist "%CIKTI%\dikey_ham.avi" ffmpeg -y -v error -i "%CIKTI%\dikey_ham.avi" -c:v libx264 -preset slow -crf 14 -pix_fmt yuv420p "%CIKTI%\dikey_ham.mp4"

:son
echo.
echo Bitti. Dosyalar: %CIKTI%
echo Claude'a "cekim bitti" yazmaniz yeterli; dosyalari kendisi alip kurguya baslar.
pause
