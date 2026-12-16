#!/bin/sh
# tests/run_tests.sh - build each test program (tests/*.asm except testlib.asm)
#                      with the game modules, in place of src/main.asm, and run
#                      it in DOSBox without a window.
#
# Usage:  tests/run_tests.sh [test ...]    e.g. tests/run_tests.sh status
# Env:    DOSBOX=<binary>   default: dosbox
#
# Prints the results and exits non zero if a test (or a build) failed.
# Work files go to build/test/<test>/ (TASM/TLINK output: BUILD.LOG there).

set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
DOSBOX="${DOSBOX:-dosbox}"
command -v "$DOSBOX" >/dev/null 2>&1 || { echo "run_tests.sh: '$DOSBOX' not found" >&2; exit 1; }

if [ $# -eq 0 ]; then
    set --
    for f in "$ROOT"/tests/*.asm; do
        name=$(basename "$f" .asm)
        [ "$name" = "testlib" ] || set -- "$@" "$name"
    done
fi

# Builds and runs one test program. Prints its results, returns non zero on failure.
run_test() {
    name=$1
    work="$ROOT/build/test/$name"
    [ -f "$ROOT/tests/$name.asm" ] || { echo "run_tests.sh: no tests/$name.asm" >&2; return 1; }

    # Work tree: the game sources + the test library, the test program as MAIN,
    # the build scripts and the tools
    rm -rf "$work"
    mkdir -p "$work/src"
    cp "$ROOT"/src/*.asm "$ROOT"/src/*.inc "$work/src/"
    cp "$ROOT/tests/testlib.asm" "$ROOT/tests/testlib.inc" "$work/src/"
    cp "$ROOT/tests/$name.asm" "$work/src/main.asm"
    cp "$ROOT/COMPILE.BAT" "$ROOT/run.sh" "$work/"
    ln -s "$ROOT/tools" "$work/tools"

    # DOSBox wrapper: close DOSBox once COMPILE.BAT (build + run) is done.
    # A batch file started directly never returns to the next command, so it is CALLed.
    cat > "$work/dosbox-batch.sh" <<EOF
#!/bin/sh
n=\$#
while [ \$n -gt 0 ]; do
    a=\$1; shift
    [ "\$a" = "COMPILE.BAT" ] && a="CALL COMPILE.BAT"
    set -- "\$@" "\$a"
    n=\$((n - 1))
done
exec "$DOSBOX" -conf "$work/dosbox.conf" "\$@" -c exit
EOF
    chmod +x "$work/dosbox-batch.sh"

    # Run as fast as possible
    printf '[cpu]\ncore=dynamic\ncycles=max\n' > "$work/dosbox.conf"

    (cd "$work" && DOSBOX="$work/dosbox-batch.sh" SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy \
        timeout 600 sh ./run.sh > dosbox.log 2>&1) || true

    echo "=== $name"
    if [ ! -f "$work/RESULT.TXT" ]; then
        echo "no results - build or run failed"
        [ -f "$work/BUILD.LOG" ] && tr -d '\r' < "$work/BUILD.LOG" | grep -iE "error|warning|fatal" | grep -v "None"
        return 1
    fi
    tr -d '\r' < "$work/RESULT.TXT"
    grep -q "^ALL OK" "$work/RESULT.TXT"
}

status=0
for name in "$@"; do
    run_test "$name" || status=1
done
exit $status
