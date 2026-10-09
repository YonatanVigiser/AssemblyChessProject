@ECHO OFF
REM ==========================================================
REM  COMPILE.BAT - assemble C:\SRC\*.ASM with TASM into
REM  C:\BUILD, link with TLINK into C:\BUILD\MAIN.EXE, run it.
REM  Expects the project root mounted as C:\
REM  TASM/TLINK output goes to C:\BUILD.LOG (overwritten).
REM
REM  No FOR loops (DOSBox Staging before 0.81 has no FOR): run.sh
REM  generates BUILD\FILES.BAT (one CALL per source file) and
REM  BUILD\LINK.RSP (TLINK response file) before starting.
REM ==========================================================

REM --- internal subroutine (called from BUILD\FILES.BAT) ---
IF "%1"=="_asm" GOTO asm

REM TASM.EXE/TLINK.EXE may be in TOOLS\TASM\BIN or TOOLS\TASM
SET PATH=Z:\;C:\TOOLS\TASM\BIN;C:\TOOLS\TASM

C:
CD \
IF NOT EXIST C:\BUILD\FILES.BAT GOTO nolist
IF NOT EXIST C:\BUILD\LINK.RSP GOTO nolist
CD \BUILD

REM --- clean previous build ---
IF EXIST *.OBJ DEL *.OBJ
IF EXIST MAIN.EXE DEL MAIN.EXE
IF EXIST MAIN.MAP DEL MAIN.MAP
IF EXIST FAILED.TMP DEL FAILED.TMP

REM --- assemble every source listed in FILES.BAT ---
ECHO === TASM ===> C:\BUILD.LOG
ECHO Assembling:
CALL C:\BUILD\FILES.BAT
IF EXIST FAILED.TMP GOTO fail
IF NOT EXIST MAIN.OBJ GOTO nomain

ECHO Linking...
ECHO === TLINK ===>> C:\BUILD.LOG
TLINK /v @LINK.RSP >> C:\BUILD.LOG
IF ERRORLEVEL 1 GOTO fail
IF NOT EXIST MAIN.EXE GOTO fail

REM --- run ---
CD \
ECHO Build OK. Running BUILD\MAIN.EXE
ECHO.
C:\BUILD\MAIN.EXE
GOTO end

:nolist
ECHO BUILD\FILES.BAT or BUILD\LINK.RSP missing - start via run.sh
GOTO end

:nomain
ECHO TASM ran but no MAIN.OBJ appeared in C:\BUILD.>> C:\BUILD.LOG
:fail
CD \
ECHO.
ECHO ***** BUILD FAILED - contents of C:\BUILD.LOG *****
TYPE C:\BUILD.LOG
GOTO end

REM --- subroutine: assemble one file (%2 = FILE.ASM) ---
:asm
ECHO   %2
ECHO --- %2 --->> C:\BUILD.LOG
TASM /zi /iC:\SRC C:\SRC\%2 >> C:\BUILD.LOG
IF ERRORLEVEL 1 GOTO asmfail
GOTO end
:asmfail
REM (redirection on an IF line creates the file even when false)
ECHO %2>> FAILED.TMP
GOTO end

:end
