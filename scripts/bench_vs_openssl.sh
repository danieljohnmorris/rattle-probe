#!/usr/bin/env bash
set -euo pipefail
TARGET="${1:-cloudflare.com:443}"
HOST="${TARGET%%:*}"
PORT="${TARGET##*:}"
if [[ "$HOST" == "$PORT" ]]; then PORT="443"; fi
BIN="${2:-./target/debug/rattle_probe}"
RUNS="${RUNS:-5}"

python3 - "$HOST" "$PORT" "$BIN" "$RUNS" <<'PY'
import statistics, subprocess, sys, time
host, port, bin_path, runs = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])

def measure(cmd, stdin_bytes=b""):
    samples = []
    for _ in range(runs):
        t0 = time.perf_counter()
        p = subprocess.run(cmd, input=stdin_bytes, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        dt = (time.perf_counter() - t0) * 1000.0
        if p.returncode != 0:
            raise SystemExit(f"command failed ({p.returncode}): {' '.join(cmd)}")
        samples.append(dt)
    return statistics.median(samples), min(samples), max(samples)

rp_med, rp_min, rp_max = measure([bin_path, f"{host}:{port}", "--json"])
os_med, os_min, os_max = measure(
    ["openssl", "s_client", "-connect", f"{host}:{port}", "-servername", host, "-brief"],
    stdin_bytes=b"Q\n",
)
print(f"target:           {host}:{port} ({runs} runs)")
print(f"rattle-probe:     median={rp_med:.1f} ms  min={rp_min:.1f} ms  max={rp_max:.1f} ms")
print(f"openssl s_client: median={os_med:.1f} ms  min={os_min:.1f} ms  max={os_max:.1f} ms")
PY
