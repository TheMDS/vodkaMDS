# GTA VI and Vodka performance handoff
> Repository handoff of the tested 0.7.7 Build 12 snapshot. Paths referring to B: are historical workstation paths. Benchmark CSVs, historical source patches, shader-analysis summaries, portable settings and per-build notes included below are available in this directory. Raw shader containers, full runtime logs, binaries, game files, saves and caches remain on the original workstation.


This note captures the installation, custom builds, source changes, benchmark results, and unfinished work so another assistant or developer can continue without relying on this chat. The game is a compiled executable, so its original engine source is not available in this workspace.

## Installation and machine

- Workspace: B:\GTA62
- Game: B:\Games\Grand Theft Auto VI
- Game executable: B:\Games\Grand Theft Auto VI\game\game_scarlett_master.exe
- Original Vodka portable install: B:\Games\Grand Theft Auto VI\vodkaOSS\VODKA-Portable-0.7.5
- Matching Vodka source checkout: B:\GTA62\vodka-audit-076
- Matching source commit: 0f331e0875b1fec4acfb663a098a4d4bd7bc0fdc
- The checkout is from https://github.com/TheMDS/vodkaMDS and matches the 0.7.6 runtime build ID prefix.
- Hardware: Intel Core i7-13700K, 24 logical processors, 32 GB RAM, NVIDIA RTX 3070 with 8 GB VRAM. Display is 2560×1440 at 59/60 Hz.
- Game launch configuration: Series S profile, 1920×1080 output, DLSS Performance, DLSS frame generation off. Custom variants set hardware RT off using their local sidecar file.

The installed launcher identifies as Vodka 0.7.6, build ID 0f331e0875b1-20261216010048. The pre-existing source folder named vodkaMDS is at commit 926b76cb0a931daeb6f8bf04cd99907f4ff2f1cf, version 0.7.5. That folder is not the matching source for the installed executable. The separate vodka-audit-076 checkout is the 0.7.6 revision used for the custom builds.

## Build variants

Build 12 is the active custom variant under B:\Games\Grand Theft Auto VI\vodkaOSS. The other eleven custom variants are archived under B:\GTA62\vodka-variant-archive with their runtime binaries, launcher, data, saves, bindings, logs and settings. The original stock 0.7.7 portable install is still named VODKA-Portable-0.7.5. The game files are shared from the original game folder. Each copied launcher binary was unchanged from the corresponding official portable launcher.

| Variant | Folder | Runtime SHA-256 | Main changes |
|---|---|---|---|
| Build 1, VRAM Test | Vodka-076-VRAM-Test | FC3A9F0DBF1605E79D63D9D2EFFFA200811286A1FF1C003ED9C0D9464CEE9970 | Alias-pool cleanup fix, cleanup diagnostics, file-based RT override |
| Build 2, Memory Test | Vodka-076-Memory-Test | BBB6C69B32C083DDC73374EB7C97D61EADE50F32DAA2100BC426CF94F345833E | Build 1 plus 192 MiB decoded zlib cache and drawn-only graphics pipeline retention |
| Build 3, Balanced Test | Vodka-076-Balanced-Test | 8937FC2CE6A991BD6DDC8E4DE3C400575B511BFBC96003411FE305A5CD8B6F60 | Build 2 plus bounded graphics pipeline predictions and a GPU timing helper |
| Build 4, Trace Test | Vodka-076-Trace-Test | 39F9651F0596DE66D863A49D2A6BE106C6D761A7E95C082826F65CE570ED97D8 | Build 3 plus runtime sidecars for GPU timing and deferred command submission tracing |
| Build 5, 0.7.7 Balanced Test | Vodka-077-Balanced-Test | DCEFFDE4B2218399984281D3EEE156F9C106078678E806F2CEFE67F468CF5621 | Matching upstream 0.7.7 plus the local memory, Balanced pipeline, RT and tracing changes |
| Build 6, 0.7.7 Descriptor Test | Vodka-077-Descriptor-Test | FEEA26EEB94D3AFAF1479CCBC44F1F15420D965B668F24A2485F420E4F170753 | Build 5 plus decoded descriptor layout reuse, cheaper transient-table hashing and cache counters |
| Build 7, 0.7.7 Sync Test | Vodka-077-Sync-Test | 52B974F144AF410B462B29C43BA4A92AD088742D314E88CD7B0A68ED805BAE16 | Build 6 plus graphics fence-wait coalescing and detailed GPU queue dependency/work categories |
| Build 8, 0.7.7 Compute Test | Vodka-077-Compute-Test | CB6B1E1185A4516171F4DE3482F8A4B129C170B307CBCCA9F9A14A7B15D1C291 | Build 7 plus a three-shader optimization-profile experiment and per-queue compute program/list diagnostics |
| Build 9, 0.7.7 Aggressive Test | Vodka-077-Aggressive-Test | 31A4785EB555D03B819A8795D475430E38FDB2DBE6FD58B63AAAA3BD076065BB | Build 8 plus expanded shader work gating, upstream phase split experiments and a fourth shader optimization profile |
| Build 10, 0.7.7 Submission Test | Vodka-077-Submission-Test | E986644B5D52252E1CEC012F3CEE2F2C715438855ED59666933A383C6323751C | Build 8 shader policy plus bounded asynchronous submission preparation, repeat audit, and batched frame telemetry |
| Build 11, 0.7.7 Queue Test | Vodka-077-Queue-Test | 78ACFF11E5229FFE387072ED2D99871B45D1D91B837D3A30E33B1ACC5D7FD645 | Build 10 plus completed-fence caching, compute migration classification, and corrected worker timing |
| Build 12, 0.7.7 Deep Test | Vodka-077-Deep-Test | B6436AA4097499DDAA0776167A95A14706776C66C1657F3641E2496C19775981 | Build 10 policy plus idle memory trimming, contiguous card copy merging, expanded descriptor reuse, and three hot compute profiles |

Each folder includes TEST-BUILD.md. The GPU-Timing.cmd in Build 3 sets LARP_CARD_TIMES before opening the launcher, but this did not reach the game process. Details are below.

### Build 1: VRAM Test

Runtime: B:\Games\Grand Theft Auto VI\vodkaOSS\Vodka-076-VRAM-Test\vodka.exe

Source changes relative to matching 0.7.6:

- crates/larp-gpu/src/poolheap.rs schedules released descriptor keys for normal reset cleanup if the old alias-pool layout has already been retired. It retains the existing three-frame recording grace period and waits for all submitted GPU work to finish. It avoids attaching old descriptor keys to a newer layout that reuses the same address.
- crates/larp-gpu/src/host.rs logs the number of descriptor keys and slots cleared during reset cleanup.
- crates/larp-gpu/src/rt.rs reads ray-tracing.txt beside the runtime once at RT initialization. The word off selects Vodka's existing empty-TLAS path. The word hardware keeps hardware ray tracing. This is a file switch, not a launcher UI setting.

ray-tracing.txt currently contains off. The stock launcher sets LARP_RT=hardware, so the custom runtime's sidecar override takes priority. Change it only while the game is closed. RT off can cause major lighting loss. A screenshot from an interior showed a very dark room and washed-out outdoor lighting.

One observed RT-off scene showed 1 MB in the RT pool versus an earlier 387 MB, 4,990 MB reported card memory, and 502 MB alias pool. This was a different scene and is directional evidence, not a controlled A/B test.

### Build 2: Memory Test

Runtime: B:\Games\Grand Theft Auto VI\vodkaOSS\Vodka-076-Memory-Test\vodka.exe

Includes Build 1 changes. Additional changes:

- crates/larp-gpu/src/pipeline/make.rs defaults an unset local-build LARP_PRELOAD_NO_DEPTH mode to Drawn. This keeps previously drawn pipelines and skips speculative graphics preloads. Explicit modes such as auto, all, force, drawn, and off retain their existing parsing.
- crates/larp-hle/src/modules/dstorage/inflate_cache.rs caps the default decoded zlib working set to 192 MiB on this 32 GB system. Explicit LARP_INFLATE_CACHE_MB overrides still work up to the existing 2048 MiB limit. This is a disposable decoded-data cache. It is separate from in-flight decoding and on-disk DirectStorage cache.
- Unit tests cover the decoded cache default and explicit overrides.

The first build's startup log reported a 512 MiB decoded zlib working set and 14,285 retained graphics pipelines. Build 2 reported a 192 MiB decoded cache and 3,984 retained pipelines after startup.

First three-minute 60-cap comparison:

| Metric | Build 1 | Build 2 |
|---|---:|---:|
| Average FPS from Vodka frame logs | 41.05 | 37.00 |
| Peak Vodka private commit | 18.89 GiB | 17.62 GiB |
| Available physical RAM during sampled run | About 5.45–6.15 GiB | About 8.2–9.0 GiB |
| Hitch warnings | 0 | 2 |
| VRAM pressure | None | None |

Routes, scenes, draw counts, and sample timing were not controlled. Build 2's hitches were 135.7 ms and 84.2 ms. Their pipeline-wait fields were 186.3 ms and 95.1 ms. Do not treat the FPS comparison as proof that the memory change reduced performance.

### Build 3: Balanced Test

Runtime: B:\Games\Grand Theft Auto VI\vodkaOSS\Vodka-076-Balanced-Test\vodka.exe

Includes Build 2 changes. Additional work in crates/larp-gpu/src/pipeline/make.rs:

- Adds a Balanced preload mode. The local Build 3 default keeps previously drawn graphics pipelines and enables the existing bounded cut and sibling predictors.
- Limits those predictors to 64 transition/cut candidates and 128 variants related to pipelines drawn previously.
- Preserves memory and VRAM admission checks. Predicted PSOs require 4 GiB physical RAM and commit headroom. The full depth-only shadow pipeline tier is not enabled.
- Explicit LARP_PRELOAD_NO_DEPTH=drawn restores Build 2 behavior, while auto restores the stock Windows policy.
- LARP_CUT_PSO_PRELOAD=0 or LARP_WARM_SIBLINGS=0 can independently disable predictions if those values reach the runtime. The launcher currently clears managed LARP variables.
- Adds tests for prediction policy and memory floors.

Latest Build 3 run:

