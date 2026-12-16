#!/bin/sh
# tests/run_tests.sh - build tests/perft.asm with the game modules (in place of
#                      src/main.asm) and run it in DOSBox without a window.
#
# Usage:  tests/run_tests.sh
# Env:    DOSBOX=<binary>   default: dosbox
#
# Prints the results and exits non zero if a test (or the build) failed.
# Work files go to build/test/ (TASM/TLINK output: build/test/BUILD.LOG).

set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK="$ROOT/build/test"
DOSBOX="${DOSBOX:-dosbox}"
command -v "$DOSBOX" >/dev/null 2>&1 || { echo "run_tests.sh: '$DOSBOX' not found" >&2; exit 1; }

# Work tree: the game sources with the test program as MAIN, the build scripts and the tools
rm -rf "$WORK"
mkdir -p "$WORK/src"
cp "$ROOT"/src/*.asm "$ROOT"/src/*.inc "$WORK/src/"
cp "$ROOT/tests/perft.asm" "$WORK/src/main.asm"
cp "$ROOT/COMPILE.BAT" "$ROOT/run.sh" "$WORK/"
ln -s "$ROOT/tools" "$WORK/tools"

# DOSBox wrapper: close DOSBox once COMPILE.BAT (build + run) is done.
# A batch file started directly never returns to the next command, so it is CALLed.
cat > "$WORK/dosbox-batch.sh" <<EOF
#!/bin/sh
n=\$#
while [ \$n -gt 0 ]; do
    a=\$1; shift
    [ "\$a" = "COMPILE.BAT" ] && a="CALL COMPILE.BAT"
    set -- "\$@" "\$a"
    n=\$((n - 1))
done
exec "$DOSBOX" -conf "$WORK/dosbox.conf" "\$@" -c exit
EOF
chmod +x "$WORK/dosbox-batch.sh"

# Run as fast as possible
printf '[cpu]\ncore=dynamic\ncycles=max\n' > "$WORK/dosbox.conf"

cd "$WORK"
DOSBOX="$WORK/dosbox-batch.sh" SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy \
    timeout 600 sh ./run.sh > dosbox.log 2>&1 || true

if [ ! -f PERFT.TXT ]; then
    echo "run_tests.sh: no results - build or run failed" >&2
    [ -f BUILD.LOG ] && tr -d '\r' < BUILD.LOG | grep -iE "error|warning|fatal" | grep -v "None" >&2
    exit 1
fi

tr -d '\r' < PERFT.TXT
grep -q "^ALL OK" PERFT.TXT
