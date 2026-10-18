  #!/bin/sh
# run.sh - launch DOSBox Staging with the current directory mounted as C:\
#          and run COMPILE.BAT (assemble src/*.asm, link, run).
#
# Usage:  ./run.sh              normal SDL window
#         ./run.sh --vnc        headless: Xvfb + x11vnc on port 5900
#         ./run.sh --vnc -p 5901
#
# Env:    DOSBOX=<binary>       default: dosbox
#         VNC_PASSWORD=<pw>     protect the VNC server (default: no password)
#         VNC_DISPLAY=<n>       Xvfb display number (default: 99)
#         VNC_GEOMETRY=WxHxD    Xvfb screen (default: 1024x768x24)
#
# Alpine packages: dosbox-staging  (+ xvfb x11vnc mesa-dri-gallium for --vnc)

set -eu

DOSBOX="${DOSBOX:-dosbox}"
USE_VNC=0
VNC_PORT=5900
VNC_DISPLAY="${VNC_DISPLAY:-99}"
VNC_GEOMETRY="${VNC_GEOMETRY:-1024x768x24}"

die() { echo "run.sh: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "'$1' not found (install $2)"; }

while [ $# -gt 0 ]; do
    case "$1" in
        -v|--vnc)  USE_VNC=1 ;;
        -p|--port) [ $# -ge 2 ] || die "--port needs a value"; VNC_PORT="$2"; shift ;;
        -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
        *)         die "unknown option: $1 (try --help)" ;;
    esac
    shift
done

WD="$PWD"
[ -f "$WD/COMPILE.BAT" ] || die "COMPILE.BAT not found in $WD"
[ -d "$WD/src" ]         || die "src/ not found in $WD"
[ -d "$WD/tools/tasm" ]  || die "tools/tasm/ not found in $WD"
mkdir -p "$WD/build"
need "$DOSBOX" dosbox-staging

# DOSBox Staging < 0.81 has no FOR command, so the source list is built
# here: build/FILES.BAT (one CALL per .asm) and build/LINK.RSP (MAIN last).
# DOS names are uppercase 8.3; CRLF line endings for DOS.
FILES="$WD/build/FILES.BAT"
RSP="$WD/build/LINK.RSP"
printf '@ECHO OFF\r\n' > "$FILES"
: > "$RSP"
HAS_MAIN=0
for f in "$WD"/src/*; do
    [ -f "$f" ] || continue
    name=$(basename "$f")
    case "$name" in *.[aA][sS][mM]) ;; *) continue ;; esac
    base=$(echo "${name%.*}" | tr 'a-z' 'A-Z')
    [ ${#base} -le 8 ] || die "src/$name: name longer than 8 characters (DOS 8.3)"
    printf 'CALL C:\\COMPILE.BAT _asm %s.ASM\r\n' "$base" >> "$FILES"
    if [ "$base" = "MAIN" ]; then
        HAS_MAIN=1
    else
        printf '%s.OBJ+\r\n' "$base" >> "$RSP"
    fi
done
[ "$HAS_MAIN" -eq 1 ] || die "src/main.asm not found"
printf 'MAIN.OBJ\r\nMAIN.EXE\r\nMAIN.MAP\r\n' >> "$RSP"

# Mount WD as C:, switch to it, run the build script.
set -- -c "mount c \"$WD\"" -c "c:" -c "COMPILE.BAT"

if [ "$USE_VNC" -eq 0 ]; then
    exec "$DOSBOX" "$@"
fi

# ---------------- VNC mode ----------------
need Xvfb xvfb
need x11vnc x11vnc

XVFB_PID=""
VNC_PID=""
cleanup() {
    [ -n "$VNC_PID" ]  && kill "$VNC_PID"  2>/dev/null || true
    [ -n "$XVFB_PID" ] && kill "$XVFB_PID" 2>/dev/null || true
}
trap cleanup EXIT
trap 'exit 130' INT TERM

[ -e "/tmp/.X11-unix/X$VNC_DISPLAY" ] && die "display :$VNC_DISPLAY already in use (set VNC_DISPLAY)"

Xvfb ":$VNC_DISPLAY" -screen 0 "$VNC_GEOMETRY" -nolisten tcp >/dev/null 2>&1 &
XVFB_PID=$!

i=0
while [ ! -e "/tmp/.X11-unix/X$VNC_DISPLAY" ]; do
    i=$((i + 1))
    [ "$i" -le 50 ] || die "Xvfb did not start"
    sleep 0.1
done

if [ -n "${VNC_PASSWORD:-}" ]; then
    x11vnc -display ":$VNC_DISPLAY" -rfbport "$VNC_PORT" -passwd "$VNC_PASSWORD" \
           -forever -shared -noshm -quiet > build/x11vnc.log &
else
    echo "run.sh: WARNING: VNC has no password (set VNC_PASSWORD)" >&2
    x11vnc -display ":$VNC_DISPLAY" -rfbport "$VNC_PORT" -nopw \
           -forever -shared -noshm -quiet > build/x11vnc.log &
fi
VNC_PID=$!

echo "run.sh: VNC server on port $VNC_PORT (display :$VNC_DISPLAY)"

# software texture renderer: Xvfb has no usable GL visual; dummy audio
DISPLAY=":$VNC_DISPLAY" SDL_VIDEODRIVER=x11 SDL_AUDIODRIVER=dummy \
    "$DOSBOX" --set output=texture --set texture_renderer=software \
              --set fullscreen=true "$@"