- Runtime log confirms Balanced mode, cuts=true, siblings=true, predict=true.
- Startup listed 93,781 pipeline records, found 128 related variants and 38 transition candidates, and ended with 4,151 kept preloads including 2,682 compute pipelines.
- RT off and DLSS Performance were confirmed. DLSS input was 960×544, output 1920×1080.
- The FPS cap was changed to 60 at 09:26:01 UTC. Over the following three minutes, Vodka frame-count-weighted reports averaged about 39.8 FPS. OS process-title samples averaged about 40.1 FPS.
- GPU utilization averaged 97.7%. Sampled VRAM use averaged about 6.0 GiB. Card memory logs did not report VRAM pressure in the sampled summaries.
- Vodka averaged about 11.1 GiB resident and 17.36 GiB committed in the OS sample. Available physical RAM averaged about 9.6 GiB. Commit headroom averaged about 1.7 GiB.
- Two hitch warnings were recorded, at 68.6 ms and 85.4 ms. Their thin_wait fields were 47.7 ms and 69.0 ms. Both had zero GPU-wait and zero pipeline-wait fields.
- RT off visibly reduces interior lighting.

Build 2's separate three-minute run averaged about 41.5 FPS, with two hitches of 68.0 ms and 69.9 ms. Those hitches had zero pipeline-wait fields. These tests used different gameplay conditions and are not controlled comparisons.

At the handoff request, the latest Build 3 runtime log was still reporting 60 FPS. Last observed frame report was at 09:40:51 UTC on December 16, 2026. The user was actively playing.

## Interpreting GPU utilization and power

One RTX 3070 sample during Build 3 gameplay showed 77–79% GPU utilization, 30–32% memory-controller utilization, graphics clock 1815 MHz, memory clock 7001 MHz, power draw about 68 W, temperature 46.5 °C, and a reported fan speed of 59%. This was a short sample, not a synchronized full benchmark. Another gameplay window averaged about 97.7% utilization, but power and clocks were not sampled throughout that full window.

GPU utilization measures time with at least one kernel executing. Memory-controller utilization measures time global memory was read or written. High GPU utilization with lower memory-controller utilization does not mean the GPU is idle or that textures are irrelevant. Shader/compute work, dependencies, or translation overhead can still be limiting. The 68 W reading shows low board power in that short sample. It does not identify the cause by itself.

Earlier we incorrectly assumed RT was off and attributed a 41–45 FPS run to DLSS Performance. The original runtime log later proved hardware RT was on, and the FPS sample occurred at DLSS Quality with 1280×720 internal rendering. DLSS Performance was activated afterward at 960×544.

## Why detailed GPU timing did not appear

Build 3's GPU-Timing.cmd sets LARP_CARD_TIMES=1 for the launcher. The Windows launcher removes environment variables in its managed LARP list before starting the game. LARP_CARD_TIMES is in that list. The launcher does not restore it as a child setting, so it never reached vodka.exe. Runtime logs contained no LARP_CARD_TIMES or “the card's time by what ran” reports. The helper as written is ineffective.

The normal frame log's “0.0 ms on the GPU” is a separate host submission metric rounded to tenths. It is not a GPU execution measurement.

LARP_THIN_TRACE_MS also defaults to zero and is not exposed by this launcher as a setting. In crates/larp-gpu/src/list/thin.rs, that threshold enables wall-clock details for deferred-list submission. Aggregate hitch accounting still records thin_wait without it. This counter measures time in translation, work stealing, or waiting for deferred command recording. It does not measure GPU time.

## Uncommitted source state

The cumulative Build 1–3 source modifications are in B:\GTA62\vodka-audit-076, at the matching 0.7.6 commit with uncommitted changes:

- crates/larp-gpu/src/poolheap.rs: stale alias-pool descriptor cleanup and regression tests.
- crates/larp-gpu/src/host.rs: cleanup diagnostics.
- crates/larp-gpu/src/rt.rs: ray-tracing.txt override and parser tests.
- crates/larp-hle/src/modules/dstorage/inflate_cache.rs: 192 MiB cache default and tests.
- crates/larp-gpu/src/pipeline/make.rs: Drawn memory mode, Balanced mode, bounded predictions, and tests.

These edits were never committed. The source checkout is separate from the original 0.7.5 folder under vodkaOSS.

The matching upstream source archive contained 1,211 text files and approximately 1,223,025 lines. Automated pattern scans covered the source and shaders, then relevant rendering, memory, and list-translation paths were read. This was not a manual line-by-line review of every line. The proprietary game executable and assets were not source-audited.

## Build environment and verification

Build host had Visual Studio 2022 Community, MSVC 14.44.35207, and Rust 1.98.1 MSVC. The release build used x86-64-v3. The Windows SDK libraries were initially unavailable to cargo and were extracted from Microsoft's NuGet package into the checkout's target/sdk directory. No system-wide SDK install was made. DXC was taken from that extracted SDK.

Representative cargo commands:

```powershell
$env:VODKA_BUILD_ID = '0f331e0875b1-local-balanced03'
$env:RUSTFLAGS = '-C target-cpu=x86-64-v3'
cargo +1.98.1-x86_64-pc-windows-msvc build --release --locked -p larp --target x86_64-pc-windows-msvc --offline
cargo +1.98.1-x86_64-pc-windows-msvc test --offline --locked -p larp-gpu --lib --target x86_64-pc-windows-msvc
```

These also need MSVC linker and libraries, Windows SDK UCRT and UM libraries, include directories, and DXC environment variables. The exact transient shell setup was not saved as a build script.

Test results:

- Build 1: GPU library 1,183 passed, 39 ignored.
- Build 2: GPU library 1,184 passed, 39 ignored. DirectStorage tests 65 passed.
- Build 3: GPU library 1,184 passed, 39 ignored.

Windows path tests failed when the sandbox redirected temp paths. They passed after rerunning with the B: test temp folder. The pipeline cache also refuses to write inside the source checkout, so keep test temp paths outside it.

The original runtime hash was checked and remained A9E9DE63B5BA54604B1FAD86ADB5F776DAC4CED64834AC7D458F73F0EDE126BE. No original game files were edited.

## Save and cache isolation

Every variant has separate data, settings, bindings, saves, and cache. Saves do not sync automatically. Build 3's 20 save files were checked against Build 2's files when copied. The source build used the latest on-disk save snapshot at staging time. Since Build 2 remained open during the final Build 3 staging, saves made after that copy are not in Build 3.

## Build 4: Trace Test

Build 4 was built and deployed on December 16, 2026, after the initial handoff. Open `B:\Games\Grand Theft Auto VI\vodkaOSS\Vodka-076-Trace-Test\vodka-launcher.exe`. The runtime identifies as `0f331e0875b1-local-trace04`. The release build succeeded and the deployed executable's SHA-256 matches the release output. The 24 copied data files match Build 3 by hash. No Build 4 gameplay or unit-test run has been completed yet.

- `crates/larp-gpu/src/cardzones.rs`: reads `card-times.txt` beside the runtime; an explicit `1` enables the existing queue timestamp reporting. Logs the selected override once. Explicit `0` disables it.
- `crates/larp-gpu/src/list/thin.rs`: reads `thin-trace-ms.txt` beside the runtime as a millisecond threshold and logs the selected override once. Explicit `0` disables tracing. The threshold defaults to `10` in the deployed variant.
- Both sidecars bypass the launcher's environment handling. Build 4 uses the same launcher binary as Build 3. The checkout also contains earlier partial edits to `crates/larp-gpu/build.rs` and `launcher/src-tauri/src/process/environment.rs`; the launcher was not rebuilt.
- Defaults in Build 4 are card timing on, thin trace threshold 10 ms, and RT off. For a comparison run, close the game and set both diagnostic files to `0`. Restore `1` and `10` for profiling.
- Build 4 retains the Build 3 scheduler and memory/pipeline policy while collecting the data needed to choose further optimizations. The next step is to confirm both startup override messages and GPU queue timestamp reports in `logs/launcher.log`, then profile a representative gameplay route at the 60 FPS cap.

Findings to carry into Build 4:

- thin_wait is measured around submitted() in crates/larp-gpu/src/list/thin.rs. It includes time closing lists, translating work inline, work stealing, and waiting for translator workers. It is CPU-side elapsed time, not GPU execution time.
- submitted() marks the current batch required, promotes still-queued work, wakes idle workers, translates a queued recording inline when useful, and waits for active workers in 5 ms condition-variable intervals.
- The two latest Build 3 hitches had 47.7 ms and 69.0 ms thin_wait, while GPU wait and pipeline wait were zero. That points toward deferred command translation or scheduling for those specific hitch events, not pipeline compilation.
- Enable LARP_THIN_TRACE_MS inside the actual game process to obtain closed_us, inline_us, sleep_us, waits, incomplete, and other_us for long submissions. The launcher currently filters this managed environment variable.
- Fix diagnostic propagation using a custom launcher setting or a runtime-read sidecar file. Add a startup log proving the setting is active. Do the same for LARP_CARD_TIMES, then confirm the cardzones queue timestamp clocks initialize and the report “the card's time by what ran” appears.
- Compare instrumented and uninstrumented runs because timing instrumentation itself can change performance.
- Record NVIDIA power, graphics and memory clocks, temperature, fan, GPU utilization, memory-controller utilization, VRAM, CPU thread activity, and Vodka frame stats at the same time. Do not infer utilization means GPU is hot or drawing maximum power.
- The Build 3 GPU-Timing.cmd did not enable GPU timing. Correct that before presenting per-pass timing conclusions.
- Control the route, scene, camera, cap, and render settings for A/B tests. The current variants' FPS numbers are directional because tests were not fully matched.

## Variant links

- [Build 1 VRAM Test](<B:/GTA62/vodka-variant-archive/Vodka-076-VRAM-Test>)
- [Build 2 Memory Test](<B:/GTA62/vodka-variant-archive/Vodka-076-Memory-Test>)
- [Build 3 Balanced Test](<B:/GTA62/vodka-variant-archive/Vodka-076-Balanced-Test>)
- [Build 4 Trace Test](<B:/GTA62/vodka-variant-archive/Vodka-076-Trace-Test>)
- [Build 5 Balanced Test](<B:/GTA62/vodka-variant-archive/Vodka-077-Balanced-Test>)
- [Build 6 Descriptor Test](<B:/GTA62/vodka-variant-archive/Vodka-077-Descriptor-Test>)
- [Build 7 Sync Test](<B:/GTA62/vodka-variant-archive/Vodka-077-Sync-Test>)
- [Build 8 Compute Test](<B:/GTA62/vodka-variant-archive/Vodka-077-Compute-Test>)
- [Build 9 Aggressive Test](<B:/GTA62/vodka-variant-archive/Vodka-077-Aggressive-Test>)
- [Build 10 Submission Test](<B:/GTA62/vodka-variant-archive/Vodka-077-Submission-Test>)
- [Build 11 Queue Test](<B:/GTA62/vodka-variant-archive/Vodka-077-Queue-Test>)
- [Build 12 Deep Test](<B:/Games/Grand Theft Auto VI/vodkaOSS/Vodka-077-Deep-Test>)
- [Matching source checkout](<B:/GTA62/vodka-audit-076>)
- [Game directory](<B:/Games/Grand Theft Auto VI>)

