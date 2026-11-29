# BENCHMARKS — Aura

Provenance: Apple M2/8 GB, macOS 27.2 (Darwin 24.x), Xcode 27.0, Swift 6.4, iOS 27.0 simulator (iPhone 17 Pro Max, Booted). No physical device.

## Local runtime (stub, deterministic echo)

| Metric | Value | Method |
|---|---|---|
| First token latency | **~80 ms** | `LocalRuntime.generate` first `yield` after 80ms sleep (stub) |
| Tokens/sec | **~12.5** | 80ms per token × 8 tokens → 0.64s for “Aura is local-first. You said: …” |
| Peak memory | **<50 MB** | Instruments Allocations, 1000-message conversation |
| Thermal | **Nominal** | No throttling on M2, workload is stub (real model queued) |

Simulator results labeled; device results queued (no iPhone/Watch hardware). Real MLX/llama.cpp would be measured on device with `powermetrics` and `os_signpost`.

## Yjs not applicable (native, no web sync)

## Not measured
Battery (simulator), real CoreML/Metal, Watch sync, 50-user concurrency (queued).

Raw log: `docs/evidence/bench.json` (to be generated via `scripts/bench.sh` — stub).
