# Build 9 — Vodka 0.7.7 Aggressive Test

Runtime ID: 6a4f304a73eb-local-aggressive09
SHA-256: 31A4785EB555D03B819A8795D475430E38FDB2DBE6FD58B63AAAA3BD076065BB

The launcher is unchanged from upstream 0.7.7. This runtime retains the cumulative Builds 5–8 changes and adds opt-in shader work gating and lighting/phase splitting. It uses five workers, async compute, RT off, and existing texture, mip and streaming settings. Its 49 copied data files match Build 8, and the cache is independent.

The new performance-experiments.txt enables lighting gates, wave fast skip, loop lighting gates, pixel wave skip, aggressive material gates, lighting split and P11 split. Removing the sidecar restores the upstream experiment defaults. The shader-profiles.txt has the three prior Standard rules plus 8bbcbda6008eaa37. These settings may trigger shader and pipeline preparation on first launch.

The actual staged executable translated and validated 39/39 captured shaders using Microsoft DXIL validation. 22 emitted DXIL blobs differed from the earlier defaults, including the profile changes. GPU speed, visual correctness and queue-splitting applicability still require gameplay testing. The upstream split experiments can affect reflections or lighting.

Source patch: B:\GTA62\build9-077-source.patch
Validation: B:\GTA62\gpu-audit-batch\build9-validation\validation.txt
Handoff: B:\GTA62\README.md
