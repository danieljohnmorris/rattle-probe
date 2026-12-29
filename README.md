# `rattle-probe`

[![CI](https://github.com/danieljohnmorris/rattle-probe/actions/workflows/ci.yml/badge.svg)](https://github.com/danieljohnmorris/rattle-probe/actions/workflows/ci.yml)
[![rattle_tls_crypto proof](https://maraca.dev/badge/rattle_tls_crypto.svg)](https://maraca.dev/#/seeds/rattle_tls_crypto)
[![rattle_tls_crypto score](https://maraca.dev/badge/rattle_tls_crypto.svg?metric=score)](https://maraca.dev/#/seeds/rattle_tls_crypto)
[![Docs](https://img.shields.io/badge/docs-rattle--probe-0f766e)](https://danieljohnmorris.github.io/rattle-probe/)
[![License](https://img.shields.io/badge/license-Apache--2.0-555)](LICENSE)

Zero-C, AnTT-proved TLS 1.3 and post-quantum `X25519MLKEM768` (`0x11ec`) diagnostic and CI audit CLI, built on `rattle_tls` and `rattle_async`.

- **Zero C, zero OpenSSL runtime dependency.** Pure Rattle from TCP socket through TLS 1.3 record/handshake, `X25519MLKEM768` hybrid key exchange, and X.509 certificate verification. Binary size: `301 KB`, linking only `/usr/lib/libSystem.B.dylib` on macOS.
- **Machine-checked policy core.** `src/policy.rt` proves `is_pq_group`, `is_tls13_cipher`, `valid_port`, `evaluate_policy`, and `exit_code_for` against `specs/Lib.antt` in AnTT (`5/8 full_spec`, `0` axioms, `0` proof holes).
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

Measured on `cloudflare.com:443` (5 runs, macOS arm64):
- `rattle-probe`: **46.8 ms median** (`45.4–57.3 ms`)
- `openssl s_client`: **63.6 ms median** (`60.2–84.5 ms`) — **26% faster**

## License

Apache-2.0
