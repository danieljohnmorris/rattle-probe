# `rattle-probe`

Zero-C, AnTT-proved TLS 1.3 and post-quantum `X25519MLKEM768` (`0x11ec`) diagnostic and CI audit CLI, built on `rattle_tls` and `rattle_async`.

- **Zero C, zero OpenSSL runtime dependency.** Pure Rattle from TCP socket through RFC 1035 DNS, TLS 1.3 record/handshake, `X25519MLKEM768` hybrid key exchange, and X.509 certificate verification.
- **Machine-checked policy core.** `src/policy.rt` proves `is_pq_group`, `is_tls13_cipher`, `valid_port`, `evaluate_policy`, and `exit_code_for` against `specs/Lib.antt` in AnTT (`0` axioms, `0` proof holes).
- **CI-ready.** Supports `--json`, `--pq-fallback`, `--alpn h2|http/1.1|both`, `--require-pq`, `--require-tls13`, `--min-days <N>`, and `--fail-on-warn`. Exit codes: `0` pass, `1` policy fail, `2` usage/connection error.

## Build & Test

```sh
maraca test
maraca shake --brief
maraca build
```

## Usage

```sh
rattle-probe cloudflare.com
rattle-probe cloudflare.com --pq-fallback --json
rattle-probe example.com:443 --require-pq --require-tls13 --fail-on-warn
```

## Benchmark vs `openssl s_client`

```sh
bash scripts/bench_vs_openssl.sh cloudflare.com:443
```