## Stock Vodka 0.7.7 baseline (December 17, 2026 UTC)

The user updated the original portable install in place to 0.7.7. Its folder name still ends in `0.7.5`. The running process logged version `0.7.7`, build ID `6a4f304a73eb-20261217013752`. The [release notes](https://github.com/skuza-oss/vodka/releases/tag/v0.7.7) report improvements to thin submission, descriptor handling, async compute, streaming, memory allocation and shader cache behavior.

The stock run used the Series S profile, 1920×1080 DLSS Performance (960×544 input), 60 FPS cap, frame generation off, Reflex Boost, hardware RT on, 512 MiB decoded zlib cache and Auto graphics pipeline preloading. Startup retained 13,529 preloaded pipelines, of which 2,682 were compute. The gameplay sample ran from 07:41:11 to 07:44:02 UTC, with 33 OS/GPU samples and 6,160 frames in the corresponding runtime intervals.

| Metric | Stock 0.7.7 |
|---|---:|
| Log FPS | 35.71 |
| Process-title sample FPS | 35.88 |
| Vodka resident RAM | 11.46 GiB |
| Vodka private commit | 17.68 GiB |
| Available physical RAM | 8.38 GiB |
| System commit headroom | 2.58 GiB |
| GPU utilization | 97.36% |
| Memory-controller utilization | 16.06% |
| NVIDIA VRAM used | 6,455 MiB |
| Board power | 138.44 W |
| GPU temperature | 63.67 °C |
| Graphics / memory clock | 1,980 / 7,001 MHz |

The seven card-memory summaries showed no pressure events. There was one 65.5 ms hitch, with 43.2 ms in Reflex and 8.5 ms in thin wait. GPU wait and pipeline wait were zero. These are different gameplay conditions from Build 3, and stock uses hardware RT while the custom variants use RT off. Compare matched routes/settings before assigning a performance gain to any code change. Raw captures: [stock-077-baseline.csv](captures/stock-077-baseline.csv) and [stock-077-baseline.log](B:/GTA62/stock-077-baseline.log).

## Build 5: 0.7.7 Balanced Test

Built and deployed December 17, 2026 UTC. The separate [0.7.7 source checkout](B:/GTA62/vodka-audit-077) is at upstream commit `6a4f304a73eb96a7ba3504a956ec93f4d6527614` from `https://github.com/skuza-oss/vodka.git`. The runtime identifies as `6a4f304a73eb-local-balanced05` and uses the official 0.7.7 launcher with copied stock settings, 15.9 GiB cache and saves. The final refresh matched all 49 source data files by SHA-256. The data represents the save snapshot when the refresh was performed; later stock progress remains in the stock profile.

Upstream now handles late alias-view release in `poolheap.rs` through `State::release_views`, including enqueuing descriptor keys when the original layout has already retired. Its regression test `a_cut_retires_without_another_placement_and_late_drop_starts_new_grace` covers the late release. The Build 1 poolheap patch was therefore not reapplied. The following six source changes were carried forward cleanly from Build 4:

- `crates/larp-gpu/src/host.rs`: alias descriptor cleanup count logging.
- `crates/larp-gpu/src/rt.rs`: local `ray-tracing.txt` switch.
- `crates/larp-hle/src/modules/dstorage/inflate_cache.rs`: 192 MiB default disposable decoded zlib cache, with existing explicit overrides.
- `crates/larp-gpu/src/pipeline/make.rs`: Balanced draw history plus bounded 64 cut and 128 sibling predictions with existing memory admission checks.
- `crates/larp-gpu/src/cardzones.rs`: `card-times.txt` override and logging.
- `crates/larp-gpu/src/list/thin.rs`: `thin-trace-ms.txt` override and logging.

The 0.7.7 build used the same Rust 1.98.1 MSVC, Windows SDK and `-C target-cpu=x86-64-v3` settings as Build 4. Cargo used `CARGO_TARGET_DIR=B:\GTA62\vodka-audit-076\target` for dependency reuse; the shared target's release `vodka.exe` now contains Build 5. The installed Build 4 binary remains in its own variant directory. The locked offline optimized release build succeeded in 5m06s. Stock 0.7.7 also uses LLVM PGO, which was not reproduced by this local build. No separate unit-test run was performed for Build 5.

Build 5 starts with hardware RT enabled, `card-times.txt=0` and `thin-trace-ms.txt=0` for comparison against stock. Diagnostic settings can be restored to `1` and `10` while closed. The RT sidecar accepts `off` if required. Keep the same 60 FPS cap, DLSS Performance, Reflex Boost and other stock visual settings for the first baseline. The new Build 5 launcher is at `B:\Games\Grand Theft Auto VI\vodkaOSS\Vodka-077-Balanced-Test\vodka-launcher.exe`.

### Build 5 first gameplay capture

The December 17 run confirmed the local build ID, hardware RT, DLSS Performance at 960×544 → 1920×1080, frame generation off, 60 FPS cap and Reflex Boost. Both detailed trace options were disabled. The startup queue drained with 4,094 retained preloads, 2,682 compute pipelines, 128 related variants and 37 cut candidates. The stock startup retained 13,529 preloads. The decoded cache limit was 192 MiB versus the stock 512 MiB.

The sample from 08:06:57 to 08:09:54 UTC contained 34 OS/GPU observations and 6,074 frames in runtime intervals totaling 177.47 seconds.

| Metric | Stock 0.7.7 | Build 5 |
|---|---:|---:|
| Frame-weighted FPS | 35.71 | 34.23 |
| Vodka resident RAM | 11.46 GiB | 11.05 GiB |
| Vodka private commit | 17.68 GiB | 17.68 GiB |
| Available physical RAM | 8.38 GiB | 9.32 GiB |
| System commit headroom | 2.58 GiB | 2.62 GiB |
| NVIDIA VRAM use | 6,455 MiB | 6,356 MiB |
| GPU utilization | 97.36% | 97.18% |
| Board power | 138.44 W | 137.64 W |
| Temperature | 63.67 °C | 63.76 °C |
| Gameplay hitch warnings | 1 | 1 |

All seven Build 5 card memory summaries showed no pressure and at least 1,267 MB minimum headroom. Retained/runtime pipeline counts were 6,787–6,797 during the sample, compared with roughly 29,300 in stock. Build 5's one gameplay hitch was 151 ms with 124.7 ms thin wait, 218.1 ms pipeline wait and `making=1`; the timing fields can overlap. Stock's one gameplay hitch was 65.5 ms, mainly associated with Reflex. Startup hitches were recorded separately and excluded from the sample. The routes/scenes were not matched and stock uses PGO, so the roughly 4% FPS difference does not isolate the effect of local changes. Raw captures: [build5-077-baseline.csv](captures/build5-077-baseline.csv) and [build5-077-baseline.log](B:/GTA62/build5-077-baseline.log).

### Build 5 extended warm-cache capture

December 17, 08:18:47–08:23:53 UTC. The five-minute run captured 29 OS/GPU samples and 13,856 game frames averaging 45.66 FPS. Runtime pipeline count grew from 6,814 to 6,836 and then remained at 6,836 for the final four memory summaries. No frame report had dropped work or pipelines being made. There was one 66.9 ms hitch, with 40.1 ms thin wait and zero pipeline wait or pipeline creation. All 16 card-memory summaries had zero VRAM pressure and at least 1,229 MB headroom.

| Metric | Warm-cache average |
|---|---:|
| Resident RAM | 10.05 GiB |
| Private commit | 16.69 GiB |
| Available physical RAM | 10.87 GiB |
| GPU utilization | 98.62% |
| NVIDIA VRAM | 6,228 MiB |

Minute-level FPS rose from 36.34, 42.18, 45.42, 47.59, to 55.75 across the five full minutes, while reported draws per frame fell from about 7,644 to 3,238. The final partial minute reported 58.17 FPS and 2,734 draws per frame. This reflects a materially lighter rendered scene, so the FPS rise cannot be attributed to pipeline warming alone. The reduction in compilation-related hitches is encouraging. Further profiling should focus on deferred list translation and scheduling, with detailed thin traces enabled in a separate run. Raw data: [build5-077-warmup.csv](captures/build5-077-warmup.csv) and [build5-077-warmup.log](B:/GTA62/build5-077-warmup.log).

### Build 5 driving capture

December 17, 08:27:47–08:30:50 UTC, with the user actively driving. The run produced 34 OS/GPU samples and 6,399 frames over 182.60 seconds, averaging 35.04 FPS and 8,317 draws/frame (5,044–10,703). Average resident RAM was 10.60 GiB, private commit 17.35 GiB, available physical RAM 10.11 GiB, system commit headroom 1.35 GiB (minimum 1.00 GiB), and NVIDIA VRAM 6,271 MiB. GPU utilization averaged 98.12%, memory-controller utilization 15.32%, board power 140.30 W and temperature 63.71 °C.

Seven card summaries had zero VRAM pressure and at least 1,290 MB minimum GPU budget headroom. Runtime pipeline count grew from 6,844 to 6,942, with one frame report indicating dropped work or pipelines being made. Two hitch warnings occurred: a 91.3 ms frame with 67.4 ms thin wait, 54.3 ms Reflex and 95.7 ms pipeline wait; a 70.7 ms frame with 1.0 ms thin wait, 15.6 ms Reflex and zero pipeline wait. Both showed `making=0` at the hitch report. Timing fields can overlap. The heavier driving route kept the GPU almost fully occupied while demonstrating that occasional pipeline delays remain even after the earlier warm-cache session. Raw data: [build5-077-driving.csv](captures/build5-077-driving.csv) and [build5-077-driving.log](B:/GTA62/build5-077-driving.log).

After the driving capture the user closed the game. Build 5's installed `card-times.txt` was set to `1` and `thin-trace-ms.txt` to `10`; `ray-tracing.txt` remains `hardware`. The deployed runtime SHA-256 still matches the original Build 5 release. The next launch should enable the detailed queue timestamps and deferred submission traces. Confirm the two override messages and timestamp reports after launch, then collect a comparable driving sample. Set both diagnostic files back to `0` while closed for normal gameplay.

### Build 5 instrumented driving capture

The next launch confirmed `card-times.txt` mode=true at 09:53:12 UTC and `thin-trace-ms.txt` ms=10. The `the card's time by what ran` reports and detailed thin traces both appeared, validating the runtime sidecars. The three-minute capture from 09:55:14–09:58:17 UTC covered 33 OS/GPU samples and 5,926 frames over 183.23 seconds, averaging 32.34 FPS and about 8,400 draws/frame. The worst frame was 50.1 ms and no hitch warnings were issued. Average resident RAM was 10.44 GiB, private commit 17.14 GiB, available RAM 10.52 GiB, NVIDIA VRAM 6,183 MiB, GPU utilization 97.67%, memory-controller utilization 14.15%, board power 134.31 W and temperature 62.94 °C. System commit headroom averaged 1.17 GiB (minimum 0.80 GiB). All seven card summaries had zero pressure; runtime pipeline count rose from 6,944 to 6,953.

Frame-count-weighted GPU and CPU diagnostic values from 36 reports:

| Metric | Average per frame |
|---|---:|
| Graphics queue work | 27.904 ms |
| Between-list queue gaps | 2.905 ms |
| Submission not yet sent (gap subset) | 0.747 ms |
| Submission sent and not begun (gap subset) | 1.190 ms |
| Sent behind copy-queue wait (subset of sent) | 1.000 ms |
| Between lists of the same submission | 0.968 ms |
| Estimated timestamp readbacks (instrumentation) | 0.895 ms |
| DLSS upscale | 1.317 ms |
| RT structure builds | 0.740 ms |
| Title time inside ExecuteCommandLists | 12.654 ms across about eight calls |

The `cardzones::report` implementation explicitly excludes between-list gaps from the graphics queue sum. Graphics work plus gaps is about 30.81 ms, close to the observed 30.92 ms frame interval. The gap categories overlap, as do CPU timings relative to GPU work. Compute-queue timing was zero in these reports; compute shaders can also execute on the graphics queue. Timestamp instrumentation contributes overhead, so the results should be interpreted together with the uninstrumented 35.04 FPS driving sample. Eliminating every measured queue gap would yield only about 35.8 FPS at the measured 27.9 ms graphics work. Reaching 60 FPS requires substantially reducing the actual queue work, too, or moving eligible work to overlap safely.

The descriptor report averaged 15,508 table fills, 11,880 transient tables and 100,334 entries per frame. These counters identify a CPU-side translation workload to investigate alongside actual graphics work. The largest aggregated last-stage shader-program timings were pixel `3b8e20bfbc47af72` (1.023 ms/frame), `19acd330dacc8f32` (0.927), `64ea0f3428db6a24` (0.631), `6539386abadf88c7` (0.536) and `3084ebdc38f9b9ec` (0.505); these are pipeline shader identifiers, not named game effects.

Only one submission exceeded the 10 ms thin trace threshold during the timed capture (10.087 ms, 10.070 ms inline time, no sleep). Before the timed capture a 46.589 ms submission spent 46.569 ms sleeping/waiting, with one incomplete list and nine waits. This aligned with a 65.4 ms hitch having 51.1 ms aggregate thin wait and zero pipeline wait. Thin tracing currently reveals how the submission caller spent the time; additional worker-specific tracing would be needed to diagnose what the delayed worker was doing.

Raw data: [build5-077-trace-driving.csv](captures/build5-077-trace-driving.csv), [build5-077-trace-driving.log](B:/GTA62/build5-077-trace-driving.log).

## Build 6: 0.7.7 Descriptor Test

Build 6 was compiled December 17 at 02:16 Pacific local time, using the same 0.7.7 source checkout and release build configuration as Build 5. Its embedded build ID is `6a4f304a73eb-local-descriptor06`. The locked offline release build succeeded in 4m39s. The SHA-256 verified after deployment. No separate unit-test or gameplay run has yet been performed for Build 6.

New source changes:

- `crates/larp-gpu/src/tablefill.rs`: a per-thread direct-mapped 64-slot cache for layouts with at most 32 entries. Each slot retains the layout address, decoded header, exact original words and decoded indices/classes. Each hit compares the entire header and all source words before appending cached output. Larger and empty layouts use the existing decoder. Replay mode retains its direct decoder and recording path. The cache contains no actual resource descriptors or staged slots, and does not extend resource lifetimes.
- `crates/larp-gpu/src/draw.rs`: transient-table hash now combines the four record words and table entry shape with rotations and one multiply per entry instead of five serial multiplications. Existing exact record and shape comparisons, scope invalidations, lifetime checks and cache eligibility are retained. Both transient-table and decoded-layout cache hit/miss counters appear in the existing card-time descriptor report; transient misses count eligible attempts only.

The changes primarily reduce CPU descriptor preparation cost. A reduction in GPU execution or queue-gap time must be measured. The Build 5 GPU timing baseline identified 27.904 ms graphics queue work, 2.905 ms list gaps and 12.654 ms CPU ExecuteCommandLists per frame. Build 6 initializes with hardware RT, GPU timing enabled (`1`), and thin trace threshold 10 ms for direct measurement against that baseline. Set both timing files to zero for a separate uninstrumented comparison. The new variant uses an independent copy of Build 5's data and cache; all 49 data files matched when staged. A live launcher webview cache was excluded from the copy and will regenerate.

The shared cargo release target now contains Build 6. The installed Build 5 binary is unchanged. For handoff, [build5-077-source.patch](patches/build5-077-source.patch) captures the six Build 5 source changes against commit `6a4f304a73eb96a7ba3504a956ec93f4d6527614`; [build6-descriptor-source.patch](patches/build6-descriptor-source.patch) captures the additional two Build 6 files. The cumulative source checkout is still `B:\GTA62\vodka-audit-077`.

### Build 6 initial system-memory observation

December 17, while the user reported insufficient memory headroom for YouTube, the machine had 31.74 GiB physical RAM, 9.87 GiB physically available, 36.46 GiB committed against a 37.20 GiB Windows commit limit, and only 0.74 GiB commit headroom. The C: pagefile was allocated at 5,587 MiB, with 211 MiB used. Vodka held 17.03 GiB private commit and 10.85 GiB resident. Nine `asus_framework` processes separately held 4.40 GiB private commit while resident in only about 0.06 GiB of RAM. Four of those processes each held approximately 1.04–1.06 GiB private commit. This identifies a background contribution to the system-wide allocation limit in addition to Vodka's own memory usage. No processes or system settings were modified.

The first Build 6 tablefill reports confirmed the new counters. Three examples showed 8,015–10,037 layout-cache hits and 1,115–1,195 misses per frame (roughly 87–90% hit rate). Transient-table exact cache hits were only 236–284 per frame versus 8,899–10,862 eligible misses (about 2–3%). These are preliminary reports from different gameplay scenes, not a full benchmark.

### Build 6 driving retest after Armoury Crate removal

The user uninstalled Armoury Crate. The subsequent system snapshot found zero `asus_framework` processes and 6.42 GiB of available commit headroom, up from 0.74 GiB. System committed memory fell from 36.46 to 31.78 GiB, and the OS commit limit increased from 37.20 to 38.21 GiB during the interval. Vodka remained running, with 16.91 GiB private commit at that snapshot.

The instrumented three-minute retest at 11:22:27–11:25:29 UTC recorded 34 OS/GPU observations and 5,448 frames over 183.20 seconds. Comparison against the instrumented Build 5 driving sample:

| Metric | Build 5 trace | Build 6 trace |
|---|---:|---:|
| FPS | 32.34 | 29.74 |
| Draws/frame | 8,400 | 7,731 |
| Graphics queue work/frame | 27.904 ms | 29.806 ms |
| Queue gaps/frame | 2.905 ms | 3.685 ms |
| ExecuteCommandLists CPU time/frame | 12.654 ms | 14.319 ms |
| RAM resident | 10.44 GiB | 11.33 GiB |
| Vodka private commit | 17.14 GiB | 18.04 GiB |
| System commit headroom | 1.17 GiB | 4.23 GiB |
| NVIDIA VRAM | 6,183 MiB | 6,212 MiB |
| GPU utilization | 97.67% | 96.06% |
| Hitch warnings | 0 | 1 |

Build 6 averaged 10,233 decoded-layout cache hits and 1,241 misses per frame (89.2% hit rate) and 298 exact transient cache hits versus 11,169 eligible misses (2.6%). The single 81.2 ms hitch had 56.7 ms thin wait, 74.6 ms PSO wait and 55.4 ms Reflex time, overlapping. Its detailed thin trace had a 52.115 ms calling-thread submission, 52.093 ms sleeping, 11 waits and two initially incomplete lists. Another submission trace took 10.362 ms, nearly all sleeping. All six card summaries showed zero VRAM pressure and at least 1,318 MB budget headroom.

The retest shows no demonstrated FPS improvement from the descriptor changes. Different scenes, background applications and compiler timings prevent attributing the observed slowdown to Build 6 alone. The low exact transient-cache hit rate suggests investigating its miss path and per-frame allocation behavior before expanding the cache. The next useful comparison is an interleaved, matched driving route for Builds 5 and 6 under the new system memory conditions, with diagnostics disabled for FPS and enabled for separate timing runs. Raw data: [build6-077-post-asus-driving.csv](captures/build6-077-post-asus-driving.csv) and [build6-077-post-asus-driving.log](B:/GTA62/build6-077-post-asus-driving.log).

The user subsequently confirmed Chrome was open for YouTube. At a later snapshot, Chrome held 1.58 GiB private commit and 2.23 GiB resident across 19 processes; Vodka held 17.84 GiB private commit, system commit headroom was 4.36 GiB and physical RAM available was 7.96 GiB. This was a point sample outside the measured driving window. Keep the browser/video workload consistent across future comparisons when practical. The common expensive pixel program identifiers across Builds 5 and 6 include `19acd330dacc8f32`, `64ea0f3428db6a24`, and `6539386abadf88c7`, with Build 6 frame-weighted times of 0.961, 0.903, and 0.678 ms respectively. Their game effects have not been identified. The GPU execution costs remain the primary performance investigation target.

## GPU performance audit and next experiment

See [GPU-PERFORMANCE-AUDIT.md](GPU-PERFORMANCE-AUDIT.md) for the expanded quantitative audit, the matched 13 hot shader containers and offline native/DXIL disassembly, and prioritized next experiments. The key new finding is that auto/eight recording workers explicitly disable title async compute in `apps/larp/src/subrender.rs` even while the host async queue is enabled. The current Build 6 launcher config has `subrenderWorkers=0` and `asyncCompute=true`. The existing five-worker setting preserves the title's native async switch, making it the first A/B experiment before further source changes. No installed runtime, configuration, or game file was changed during this audit.

After the audit the user authorized the five-worker experiment. With the game closed, the Build 6 launcher was closed gracefully and its configuration was changed from `subrenderWorkers=0` (automatic eight-worker mode) to `5`. `asyncCompute=true`, hardware RT, card timing `1`, and thin tracing `10` remain selected. The Build 6 launcher was reopened for the user. Confirm the next runtime's independent compute queue timing, title frame timings, and FPS during matched driving before evaluating the result. Restoring the count to `0` while the game and launcher are closed restores the previous automatic behavior.

The user then requested RT off. Before launching the five-worker test, `ray-tracing.txt` was changed to `off` (the runtime override takes precedence over the launcher's RT selection). Five workers, host async compute and both tracing settings remain enabled. A fair eight-worker comparison needs RT off as well; the earlier hardware-RT-on samples are not directly comparable.

### Five-worker async compute experiment, RT off

The next Build 6 startup confirmed the same local executable, `LARP_ASYNC_COMPUTE=1`, the local RT override `off`, and the empty-TLAS path. The independent compute queue is now active. The timed driving run at 11:43:51–11:46:54 UTC recorded 33 OS/GPU samples and 6,651 frames over 182.53 seconds, averaging 36.44 FPS and 6,986 draws/frame.

| Metric | Eight workers, RT on (prior Build 6) | Five workers, RT off |
|---|---:|---:|
| Average FPS | 29.74 | 36.44 |
| Graphics queue work/frame | 29.806 ms | 22.284 ms |
| Compute queue work/frame | 0.000 ms | 3.436 ms |
| Graphics queue gaps/frame | 3.685 ms | 5.041 ms |
| Title ExecuteCommandLists CPU time/frame | 14.319 ms | 14.394 ms |
| ExecuteCommandLists calls/frame | 8.243 | 29.229 |
| Resident RAM | 11.33 GiB | 10.69 GiB |
| Vodka private commit | 18.04 GiB | 17.09 GiB |
| NVIDIA VRAM | 6,212 MiB | 5,989 MiB |
| System commit headroom | 4.23 GiB | 2.01 GiB |
| Hitch warnings | 1 | 0 |

The five-worker run had a worst interval of 56.4 ms, five individual thin submissions over 10 ms, and zero VRAM pressure. The worst thin submission was 21.955 ms of which 21.843 ms was spent waiting. The compute queue reported 23.968 ms of gaps, including 14.112 ms waiting behind the other queue. Queue work and wait time can overlap between queues, so these values must not be added to each other as frame time. The graphics queue alone is still above the 16.7 ms 60 FPS budget. The improved frame rate cannot be assigned solely to async compute because hardware RT was also disabled and the scenes differed. The next controlled comparison is eight workers with RT off and the same tracing, followed by uninstrumented tests. Raw data: [build6-077-fiveworkers-rt-off.csv](captures/build6-077-fiveworkers-rt-off.csv) and [build6-077-fiveworkers-rt-off.log](B:/GTA62/build6-077-fiveworkers-rt-off.log).

### Eight-worker comparison, RT off

Build 6's launcher was switched to eight explicit workers, retaining RT off, `asyncCompute=true`, and GPU/thin tracing. The subsequent startup again logged eight workers and the title's async compute disabled, confirming the distinct title/host configuration. The driving capture at 11:50:54–11:53:56 UTC contained 34 OS/GPU samples and 6,623 frames over 182.54 seconds.

| Metric | Five workers | Eight workers |
|---|---:|---:|
| FPS | 36.44 | 36.28 |
| Average draws/frame | 6,986 | 5,800 |
| Graphics queue work/frame | 22.284 ms | 24.802 ms |
| Compute queue work/frame | 3.436 ms | 0.000 ms |
| Graphics queue gaps/frame | 5.041 ms | 2.614 ms |
| Title ExecuteCommandLists CPU time/frame | 14.394 ms | 12.621 ms |
| Calls/frame | 29.229 | 8.784 |
| Resident RAM | 10.69 GiB | 10.27 GiB |
| Private commit | 17.09 GiB | 16.78 GiB |
| NVIDIA VRAM | 5,989 MiB | 6,021 MiB |
| System commit headroom | 2.01 GiB | 2.39 GiB |
| Worst interval | 56.4 ms | 88.2 ms |
| Hitch warnings | 0 | 1 |

The eight-worker run had no submission traces over 10 ms and no VRAM pressure, and its single hitch had 9.4 ms thin wait and zero pipeline wait. In comparable 6,000–6,999 draw-count buckets, five workers averaged 26.48 ms frame time versus 28.12 ms for eight; at 7,000–7,999 draws the figures were 28.15 and 28.56 ms. The routes were not controlled, but these results favor five workers for heavier scenes despite higher submission-call count and graphics queue gaps. The next useful experiment is an uninstrumented five/eight comparison with RT off, followed by investigating the extra queue gaps and cross-queue dependencies in the five-worker mode. Raw data: [build6-077-eightworkers-rt-off.csv](captures/build6-077-eightworkers-rt-off.csv) and [build6-077-eightworkers-rt-off.log](B:/GTA62/build6-077-eightworkers-rt-off.log).

## Build 7: 0.7.7 Sync Test

Build 7 was compiled December 17 at 04:15 Pacific time and deployed as `B:\Games\Grand Theft Auto VI\vodkaOSS\Vodka-077-Sync-Test`. Embedded build ID `6a4f304a73eb-local-sync07`. The locked offline optimized release succeeded in 4m37s and the deployed executable hash was verified. No separate unit-test or gameplay run has yet been performed. Build 6's 49 data files matched the independent snapshot by hash.

- `crates/larp-gpu/src/host.rs`: graphics submission dependency handling now waits for the single maximum of its shared and untracked-resource dependencies on the same compute fence. This is equivalent to the previous order of two waits, because there is no intervening graphics work, and removes an unnecessary earlier wait whenever both values are nonzero and the untracked dependency is greater. Existing resource hazard checks and the compute-side logic remain in use.
- `crates/larp-gpu/src/cardzones.rs`: wait reasons are packed atomically with the existing queue wait flags and transferred into `Sending`. The diagnostic report now groups sent-to-start gaps by the complete mask of their cross-queue dependency reasons. A tagged gap can include other waits and driver overhead, so it is an association rather than a direct measurement of fence block duration. The additional `GPU work by category` output gives complete per-queue draw, compute, layer, and other execution totals before top-40 truncation.

Initial settings are five recording workers, async compute enabled, RT off, GPU timing enabled and 10 ms thin tracing. These match the five-worker Build 6 run. Further diagnostic work should use the new category and dependency reports to distinguish unavoidable title waits from layer-generated synchronization. No synchronization dependencies were removed. The shared cargo target now contains Build 7; installed Build 6 is unchanged. Cumulative source patch: [build7-077-source.patch](patches/build7-077-source.patch).

### Build 7 driving capture

At 12:25:52–12:28:55 UTC the active Build 7 recorded 34 OS/GPU samples and 6,930 frames over 182.67 seconds. Average FPS was 37.94, with 5,433 draws/frame, zero hitch warnings, and a worst interval of 47.8 ms. Average graphics queue work was 21.602 ms, compute queue work 2.811 ms, graphics queue gaps 4.638 ms, and CPU ExecuteCommandLists time 14.629 ms. All eight memory summaries had zero VRAM pressure. Average resident memory was 11.54 GiB, private commit 17.99 GiB, NVIDIA VRAM 5,998 MiB, and system commit headroom only 0.918 GiB (minimum 0.735 GiB). The earlier system snapshot showed Windows' automatically managed pagefile had shrunk to about 3.3 GB; no pagefile change was made.

Complete frame-weighted GPU timing categories now available:

| Work category | Graphics queue | Compute queue |
|---|---:|---:|
| Draws | 10.800 ms | 0.000 ms |
| Compute | 8.205 ms | 2.514 ms |
| Layer | 2.414 ms | 0.293 ms |
| Other | 0.182 ms | 0.003 ms |

The compute queue's sent-to-start gaps tagged exclusively with title fence waits averaged 15.401 ms across 6,628 reported frames; layer-send and shared-resource tagged gaps were 0.975 and 0.958 ms. The graphics queue's untracked-resource and title-fence tagged gaps averaged 0.577 and 0.552 ms. These are associated queue gaps, not isolated fence durations, and work on the other queue can overlap them. The predominant limitation on async compute availability appears tied to title fence dependencies. Nine thin submissions exceeded 10 ms, with nearly all their elapsed time spent waiting. The longest such wait was 25.356 ms, with two incomplete lists and six waits.

The user confirmed the Build 7 capture used the same driving conditions as the earlier run. Build 7 averaged 37.94 FPS versus Build 6's five-worker 36.44 FPS (+4.1%), and its worst frame improved from 56.4 to 47.8 ms. Its observed draw counts were lower despite the user's matched driving conditions, including reports below 2,000 draws per frame. In the 6,000–6,999 draw bucket Build 7 averaged 31.30 ms/frame vs Build 6's 26.48 ms; at 7,000–7,999 the figures were 30.59 and 28.15 ms. The route-level result is encouraging, while the different observed workloads and memory conditions prevent isolating the contribution of wait coalescing from a single run. Raw data: [build7-077-driving.csv](captures/build7-077-driving.csv) and [build7-077-driving.log](B:/GTA62/build7-077-driving.log).

## Build 8: 0.7.7 Compute Test

Compiled December 17 at 04:42 Pacific time, build ID `6a4f304a73eb-local-compute08`. The locked offline release build succeeded in 4m36s. The deployed runtime SHA-256 and all 49 copied data files were verified. No gameplay run has yet been completed. Initial settings retain five workers, host async compute enabled, RT off, card timing `1` and thin trace `10`.

Build 7's graphics compute timing identified several `Gather_Classified` shaders (`5d31643ffcd84085`, `e5008781a83e9e6d`, and `26cf79a814c4a7c8`) as recurring expensive programs. The title queue kind determines which D3D12 command-list type and allocator Vodka uses, and direct lists may combine compute, graphics-only states, copies and barriers. Migrating them requires a separate dependency and command eligibility analysis. Build 8 preserves the queue assignment and targets compute shader execution through a narrow, reversible optimizer-profile experiment.

Ten existing optimization profiles were compared offline over six selected compute shader containers. For the three Gather programs the existing Standard profile produced smaller emitted DXIL IR than their original profiles, with approximate static instruction counts of 5,290 → 4,777; 4,681 → 4,199; and 3,898 → 3,660. The smaller code does not itself prove lower GPU time or driver register pressure. All three individually selected candidate profiles passed Microsoft DXIL validation.

Source changes:

- `crates/larp-shader/src/emit/by_hash.rs`: local `shader-profiles.txt` is read beside the executable when no explicit `LARP_SHADER_PROFILES` environment value is supplied. The exact file bytes are hashed into the existing effective translator settings digest, causing a distinct cache key and preventing stale translated shader reuse. An empty/no-rules local file restores default profile policy. An offline run of the staged Build 8 runtime confirmed the three overrides and produced byte-for-byte identical DXIL to the independently validated candidates. The deployed file selects `standard` only for the three Gather programs.
- `crates/larp-gpu/src/cardzones.rs`: separate top-30 compute shader timing report for each GPU queue, and per-queue counts/time of compute-marked lists that contain no draw mark versus mixed draw/compute lists. It includes time by recorded title scope where available. A no-draw-mark list may still contain graphics-only barriers, copies or other commands; the diagnostic does not establish safe migration eligibility.

The first launch with the local shader profile file may trigger shader/pipeline preparation because the profile settings change the cache key. The stock 0.7.7 cache was copied and can still be reused where valid. Raw offline profile comparison and validation reports are under [gpu-audit-graphics-compute](B:/GTA62/gpu-audit-graphics-compute), including [profile-sweep.json](shader-analysis/graphics-compute-profile-sweep.json) and [actual sidecar validation](shader-analysis/build8-validation.txt). The installed Build 7 binary remains unchanged. Cumulative source patch: [build8-077-source.patch](patches/build8-077-source.patch).

### Build 8 first driving capture

The user reported low memory headroom following launch. The starting snapshot showed 8.57 GiB physical available, 33.27 GiB committed against a 35.01 GiB commit limit, and 1.74 GiB commit headroom. The automatically managed pagefile was still 3,342 MiB. Build 8 had finished shader preparation; its startup pipeline queue drained with 4,412 retained preloads and approximately 766.5 MB of translated DXIL shed after warmup.

The three-minute driving sample at 12:59:04–13:02:06 UTC covered 34 OS/GPU observations and 6,918 frames over 182.39 seconds, averaging 37.93 FPS and 5,799 draws/frame. The same-duration Build 7 sample averaged 37.94 FPS and 5,433 draws/frame. Build 8's graphics queue work was 22.327 ms, including 12.438 ms draw work, 7.557 ms compute work, 2.147 ms layer work and 0.186 ms other work. The independent compute queue measured 3.156 ms. Graphics queue gaps averaged 3.919 ms, down from Build 7's 4.638 ms; CPU ExecuteCommandLists time was 11.747 ms versus 14.629 ms. One 82.2 ms hitch had 55.2 ms GPU wait, 7.1 ms thin wait and zero pipeline wait. No submissions exceeded the 10 ms detailed thin trace threshold. The card summary reported no VRAM pressure.

The new list composition diagnostic measured 3.605 ms of compute work in 25.41 graphics lists/frame with no draw marks, and 3.953 ms of compute work in 35.74 mixed lists/frame. These are candidate groups but do not prove compute-only D3D12 eligibility. All measured compute scopes were unscoped. None of the three experimental shader hashes appeared in the graphics queue's top-30 compute program timing reports during this capture; they may have run below the reporting threshold or not run on this route. Their runtime speedup cannot be established from this sample. The dominant graphics-queue program timings were different hashes, including `915ed81ea580a276` (0.359 ms/frame) and `8bbcbda6008eaa37` (0.223 ms/frame).

Average Vodka resident RAM was 11.13 GiB and private commit 17.54 GiB, versus Build 7's 11.54 and 17.99 GiB. System commit headroom averaged 2.38 GiB (minimum 2.01 GiB), physical RAM available 8.71 GiB and NVIDIA VRAM 5,937 MiB. No pagefile setting was changed. Raw captures: [build8-077-driving.csv](captures/build8-077-driving.csv) and [build8-077-driving.log](B:/GTA62/build8-077-driving.log).

After this capture the user explicitly authorized a system pagefile increase. With the game closed, administrator elevation was used to configure `C:\pagefile.sys` with a 16,384 MiB initial size and 32,768 MiB maximum, disabling automatic pagefile sizing. The configured values were verified, but the live allocation remained 3,342 MiB and the current commit limit 35.01 GiB. A Windows restart is required to activate the larger allocation; no restart was performed by Codex. Verify the active allocation and commit limit after reboot before further benchmarking.

## Build 9: 0.7.7 Aggressive Test

Built December 18, 2026 Pacific time from the cumulative 0.7.7 checkout, build ID `6a4f304a73eb-local-aggressive09`. The locked offline release build succeeded in 5m40s. The deployed runtime hash matches the staging runtime and all 49 copied data files match Build 8. Launcher paths were verified after moving the build. Graphics settings remain five workers, async compute enabled, RT off, card times `1` and thin trace `10`; no texture, mip or streaming quality changes were introduced.

The active pagefile allocation is now 16,384 MiB (`C:\pagefile.sys`), verified December 18 after Windows restarted. Configured maximum is 32,768 MiB. This expands commit capacity but does not reduce the title's memory allocation or directly improve frame times.

Build 8's driving trace showed substantial graphics-queue compute and graphics work (7.557 ms and 12.438 ms respectively). A broader offline translation sweep covered 36 hot containers and found a fourth Standard-profile candidate, `8bbcbda6008eaa37`, previously measured at 0.223 ms/frame. Approximate static IR count decreased from 4,610 to 4,128 with the same raw-load count. Static counts are only a screening metric.

Source changes relative to Build 8:

- `apps/larp/src/main.rs` reads `performance-experiments.txt` next to the runtime before worker startup for `run`, `prepare-shaders` and `translate`. It accepts only the seven allowed experimental flags, each with a value of 0 or 1. Explicit environment values take precedence.
- `crates/larp-shader/src/lib.rs` includes the new aggressive-material-gating switch in the effective cache settings digest.
- `crates/larp-shader/src/emit/bitcode/opt/guarded.rs` adds an opt-in gating budget. The default uniform gate thresholds (cost 16, 10 instructions), dynamic gates (24 cost, 18 instructions, 3 memory operations), select group 16, scan 192, gate limit 16 and 2,048-block limit are unchanged without the flag. Experimental thresholds are 12/8, 18/12/2, 24, 512, 64 and 4,096 respectively. Existing checks for side effects, derivatives, barriers, ownership and wave semantics remain in place. The intended improvement comes from skipping eligible private work when runtime conditions permit it.
- The sidecar enables `LARP_LIGHTING_GATES`, `LARP_WAVE_FAST_SKIP`, `LARP_LOOP_LIGHTING_GATES`, `LARP_PIXEL_WAVE_SKIP`, `LARP_AGGRESSIVE_MATERIAL_GATES`, `LARP_LIGHTING_SPLIT` and `LARP_P11_SPLIT` (all `=1`). The last two activate upstream experimental scheduling paths where applicable. Their applicability to the selected worker count and their effects on reflection/lighting correctness must be verified in the runtime trace.
- `shader-profiles.txt` retains the three earlier Standard profile entries and adds `8bbcbda6008eaa37=standard`. Removing the performance sidecar restores default environment switch policy. Removing the new profile line restores Build 8's profile selection.

The actual staged Build 9 executable translated and passed Microsoft DXIL validation for 39/39 captured containers: 22 vertex/pixel, 15 compute and 2 mesh. It logged all seven switch activations and four specific profile rules. 22 of 39 emitted DXIL blobs differed from the previous default configurations. Validation establishes DXIL acceptance, not rendering equivalence or performance. Shader/pipeline preparation may occur on first launch because the effective settings change the cache key. Gameplay performance is pending; compare the same driving route against Build 8 while capturing GPU queue timings, memory use and commit headroom.

- [Cumulative source patch](patches/build9-077-source.patch)
- [Actual staged runtime validation](shader-analysis/build9-validation.txt)
- [Changed DXIL blobs](B:/GTA62/gpu-audit-batch/build9-validation/changed.json)
- [Offline shader profile sweep](shader-analysis/batch-profile-sweep.json)
- [Build 9 launcher](<B:/GTA62/vodka-variant-archive/Vodka-077-Aggressive-Test/vodka-launcher.exe>)

### Build 9 driving capture

December 18, 11:28:12–11:31:17 UTC. 33 system samples and 6,265 frames over 182.44 seconds. Build 9 averaged 34.34 FPS versus Build 8's 37.93 FPS, but the title recorded approximately 7,310 versus 5,799 draws/frame. The workload is therefore substantially different and the aggregate regression cannot be isolated to the new flags. Live startup confirmed all seven experimental switches and four profile rules loaded.

| Metric | Build 8 | Build 9 |
|---|---:|---:|
| FPS | 37.93 | 34.34 |
| Graphics queue time (ms/frame) | 22.327 | 24.476 |
| Graphics draw work (ms/frame) | 12.438 | 13.251 |
| Graphics compute work (ms/frame) | 7.557 | 8.556 |
| Independent compute queue (ms/frame) | 3.156 | 3.651 |
| CPU ExecuteCommandLists (ms/frame) | 11.747 | 14.648 |
| Graphics gaps (ms/frame) | 3.919 | 4.516 |
| Vodka resident RAM (GiB) | 11.13 | 11.84 |
| Vodka private commit (GiB) | 17.54 | 18.21 |
| Physical available RAM (GiB) | 8.71 | 6.49 |
| System commit headroom (GiB) | 2.38 | 13.68 |
| NVIDIA VRAM (MiB) | 5,937 | 6,045 |
| GPU utilization (%) | 97.94 | 97.82 |

The fourth targeted shader `8bbcbda6008eaa37` appeared in only 4 of 36 graphics top-30 timing reports, versus 29 of 36 for Build 8. This does not establish a runtime speedup without matched workloads. RAM and VRAM use increased in this sample, while commit headroom improved after the previously authorized pagefile change. No demonstrated aggregate performance win from Build 9 yet.

Raw captures: [CSV](captures/build9-077-driving-retest.csv) and [log](B:/GTA62/build9-077-driving-retest.log).

## Build 10: 0.7.7 Submission Test

Built December 18, 2026 Pacific time in 4m25s using the locked offline release build. ID `6a4f304a73eb-local-submission10`. Runtime hash, launcher paths, and all 49 latest data file copies from Build 9 were verified. Cache and three shader profile rules were copied from Build 8, and launch settings were copied from Build 9. RT is off, five subrender workers, async compute on, card times 1, thin trace 10. The original texture/mip/streaming settings are unchanged.

### Investigation of Build 9 draw count increase

The user drove in the same conditions as the prior test and reported that the extra draws were unexpected. The average draw count rose from 5,799 to 7,310 per frame, while approximate draw rate rose from 215,873 to 246,579 per second, around 14%. Build 9 reported 34.34 FPS. The launcher launch settings were identical across Build 8 and Build 9. The GPU top-40 reports show differences in the actual shader-pair timing/stretch distribution, for example `mesh adc5c689b0552cc2 + pixel 64ea0f3428db6a24` increased from approximately 12.76 to 19.55 stretches/frame. Compute shader `87df99711607dd60` appeared prominently in Build 9 at roughly 0.755 ms/frame, while it was absent from Build 8's top-40 GPU time lines. These are truncated timing report counts; absence from them does not prove a program never ran.

Inspection of `apps/larp/src/subrender.rs` confirms that the upstream split hooks require an installed exec hook, known title TLS index, nonzero run-phases detour and a verified/free-phase detour. Build 9's sidecar requested the switches but the log contains no split installation message, and its periodic phase 11 state was explicitly false. Neither split was shown active. Submit-as-prepared reported zero split calls in both driving traces. The title's ExecuteCommandLists call counts and graphics list timing stretches were similar, but CPU ExecuteCommandLists time increased from 11.747 to 14.648 ms/frame. There is presently insufficient evidence to attribute more draw calls to duplicate submissions. The list detach logic intentionally preserves slots named twice in one submission, and repeated recordings use a repeat placeholder for synchronization. Suppressing those calls would risk changing title semantics.

### Source changes and experiment

- `apps/larp/src/main.rs` adds `LARP_SUBMIT_AHEAD` and `LARP_SUBMISSION_AUDIT` to the executable-local performance sidecar allowlist. Build 10 enables both and omits all Build 9 gating and phase split flags. The new shader sidecar retains only Build 8's three Standard profiles.
- `crates/larp-gpu/src/submitahead.rs` uses the existing upstream opt-in ordered submission worker. The title thread detaches host lists and their owned resources, and the worker prepares/sends the queue calls and subsequent queued fences. Existing drain points retain ordering at present, release and blocking waits. The upstream worker's maximum pending call count is reduced from 64 to 16 to limit the amount of queued retained command-list memory; the startup log includes the cap. Its detailed per-frame timing already covers enqueue latency, running time, title-side detach time, drains and backpressure. If late submission is disabled, the upstream implementation reports and disables the worker.
- `crates/larp-gpu/src/queue.rs` adds opt-in 120-present submission audit reports: title and translated list slots, repeated pointers within each submitted array, counts recorded/translated and run on the host, detached/repeated recordings, repeated recordings which had work, marked host parts, and previously sent host parts. Counters observe repeats without removing any legal command calls. Work can straddle the reporting boundary, so individual intervals should be interpreted as diagnostics and aggregated over the driving run.
- `crates/larp-gpu/src/list.rs` counts repetition at the detach/mark-sent paths. `crates/larp-gpu/src/framewaits.rs` accepts a batched draw count, replacing a clock sample and shared atomic increment for every draw in an already-aggregated recording chunk with one sample and increment by the count. This reduces CPU time spent on active trace bookkeeping while preserving the chunk's count.
- `apps/larp/src/subrender.rs` reports which required conditions are missing when an enabled phase split cannot be installed.

The actual Build 10 executable validated all 39 captured shader containers. Its outputs were byte-for-byte identical to all 36 previous default DXIL blobs and the three previously selected Build 8 profile blobs. The new switches and three specific profile rules were confirmed loaded via CLI. In-game queue-worker activation, correctness and FPS still require gameplay verification. The worker can be disabled with `LARP_SUBMIT_AHEAD=0` in the local `performance-experiments.txt`, while retaining the submission audit for comparisons. Compare the same driving route and watch CPU ExecuteCommandLists time, graphics queue gaps, the new worker's present-drain time, late runs, and system memory headroom. If the repeat counts are nonzero, distinguish title-named repetitions from additional translated/repeated host parts before modifying submission behavior.

- [Cumulative source patch](patches/build10-077-source.patch)
- [Actual staged runtime shader validation](shader-analysis/build10-validation.txt)
- [Build 10 launcher](<B:/GTA62/vodka-variant-archive/Vodka-077-Submission-Test/vodka-launcher.exe>)

### Build 10 driving capture

December 18, 12:27:08–12:30:14 UTC. 34 system samples and 6,618 frames over 187.69 seconds, 35.26 FPS. The runtime confirmed submit-ahead worker activation and periodic submission audit.

| Metric | Build 8 | Build 9 | Build 10 |
|---|---:|---:|---:|
| FPS | 37.93 | 34.34 | 35.26 |
| Host draws/frame | 5,799 | 7,310 | 7,415 |
| Graphics queue (ms/frame) | 22.327 | 24.476 | 23.639 |
| Graphics draws (ms/frame) | 12.438 | 13.251 | 13.280 |
| Graphics compute (ms/frame) | 7.557 | 8.556 | 7.926 |
| Independent compute queue (ms/frame) | 3.156 | 3.651 | 2.829 |
| CPU ExecuteCommandLists (ms/frame) | 11.747 | 14.648 | 10.022 |
| Graphics gaps (ms/frame) | 3.919 | 4.516 | 4.611 |
| Vodka resident RAM (GiB) | 11.13 | 11.84 | 9.15 |
| Vodka private commit (GiB) | 17.54 | 18.21 | 17.93 |
| Available physical RAM (GiB) | 8.71 | 6.49 | 8.65 |
| System commit headroom (GiB) | 2.38 | 13.68 | 13.94 |
| VRAM (MiB) | 5,937 | 6,045 | 5,999 |
| Average GPU load (%) | 97.94 | 97.82 | 95.62 |

Build 10 reduced CPU ExecuteCommandLists time by 31.6% compared with Build 9, with 2.7% higher FPS at approximately 1.4% more host draws/frame. Resident RAM fell 2.70 GiB and system physical available RAM rose 2.17 GiB; private commit fell only 0.28 GiB, so the resident-memory improvement should not be interpreted as elimination of 2.7 GiB allocated memory. Graphics gaps remained comparable to Build 9.

55 complete 120-present audit intervals (6,600 title presents) contained 132,499 title submission calls and 1,357,767 title list slots, exactly the same number of translated list slots, zero duplicate slots in either list array, and zero previously sent host parts across 1,531,272 marked parts. There were 6,600 repeated detached recordings with earlier work (one per present). The existing repeat path creates a placeholder and repeats syncs when a recording has already been taken. Repetition alone does not establish redundant GPU rendering. The audit counted 55,681,998 translated draw operations and 48,862,812 host draws (8,437 and 7,403 per present). Counts measure the two stages' differing operations and can straddle reporting boundaries.

The upstream submit-ahead telemetry has a reporting-window mismatch: its formatted denominator totals 1,330 frames across 37 five-second output windows, while the adjacent present timing reports total 6,618 frames. Recovering the totals from the printed denominator and normalizing against the actual present count gives approximately 20.08 title submissions and 205.72 title lists/present, corroborated by the independent audit. Corrected approximate timing per present is 0.96 ms taking lists, 0.65 ms waiting at present, 0.03 ms waiting for queue room and 6.10 ms on the worker (summed worker time, potentially overlapping title work). 147 worker runs exceeded 8 ms enqueue delay, peaking at 23.95 ms. Pending queue cap reached 16; average of the per-window enqueue-delay means was 0.68 ms. The reporting denominator needs correction before taking the worker's printed per-frame values literally.

Raw captures: [CSV](captures/build10-077-driving.csv) and [log](B:/GTA62/build10-077-driving.log).

## Build 11: 0.7.7 Queue Test

Compiled December 18, 2026 Pacific time in 4m34s. ID `6a4f304a73eb-local-queue11`. All 49 latest data file copies match Build 10, and the deployed hash and launcher paths were verified. The runtime sidecar retains `LARP_SUBMIT_AHEAD=1` and `LARP_SUBMISSION_AUDIT=1`, adding `LARP_COMPUTE_MIGRATION_AUDIT=1`. All 39 test shaders validated with byte-for-byte output matching Build 10. Existing quality settings remain identical.

Build 10's graphics queue had 7.926 ms/frame of compute work, including 3.690 ms in lists without draw marks and 4.236 ms in mixed lists. Independent compute queue time was 2.829 ms, and GPU compute waits attributed to title fences were 16.761 ms/frame. Graphics gaps were 4.611 ms, including 1.870 ms not yet sent, 1.813 ms sent but not begun, and 1.001 ms behind copy queue dependencies (these categories overlap).

The native D3D12 list type is determined at allocation, and the true compute queue cannot execute an already-recorded direct list. Existing `Host::compute_lists` combines title fence waits, setup, layer sends and observed resource dependencies; these waits cannot be removed based on duration alone. A safe migration needs earlier classification/re-recording, compatible barriers and correct dependencies.

Source changes:

- `crates/larp-gpu/src/host.rs`: `Host::order` now records a monotonically known-completed value (bounded by the signalled fence value and at least the requested value) when the fence query already proves a dependency complete, so repeated smaller dependencies avoid redundant CPU fence queries. Existing actual GPU wait conditions and dependency reasons remain intact. Added `HostList::migration_blockers` to classify observed metadata involving graphics write states, layout transitions, named textures, readback/value writes, deferred CPU steps, and setup synchronization/RT uses.
- `crates/larp-gpu/src/cardzones.rs`: associates the new migration categories with actual compute timing in non-draw graphics lists. Reports categories as overlapping, including a bucket for lists where none of the measured conditions were observed. The audit examines retained host metadata at landing (some transient deferred readback data may have been consumed). It does not establish that a list is legal or independent on the compute queue, and it does not reroute native lists.
- `crates/larp-gpu/src/submitahead.rs` and the host frame reporter: collect frame counts across the entire worker telemetry reporting interval, correcting Build 10's reported denominator. `apps/larp/src/main.rs` permits the new audit flag in the local sidecar.

Gameplay timing and migration classification remain pending; use the results to identify recording groups suitable for a subsequent compute allocator and dependency experiment.

- [Cumulative source patch](patches/build11-077-source.patch)
- [Actual staged runtime validation](shader-analysis/build11-validation.txt)
- [Build 11 launcher](<B:/GTA62/vodka-variant-archive/Vodka-077-Queue-Test/vodka-launcher.exe>)

### Build 11 driving capture

December 18, 12:54:34–12:57:34 UTC. 33 system samples and 6,052 frames over 182.76 seconds, 33.11 FPS. The corrected submit-ahead timing denominator totals exactly 6,052 frames. The migration audit ran over all 6,052 frames. 

| Metric | Build 10 | Build 11 |
|---|---:|---:|
| FPS | 35.26 | 33.11 |
| Host draws/frame | 7,415 | 7,972 |
| Graphics queue (ms/frame) | 23.639 | 24.719 |
| Graphics compute (ms/frame) | 7.926 | 8.437 |
| Independent compute queue (ms/frame) | 2.829 | 3.646 |
| CPU ExecuteCommandLists (ms/frame) | 10.022 | 12.540 |
| Graphics gaps (ms/frame) | 4.611 | 5.352 |
| Resident RAM (GiB) | 9.146 | 11.715 |
| Private commit (GiB) | 17.930 | 18.141 |
| Available physical RAM (GiB) | 8.652 | 6.395 |
| Commit headroom (GiB) | 13.943 | 13.517 |
| VRAM (MiB) | 5,999 | 6,016 |

No aggregate speedup was demonstrated. Build 11 recorded approximately 7.5% more host draws/frame and 2.57 GiB more resident RAM. Private commit rose 0.21 GiB. The submission audit reported zero title and translated duplicate slots across 1,252,959 title slots and zero previously sent host parts across 1,419,136 marked parts, with one repeated detached recording per title present. The corrected worker measures 1.118 ms taking lists, 0.946 ms waiting at present, 0.058 ms waiting for queue room, and 7.812 ms running the submitted work per present. 164 runs exceeded 8 ms enqueue delay.

The 25.765 no-draw graphics lists per frame carried 3.917 ms of compute time. Their migration classification was:

| Observed condition | Lists/frame | Compute ms/frame |
|---|---:|---:|
| Graphics write state | 1.192 | 0.019 |
| Layout transitions | 21.394 | 3.382 |
| Named textures | 21.758 | 3.388 |
| Readback/value writes | 14.501 | 3.074 |
| Deferred CPU work | 13.316 | 3.502 |
| Setup sync/RT | 2.191 | 0.698 |
| None of these observed | 2.008 | 0.015 |

Categories overlap. The apparently uncomplicated group represents only 0.015 ms/frame, with no guarantee of queue eligibility. Most of the potential compute overlap requires resource-state translation and ordering of deferred upload/readback/value work. A simple command-list reroute is unlikely to make meaningful progress; these translation dependencies need to be handled explicitly. Build 10 remains a better measured baseline.

Raw captures: [CSV](captures/build11-077-driving.csv) and [log](B:/GTA62/build11-077-driving.log).

## Build 12: 0.7.7 Deep Test

Compiled December 18, 2026 Pacific time in 5m23s, ID `6a4f304a73eb-local-deep12`. The installed runtime hash and launcher paths were verified. All 49 current data files were copied from Build 11 and verified; independent cache copied from Build 10. The runtime preserves five workers, async compute, RT off, texture/mip/streaming quality, and Build 10's submit-ahead worker and submission audit. Build 11's migration audit is disabled in the sidecar and its completed-fence cache experiment was reverted. Its corrected submit-ahead report denominator is retained.

### Four changes

1. **RAM allocation and retention.** `crates/larp-gpu/src/heaps.rs` adds `LARP_LEAN_RETENTION` policy that begins earlier trimming of reclaimable pager/upload backing when the lower of physical or commit headroom falls below 9 GiB, remaining active until 11 GiB recovery. Critical active-allocation pressure thresholds are unchanged. The existing upload reserve policy keeps at most the newest spare under pressure, subject to shared video memory checks. `crates/larp-gpu/src/list.rs` changes the idle host-list ceiling under this flag from 1,024 to 768 and the scratch-retention budget from 256 to 128 MiB. Live recording and flight ownership checks remain. The intention is to release idle backing earlier; actual memory savings and potential reallocation cost require gameplay testing.
2. **Resource transfers.** `crates/larp-gpu/src/host.rs` adds `LARP_CARD_COPY_COALESCE`, merging only consecutive planned `CardCopy` operations whose source and destination resource identities match and whose source and destination byte ranges are both adjacent, with checked arithmetic. It packs the existing vector in place and retains the order and native resource-state/flight dependency logic. `card copy coalescing` trace lines report the number of copy commands avoided. This targets command count; it does not promise fewer transferred bytes.
3. **Descriptor translation.** `crates/larp-gpu/src/tablefill.rs` adds `LARP_DESCRIPTOR_CONTENT_CACHE`. The layout decoder uses a content-derived index (layout shape and endpoint words) with 128 memo slots, comparing the complete header and original words before reusing a decoded layout even when the title allocated the layout at another address. The default address-indexed 64-slot behavior is available with flag off. This shares decoded layout work across compatible lists recorded on a thread without sharing native descriptor slots. `crates/larp-gpu/src/draw.rs` also expands the exact transient table cache's eligible layout size from 32 to 48 decoded entries, retaining its 256-slot bound, two-way cache, list/part/live/heap scope, movement/publication stamps and complete entry/record validation. Native per-list descriptor lifetimes and owed per-use read work remain enforced.
4. **Shader translation.** Extracted eight active graphics-queue compute shader containers from Build 10's local `created-shaders.bin` by length-prefixed BLAKE3 matching and swept 20 existing profiles plus default (168 translation/profile cases). Three recurring compute programs showed materially reduced static DXIL under Standard and retain the same number of texture sample calls. Added exactly those three rules to `shader-profiles.txt`; the three Build 8 rules remain. This is a measured per-program compiler-policy experiment rather than a global heuristic change. The console-to-host wave execution mode is unchanged, and actual register pressure and GPU cycles are not measured by static DXIL counts.

| Compute hash | Static IR default → Standard | Raw-buffer loads | Handle creation callsites | Sample callsites |
|---|---:|---:|---:|---:|
| `87df99711607dd60` | 5,217 → 4,704 | 36 → 35 | 76 → 67 | 40 → 40 |
| `be6ce5d849d51127` | 46,798 → 43,734 | 77 → 69 | 160 → 80 | 420 → 420 |
| `776d835da5ffa646` | 4,610 → 4,128 | 31 → 31 | 72 → 64 | 39 → 39 |

The actual staged Build 12 executable passed Microsoft DXIL validation on 44/44 captured containers (22 vertex/pixel, 20 compute and two mesh). All 44 blobs match the expected prior baseline or individually screened profile bytes. All five runtime sidecar switches and six specific profile rules loaded in the CLI. Runtime changes in memory, copies, descriptors and GPU frame times are pending gameplay verification. New shader keys may require preparation. Set any of the three new runtime flags to `0` before launch to disable that experiment; remove the last three `shader-profiles.txt` lines to restore Build 10 shader policy. About 9.3 GiB free remained on B: after installation. Retain the independent existing variants; future staging may require a different cache copy strategy or explicit space management.

- [Cumulative source patch](patches/build12-077-source.patch)
- [Profile sweep](shader-analysis/build12-profiles.json)
- [Actual runtime validation](shader-analysis/build12-validation.txt)
- [Build 12 launcher](<B:/Games/Grand Theft Auto VI/vodkaOSS/Vodka-077-Deep-Test/vodka-launcher.exe>)


## Variant archive (December 18, 2026)

At the user's request, only Build 12 and the stock 0.7.7 portable install remain as active installed variants in `B:\Games\Grand Theft Auto VI\vodkaOSS`. Stock still uses folder name `VODKA-Portable-0.7.5` and its verified runtime ID is `6a4f304a73eb-20261217013752`. The separate historical release downloads and source directory remain there as development material.

The eleven older custom folders were moved to `B:\GTA62\vodka-variant-archive`. Runtime hashes and save/data file counts were verified for every archived folder. Only the retired variants' regenerable `cache` and `webview` directories were deleted, recovering approximately 153 GiB net measured free space, from 304.16 to 457.13 GiB. To restore an archived variant, move its named directory back to its original path listed in [manifest.csv](B:/GTA62/vodka-variant-archive/manifest.csv). Its original launcher settings then refer to the correct location, and shader/cache preparation may be required. Keep copies of any newer saves before choosing an older variant. The source checkouts, cumulative patches and benchmark data remain in B:\GTA62.

### Build 12 driving capture

December 18, 13:49:11–13:52:16 UTC, after the retired caches were deleted. 34 system samples, 6,076 frames over 182.78 seconds, 33.24 FPS. All five runtime sidecar flags and six shader rules were confirmed active.

| Metric | Build 10 | Build 11 | Build 12 |
|---|---:|---:|---:|
| FPS | 35.26 | 33.11 | 33.24 |
| Host draws/frame | 7,415 | 7,972 | 8,309 |
| Graphics queue (ms/frame) | 23.639 | 24.719 | 24.832 |
| Graphics compute (ms/frame) | 7.926 | 8.437 | 8.457 |
| Independent compute queue (ms/frame) | 2.829 | 3.646 | 3.168 |
| CPU ExecuteCommandLists (ms/frame) | 10.022 | 12.540 | 10.529 |
| Graphics gaps (ms/frame) | 4.611 | 5.352 | 5.128 |
| Resident RAM (GiB) | 9.146 | 11.715 | 11.671 |
| Private commit (GiB) | 17.930 | 18.141 | 18.071 |
| Physical available RAM (GiB) | 8.652 | 6.395 | 6.875 |
| Commit headroom (GiB) | 13.943 | 13.517 | 13.493 |
| VRAM (MiB) | 5,999 | 6,016 | 5,994 |

Compared with Build 11, CPU submission time decreased about 16%, independent compute queue time decreased 0.478 ms/frame and FPS was essentially unchanged. Recorded host draws/frame increased 4.2%. Compared with Build 10, peak GPU time and resident RAM are higher and FPS remains lower. The early retention experiment did not demonstrate a multi-GiB allocation reduction.

The descriptor layout cache averaged 10,522.88 hits and 1,152.69 misses/frame (90.1% hit rate versus 89.3% in Build 10). Transient-table cache averaged 259.20 hits and 11,410.04 eligible misses/frame (2.22%, similar to 2.25% in Build 10). No card-copy merge report appeared in the capture, so no benefit from that narrowly scoped coalescing path was demonstrated. In the graphics top-30 reports, weighted shader times for the three newly selected profile targets were 0.781, 0.236 and 0.164 ms/frame, versus 0.811, 0.173 and 0.108 in Build 10 respectively. The latter two increased; individual shader timing depends on invocation mix as well as code generation. The profile changes did not demonstrate an aggregate GPU improvement. Further work should isolate these experiments and focus on the actual resource transfer/descriptor paths where the counters show repeated work.

Raw captures: [CSV](captures/build12-077-driving.csv) and [log](B:/GTA62/build12-077-driving.log).


### Using this branch

This branch is based on upstream Vodka 0.7.7 (`6a4f304a73eb96a7ba3504a956ec93f4d6527614`) and preserves the exact Build 12 source changes. It has not been ported to the subsequently announced 0.8.1 release. The files in `build12-config` reproduce the experiment settings when placed beside a matching built runtime; update the paths in `launcher-config.json` for your installation. Read the build environment and flags below before compiling. The matching local runtime used the build ID `6a4f304a73eb-local-deep12`.
