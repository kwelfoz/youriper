@echo off
setlocal EnableExtensions EnableDelayedExpansion
title youriper
color 0A

set "OUT=%USERPROFILE%\Downloads\youriper.files"

where yt-dlp >nul 2>&1
if errorlevel 1 (
    cls
    call :header
    echo.
    echo   [^^!] yt-dlp nao foi encontrado.
    echo.
    echo   Instala o yt-dlp e garante que fica disponivel no PATH.
    echo   Instrucoes em: https://github.com/yt-dlp/yt-dlp
    echo.
    echo   O FFmpeg tambem e necessario para converter e juntar formatos.
    echo.
    pause
    exit /b 1
)

if not exist "!OUT!" md "!OUT!" >nul 2>&1

:home
cls
call :header
echo.
echo   [1]  Descarregar video / musica
echo   [2]  Descarregar playlist
echo   [3]  Verificar ferramentas
echo   [4]  Abrir pasta de downloads
echo   [0]  Sair
echo.
echo   -----------------------------------------------------------------------
set "choice="
set /p "choice=   Escolhe uma opcao  > "
if "!choice!"=="1" set "MODE=single"&goto formatmenu
if "!choice!"=="2" set "MODE=playlist"&goto formatmenu
if "!choice!"=="3" goto tools
if "!choice!"=="4" start "" "!OUT!"&goto home
if "!choice!"=="0" exit /b 0
goto home

:formatmenu
cls
call :header
echo.
echo   Formato
echo.
echo   [1]  MP3       Audio (320kbps)
echo   [2]  FLAC      Audio (16/44.1kHz)
echo   [3]  MP4       Video
echo   [4]  MKV       Video
echo.
echo   [5]  OUTROS    Consultar formatos e escolher outro
echo   [0]  Voltar
echo.
set "fmt="
set /p "fmt=   Formato  > "
if "!fmt!"=="0" goto home
if "!fmt!"=="1" set "FORMAT=mp3"&goto geturl
if "!fmt!"=="2" set "FORMAT=flac"&goto geturl
if "!fmt!"=="3" set "FORMAT=mp4"&goto geturl
if "!fmt!"=="4" set "FORMAT=mkv"&goto geturl
if "!fmt!"=="5" goto custom
goto formatmenu

:custom
call :askurl
if not defined URL goto formatmenu
echo.
echo   A consultar formatos...
yt-dlp -F --no-playlist --no-warnings -- "!URL!"
echo.
echo   Audio: mp3, flac, opus, m4a, wav, alac, aac, vorbis
echo   Video: mp4, mkv, webm, mov, avi, flv
echo.
set "FORMAT="
set /p "FORMAT=   Formato pretendido  > "
if not defined FORMAT goto formatmenu
goto confirm

:geturl
call :askurl
if not defined URL goto formatmenu

:confirm
set "POSTOPT="
for %%F in (mp3 flac opus m4a wav alac aac vorbis) do (
    if /i "!FORMAT!"=="%%F" set "POSTOPT=-x --audio-format %%F --audio-quality 0"
)
if /i "!FORMAT!"=="mp4" set "POSTOPT=-S ext:mp4:m4a --merge-output-format mp4 --remux-video mp4"
if /i "!FORMAT!"=="mkv" set "POSTOPT=--merge-output-format mkv --remux-video mkv"
if /i "!FORMAT!"=="webm" set "POSTOPT=-S ext:webm:webm --merge-output-format webm --recode-video webm"
for %%F in (mov avi flv) do (
    if /i "!FORMAT!"=="%%F" set "POSTOPT=--recode-video %%F"
)
if not defined POSTOPT (
    echo.
    echo   [^^!] Formato nao suportado.
    echo.
    pause
    goto formatmenu
)

if "!MODE!"=="playlist" (
    set "PLAYOPT=--yes-playlist"
) else (
    set "PLAYOPT=--no-playlist"
)

cls
call :header
echo.
echo   A identificar o conteudo...
echo.
yt-dlp !PLAYOPT! --no-warnings --flat-playlist --playlist-items 1 --print "%%(playlist_title,title)s" -- "!URL!"
if errorlevel 1 (
    echo.
    echo   [^^!] Nao foi possivel obter o titulo.
    echo       Verifica o URL, a ligacao ou se o video esta acessivel.
    echo.
    pause
    goto home
)
echo.
echo   Modo:    !MODE!
echo   Formato: !FORMAT!
echo   Destino: !OUT!
echo.
set "confirm="
set /p "confirm=   Comecar? [S/N]  > "
if /i not "!confirm!"=="S" goto home

cls
call :header
echo.
echo   A DESCARREGAR
echo   -----------------------------------------------------------------------
echo.
yt-dlp !PLAYOPT! !POSTOPT! --progress -o "!OUT!\%%(title)s [%%(id)s].%%(ext)s" -- "!URL!"
set "RESULT=!errorlevel!"
echo.
echo   -----------------------------------------------------------------------
if "!RESULT!"=="0" (
    echo   Transferencia concluida.
) else (
    echo   [^^!] Terminou com erros. Ve as mensagens acima.
    echo       Confirma que o FFmpeg esta instalado e o yt-dlp atualizado.
)
echo   Pasta: !OUT!
echo.
pause
goto home

:tools
cls
call :header
echo.
echo   ESTADO DAS FERRAMENTAS
echo   -----------------------------------------------------------------------
echo   Versao do yt-dlp:
yt-dlp --version
where ffmpeg >nul 2>&1
if errorlevel 1 (
    echo   FFmpeg: nao encontrado
) else (
    echo   FFmpeg: encontrado
)
echo.
echo   Pasta de destino:
echo   !OUT!
echo.
pause
goto home

:askurl
cls
call :header
echo.
echo   Link YT
echo.
set "URL="
set /p "URL=   URL  > "
if defined URL set "URL=!URL:"=!"
exit /b

:header
echo.
echo    __   __  ____  _   _ ____  ___ ____  _____ ____
echo    \ \ / / / __ \^| ^| ^| ^|  _ \^|_ _^|  _ \^| ____^|  _ \
echo     \ V / ^| ^|  ^| ^| ^| ^| ^| ^|_) ^|^| ^|^| ^|_) ^|  _^| ^| ^|_) ^|
echo      ^| ^|  ^| ^|__^| ^| ^|_^| ^|  _ ^< ^| ^|^|  __/^| ^|___^|  _ ^<
echo      ^|_^|   \____/ \___/^|_^| \_\___^|_^|   ^|_____^|_^| \_\
echo.
echo                         Y O U T U B E   D O W N L O A D E R
echo    -----------------------------------------------------------------------
exit /b