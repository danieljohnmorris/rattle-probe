# `rattle-probe`

[![CI](https://github.com/danieljohnmorris/rattle-probe/actions/workflows/ci.yml/badge.svg)](https://github.com/danieljohnmorris/rattle-probe/actions/workflows/ci.yml)
[![rattle_probe proof](https://maraca.dev/badge/rattle_probe.svg)](https://maraca.dev/#/seeds/rattle_probe)
[![rattle_probe score](https://maraca.dev/badge/rattle_probe.svg?metric=score)](https://maraca.dev/#/seeds/rattle_probe)
[![Docs](https://img.shields.io/badge/docs-rattle--probe-0f766e)](https://danieljohnmorris.github.io/rattle-probe/)
[![License](https://img.shields.io/badge/license-Apache--2.0-555)](LICENSE)

Zero-C, AnTT-proved TLS 1.3 and post-quantum `X25519MLKEM768` (`0x11ec`) diagnostic and CI audit CLI, built on [`rattle-tls`](https://github.com/danieljohnmorris/rattle-tls) and [`rattle-async`](https://github.com/danieljohnmorris/rattle-async).

- **Documentation:** [danieljohnmorris.github.io/rattle-probe](https://danieljohnmorris.github.io/rattle-probe/)
- **Registry:** `maraca install rattle_probe` (`v0.2.0`, **7/7 ★ `full_spec`**, 0 axioms, 0 proof holes, 7 Couplet `ONE-LINER` proofs)

---

## Install & Quickstart

```sh
maraca install rattle_probe

# Audit TLS 1.3 + post-quantum X25519MLKEM768 negotiation
rattle-probe cloudflare.com

# Enforce PQ + TLS 1.3 + minimum 30 days cert validity in CI (JSON or SARIF 2.1.0 output)
rattle-probe api.example.com:443 --require-pq --require-tls13 --min-days 30 --json
rattle-probe --hosts cloudflare.com,github.com --require-tls13 --sarif

# Also test classical X25519 fallback compatibility
rattle-probe cloudflare.com --pq-fallback --fail-on-warn
```

### Reusable GitHub Action (`action.yml`)

```yaml
- name: Audit TLS 1.3 & Post-Quantum Readiness
  uses: danieljohnmorris/rattle-probe@v0.2.0
  with:
    hosts: "cloudflare.com,api.example.com:443"
    require-pq: "true"
    require-tls13: "true"
    min-days: "30"
    sarif: "true"
```

---

## CLI Flags & Exit Codes

| Flag | Description |
|---|---|
| `--json` | Emit machine-readable JSON (safe RFC 8259 escaping on all fields and error paths) |
| `--sarif` | Emit SARIF 2.1.0 JSON compatible with the GitHub Security tab |
| `--hosts <csv>` | Multi-host batch audit mode (comma-separated `host[:port]` list) |
| `--pq-fallback` | Run a second probe without `X25519MLKEM768` to verify classical fallback |
| `--alpn <proto>` | ALPN offer: `both` (default), `h2`, or `http/1.1` |
| `--require-pq` | Exit `1` unless `X25519MLKEM768` (`0x11ec`) is negotiated |
| `--require-tls13` | Exit `1` unless a TLS 1.3 cipher suite is negotiated |
| `--min-days <N>` | Minimum whole remaining leaf certificate validity days (default: `0`) |
| `--fail-on-warn` | Exit `1` if any warning is raised (e.g., no PQ or failed classical fallback) |

**Exit codes (proved in `specs/Lib.antt`):** `0` pass · `1` policy failure · `2` usage or connection/TLS error.

---

## What Bugs Are Impossible by Construction

| Failure Class | Guarantee in `rattle-probe` |
|---|---|
| **C / OpenSSL Memory Corruption** | Zero C code, zero OpenSSL runtime dependency. Single `301 KB` native binary linking only `libSystem` on macOS. |
| **Policy / Exit-Code Drift** | All `7/7` public policy functions (`is_pq_group`, `is_tls13_cipher`, `valid_port`, `evaluate_policy`, `exit_code_for`, `cert_remaining_days`, `compute_has_warn`) are machine-checked in AnTT (`★ full_spec`, `0` axioms, `0` holes). |
| **Expiry Integer Underflow** | `cert_remaining_days` is proved total and saturates at `0` for expired certificates. |
| **Malformed Port / IPv6 Handling** | Strict parser rejects port `0`, `> 65535`, and unbracketed malformed endpoints before dialing. |

---

## Comparison

| Tool | Runtime | Binary / Footprint | PQ `X25519MLKEM768` | Median Latency (`cloudflare.com:443`) | Formal Policy Proofs |
|---|---|---|---|---|---|
| **`rattle-probe`** | Pure Rattle (zero C) | **`301 KB`** | Native (FIPS 203) | **`46.8 ms`** | **AnTT `7/7 ★ full_spec`** |
| `openssl s_client` | C (OpenSSL 3.5) | Multi-MB + dylibs | OpenSSL 3.5+ | `63.6 ms` | None |
| `testssl.sh` | Bash + OpenSSL | Script + OpenSSL | Depends on OpenSSL | Seconds | None |

---

## Verify Locally

```sh
maraca shake --brief
maraca test
maraca build
```

## License

Apache-2.0
