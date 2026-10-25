@echo off
rem run.bat - launch DOSBox Staging with the current directory mounted as C:\
rem           and run COMPILE.BAT (assemble src\*.asm, link, run).
rem
rem Usage:  run.bat
rem Env:    DOSBOX=<binary or full path>   default: dosbox (PATH), then
rem         "%ProgramFiles%\DOSBox Staging\dosbox.exe"
setlocal EnableExtensions EnableDelayedExpansion

if /i "%~1"=="-h"     goto help
if /i "%~1"=="--help" goto help
if not "%~1"=="" (set "MSG=unknown option: %~1 (try --help)" & goto die)

rem ---- locate DOSBox ----
if not defined DOSBOX set "DOSBOX=dosbox"
if exist "%DOSBOX%" goto have_dosbox
where "%DOSBOX%" >nul 2>&1 && goto have_dosbox
if exist "%ProgramFiles%\DOSBox Staging\dosbox.exe" (
    set "DOSBOX=%ProgramFiles%\DOSBox Staging\dosbox.exe"
    goto have_dosbox
)
set "MSG='%DOSBOX%' not found (install DOSBox Staging or set DOSBOX)" & goto die
:have_dosbox

rem ---- sanity checks ----
set "WD=%CD%"
if not exist "%WD%\COMPILE.BAT" (set "MSG=COMPILE.BAT not found in %WD%" & goto die)
if not exist "%WD%\src\"        (set "MSG=src\ not found in %WD%"        & goto die)
if not exist "%WD%\tools\tasm\" (set "MSG=tools\tasm\ not found in %WD%" & goto die)
if not exist "%WD%\build\" mkdir "%WD%\build"

rem DOSBox Staging < 0.81 has no FOR command, so the source list is built
rem here: build\FILES.BAT (one CALL per .asm) and build\LINK.RSP (MAIN last).
rem DOS names are uppercase 8.3; echo already writes CRLF.
set "FILES=%WD%\build\FILES.BAT"
set "RSP=%WD%\build\LINK.RSP"
>"%FILES%" echo @ECHO OFF
type nul >"%RSP%"
set "HAS_MAIN=0"

for %%F in ("%WD%\src\*.asm") do (
    if /i "%%~xF"==".asm" (
        set "base=%%~nF"
        call :upper base
        if not "!base:~8!"=="" (set "MSG=src\%%~nxF: name longer than 8 characters (DOS 8.3)" & goto die)
        >>"%FILES%" echo CALL C:\COMPILE.BAT _asm !base!.ASM
        if "!base!"=="MAIN" (
            set "HAS_MAIN=1"
        ) else (
            >>"%RSP%" echo !base!.OBJ+
        )
    )
)
if "%HAS_MAIN%"=="0" (set "MSG=src\main.asm not found" & goto die)
>>"%RSP%" echo MAIN.OBJ
>>"%RSP%" echo MAIN.EXE
>>"%RSP%" echo MAIN.MAP

rem ---- mount WD as C:, switch to it, run the build script ----
"%DOSBOX%" -noautoexec -c "mount c \"%WD%\"" -c "c:" -c "COMPILE.BAT"
exit /b %ERRORLEVEL%

rem ---------------- helpers ----------------
:upper
for %%L in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do set "%~1=!%~1:%%L=%%L!"
exit /b 0

:help
echo Usage:  run.bat
echo   Launch DOSBox Staging with the current directory mounted as C:\
echo   and run COMPILE.BAT.
echo Env:    DOSBOX=^<binary or full path^>   default: dosbox
exit /b 0

:die
>&2 echo run.bat: !MSG!
exit /b 1