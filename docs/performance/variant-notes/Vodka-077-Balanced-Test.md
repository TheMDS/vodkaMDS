# Vodka 0.7.7 Build 5 — Balanced Test

Launch `vodka-launcher.exe` after closing the stock launcher and game. The launcher is copied from the official 0.7.7 installation. This variant shares the installed game and has its own copy of the stock settings, saves, and cache. Progress does not sync back to other variants.

The runtime comes from source commit `6a4f304a73eb96a7ba3504a956ec93f4d6527614`, with the local Build ID `6a4f304a73eb-local-balanced05`. It includes upstream 0.7.7 fixes, including the late alias descriptor retirement fix. Local changes retain the 192 MiB decoded zlib cache limit, Balanced preload policy (64 transition and 128 sibling candidates, with memory admission checks), descriptor cleanup diagnostics, and three sidecar switches.

| Sidecar | Initial value | Purpose |
|---|---|---|
| `ray-tracing.txt` | `hardware` | Set to `off` to use the existing empty-TLAS path; this can materially reduce lighting quality. |
| `card-times.txt` | `0` | Set to `1` to enable GPU queue timestamp reports. |
| `thin-trace-ms.txt` | `0` | Set to `10` for deferred-command submission traces taking at least 10 ms. |

Change the files while the game is closed. For the first comparison, keep hardware RT, diagnostics off, 1920×1080 DLSS Performance, frame generation off, and the 60 FPS cap, matching the stock benchmark. The custom binary is compiled with the regular optimized release profile and x86-64-v3. The official release also uses profile-guided optimization, so a comparison may reflect that compiler difference.

The source checkout is `B:\GTA62\vodka-audit-077`. Skip launcher updates for this variant to preserve the custom runtime.
