# Vodka 0.7.6 Build 4 — Trace Test

Open `vodka-launcher.exe` after closing any other Vodka instance. This build uses a copy of Build 3's settings, saves, and cache. It retains Balanced pipeline policy, the 192 MiB zlib cache, descriptor cleanup, and the RT override.

The runtime reads `card-times.txt` and `thin-trace-ms.txt` beside `vodka.exe` the first time each diagnostic is used. This works independently of the launcher's environment filtering. The default values are `1` and `10` respectively. Set both files to `0` while the game is closed to disable these diagnostics for uninstrumented play. Restore `1` and `10` for profiling.

Look for these messages in `logs/launcher.log`:

- `local build: card-times.txt overrides LARP_CARD_TIMES` with `mode=true`
- `local build: thin-trace-ms.txt overrides LARP_THIN_TRACE_MS` with `ms=10`
- `the card's time by what ran` for queue timestamp totals
- Deferred submission wall-time fields such as `closed_us`, `inline_us`, `sleep_us`, `waits`, `incomplete` and `other_us`.

The timestamp reports describe work on individual GPU queues, which can overlap. The deferred submission fields measure CPU wall time and can overlap worker activity. Instrumentation adds overhead, so compare a repeat of the same gameplay with the diagnostic files set to zero.

Use the same in-game settings, scene, and 60 FPS cap for comparisons. The source checkout is `B:\GTA62\vodka-audit-076` and Build 4 identifies as `0f331e0875b1-local-trace04`.
