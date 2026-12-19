# Vodka 0.7.7 Build 8 — Compute Test

Launch `vodka-launcher.exe` after closing the previous game and launcher. This is Build 7 plus an experimental shader profile override for three expensive graphics-queue lighting gather compute programs and more detailed compute-list diagnostics.

`shader-profiles.txt` selects Standard optimization for the three specific program hashes below. The candidate DXIL was generated offline for NVIDIA wave32 and passed the Microsoft DXIL validator for all three. No runtime GPU speedup has been established yet.

| Program | Default approximate DXIL IR instructions | Candidate |
|---|---:|---:|
| `5d31643ffcd84085` | 5,290 | 4,777 |
| `e5008781a83e9e6d` | 4,681 | 4,199 |
| `26cf79a814c4a7c8` | 3,898 | 3,660 |

The exact sidecar contents enter the translator's existing effective-settings cache digest. This can trigger a one-time shader/pipeline preparation pass to prevent reuse of translations generated with different settings. Keep the existing cache directory. Empty or rename the file with the game closed to restore the upstream default profiles. An explicitly supplied `LARP_SHADER_PROFILES` environment value takes precedence.

The runtime reports `GPU compute programs` separately for the graphics and compute queues. `GPU compute list composition` reports GPU compute time inside lists with no draw marks and lists that also contain draw marks, along with recorded render-phase scope where available. A no-draw-mark list is a candidate for inspection, since it may still include graphics-only barriers and other operations. Build 8 preserves the original queue assignment and fence ordering.

Initial settings match the Build 7 driving capture: five recording workers, host async compute enabled, RT off, GPU timing on, and thin threshold 10 ms. Use the same route for comparison. Set both diagnostic files to `0` while closed for a separate uninstrumented run.

Build ID `6a4f304a73eb-local-compute08`. Source: `B:\GTA62\vodka-audit-077`.
