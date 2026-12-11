#!/usr/bin/env bash
set -euo pipefail

N="${N:-300}"
REPS="${REPS:-5}"

case "$LANG_NAME" in
  python)
    CMD=(python /work/python/matrices.py)
    ;;
  r)
    CMD=(Rscript /work/r/matrices.R)
    ;;
  rust)
    rustc -C opt-level=3 /work/rust/src/main.rs -o /tmp/prog
    CMD=(/tmp/prog)
    ;;
  mojo)
    mojo build -O3 /work/mojo/matrices.mojo -o /tmp/prog
    CMD=(/tmp/prog)
    ;;
  *)
    echo "LANG_NAME desconocido: $LANG_NAME" >&2
    exit 1
    ;;
esac

# Calentamiento (se descarta)
"${CMD[@]}" "$N" >/dev/null

for ((i = 1; i <= REPS; i++)); do
  t0=$(date +%s%N)
  out=$("${CMD[@]}" "$N")
  t1=$(date +%s%N)
  echo "RUN $i $((t1 - t0)) $out"
done

# Pico de memoria residente (KB) medido en una corrida aparte
/usr/bin/time -f '%M' "${CMD[@]}" "$N" >/dev/null 2>/tmp/mem.txt || true
echo "MEM_KB $(cat /tmp/mem.txt)"
