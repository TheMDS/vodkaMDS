# Vodka 0.7.7 GPU performance audit

December 17, 2026. This investigation uses the instrumented Build 5 and Build 6 driving captures, the live Build 6 runtime log, the matching open-source Vodka 0.7.7 checkout, and 13 shader containers already present in the local pipeline cache. The game executable itself is compiled. The analysis concerns the observed expensive paths and the translation layer's relevant implementation; it is not a manual audit of every source line.

## 1. Measured frame budget

| Item | Build 5 trace | Build 6 trace |
|---|---:|---:|
| Average frame interval | 30.92 ms | 33.62 ms |
| Graphics queue execution | 27.904 ms | 29.806 ms |
| Between-list gaps | 2.905 ms | 3.685 ms |
| Independent compute queue measured execution | 0.000 ms | 0.000 ms |
| CPU time inside ExecuteCommandLists | 12.654 ms | 14.319 ms |
| Average draws/frame | 8,400 | 7,731 |
| Average FPS | 32.34 | 29.74 |
| GPU utilization | 97.67% | 96.06% |
| GPU memory-controller utilization | 14.15% | 13.71% |
| VRAM pressure events | 0 | 0 |

The original queue report explicitly excludes between-list gaps from its execution total in [cardzones.rs](B:/GTA62/vodka-audit-077/crates/larp-gpu/src/cardzones.rs:917). The GPU execution and gap totals account for nearly the entire frame interval. CPU submission time overlaps that work. Even eliminating every measured gap would leave approximately 28–30 ms of GPU execution, substantially above the 16.67 ms budget for 60 FPS. The differences between Builds 5 and 6 also include different gameplay scenes and a changed background workload (Armoury Crate was removed and Chrome/YouTube was open during Build 6).

Grouping frame reports with 7,000–7,999 draws/frame produced 27.91 ms GPU work for Build 5 and 30.21 ms for Build 6. At 8,000–8,999 draws/frame the respective values were 28.50 and 30.08 ms. Draw count is a partial scene-complexity control; shader selection, pixel coverage, texture accesses and browser activity remain uncontrolled.

The top-40 timing rows contain only a portion of the total GPU work:

| Execution category | Build 5 listed time | Build 6 listed time |
|---|---:|---:|
| Draw programs | 6.90 ms | 7.41 ms |
| Compute programs on graphics queue | 1.34 ms | 1.51 ms |
| Layer work | 2.87 ms | 3.55 ms |
| List start | 0.12 ms | 0.16 ms |
| Execution outside the displayed top 40 | 16.68 ms | 17.17 ms |

The listed compute totals are lower bounds. The complete category totals are available in the internal queue sums before truncation and would be a valuable addition to the next diagnostic build.

## 2. Highest priority: test native async compute with five recording workers

The Build 6 startup log has these two observations:

- `recording threads: 8 ... async compute off`
- `host queues: true async compute queue enabled (LARP_ASYNC_COMPUTE=1)`

The title's recording-thread expansion is separate from the host queue setting. [subrender.rs](B:/GTA62/vodka-audit-077/apps/larp/src/subrender.rs:4725) explicitly patches the title's async-compute switch to zero when installing additional recording workers. The module documentation explains the native title uses a limited context-slot arrangement; an async context would require additional slots. [The worker-count resolver](B:/GTA62/vodka-audit-077/apps/larp/src/subrender.rs:4632) returns no thread expansion for five workers, preserving the title's original async switch. [Launcher environment mapping](B:/GTA62/vodka-audit-077/launcher/src-tauri/src/process/environment.rs:412) sets `LARP_SUBRENDER_WORKERS` only when the configured count is nonzero. Our current `launch.subrenderWorkers=0` means automatic selection, which picks eight workers on the user's system.

Proposed A/B test: close the game, set the existing launcher `launch.subrenderWorkers` setting to `5`, leave `asyncCompute=true` and hardware RT enabled, start the same runtime and reproduce the driving route. Confirm the title is no longer patched to disable async, the host queue remains enabled, and the compute queue's measured execution becomes nonzero. Compare queue overlap, GPU frame time, title submission time, and video memory. Five workers may increase CPU recording costs, so both sides need measurement. Changing the worker count is reversible and does not require a new executable.

## 3. Shader execution: concrete expensive programs

Vodka's timing identifiers are the first 16 hexadecimal digits of the BLAKE3 hash of the full shader container, as defined in [pipeline.rs](B:/GTA62/vodka-audit-077/crates/larp-gpu/src/pipeline.rs:172). They differ from the native-code FNV hashes printed by `shader-info --disasm`.

We located all 13 selected hot containers in the existing `created-shaders.bin` archive by reading its length-prefixed entries and matching their BLAKE3 hashes. We disassembled their native AMD instructions and emitted NVIDIA-oriented wave32 DXIL using the existing translation CLI with `LARP_HOST_NVIDIA=1`, `LARP_HOST_MAX_WAVE=32`, and a separate dump directory. All 13 translated and emitted successfully; DXIL was disassembled offline with DXC. One shader used an existing replacement. No GPU pipeline creation or device validation was requested for this offline analysis.

| Shader identifier | Build 5 GPU ms/frame | Build 6 GPU ms/frame | Native static instructions | Emitted DXIL IR instructions (approx.) | Native image operations | DXIL raw buffer-load callsites |
|---|---:|---:|---:|---:|---:|---:|
| `19acd330dacc8f32` pixel | 0.927 | 0.961 | 5,472 | 8,480 | 29 | 212 |
| `64ea0f3428db6a24` pixel | 0.631 | 0.903 | 692 | 1,172 | 3 | 39 |
| `6539386abadf88c7` pixel | 0.536 | 0.678 | 692 | 1,172 | 3 | 39 |
| `3b8e20bfbc47af72` pixel | 1.023 | below displayed top ten | 6,107 | 9,207 | 38 | 240 |
| `fb93cb23cbe58dc0` pixel | below displayed top ten | 1.072 | 7,203 | 10,902 | 42 | 315 |
| `2fe078146e7045ff` compute | 0.295 | 0.403 | 17,331 | 25,389 | 193 | 394 |
| `a53a7977fe762268` compute | 0.290 | 0.363 | 15,551 | 30,790 | 166 | 339 |

The program timings are aggregate per-frame measurements. The instruction and callsite counts are static offline disassembly counts, and cannot directly predict GPU cycles, execution frequency, pixel coverage or the NVIDIA driver's final machine code. They do help focus translator investigation on large raw-buffer-load-heavy shader families and control-flow expansion. The two 692-instruction pixel containers emit identical-length DXIL with equal static instruction and resource counts; they still have different container hashes and different aggregate runtime workloads. An independent comparison of their final output and state would be necessary before considering reuse.

The large compute shader `a53a7977fe762268` has 118 wave-operation callsites, 58 barrier callsites, and three reported emulated LDS meetings. An experiment with actual async compute overlap is particularly relevant to this class of work. Removing barriers or changing wave semantics without proving equivalence could cause rendering errors.

Evidence lives in [gpu-audit-hot-shaders](B:/GTA62/gpu-audit-hot-shaders), including [native summaries](B:/GTA62/gpu-audit-hot-shaders/native-summary.json), [DXIL summaries](B:/GTA62/gpu-audit-hot-shaders/emitted/dxil-summary.json), and the [translation report](B:/GTA62/gpu-audit-hot-shaders/translation-report.txt). The local extracted shader containers and disassembly are intermediate analysis artifacts.

## 4. Descriptor translation and submission scheduling

Build 6's decoded-layout cache hit rate is 89.2%. This confirms repeated layout parsing was present. The existing exact transient-table cache, however, sees only about 2.6% hits among eligible lookups. Its misses still require capturing records and building a table. In Build 6 there were approximately 14,606 fills, 11,170 transient tables, and 97,466 entries per frame. Given the GPU execution bottleneck, further CPU descriptor-cache expansion currently has lower priority. A future study should measure the costs of the cache miss path before expanding its capacity.

The 52.115 ms submission trace in Build 6 spent 52.093 ms sleeping/waiting for workers, with two initially incomplete lists and 11 waits. Its affected frame also had PSO wait. This identifies a tail-latency issue. The current thin trace measures the caller, so worker-specific timing and a bounded explanation of what blocked the last worker would be needed to distinguish CPU scheduling, pipeline creation, and driver calls. It does not explain the steady 28–30 ms GPU execution time.

Queue gaps average 2.9–3.7 ms. In Build 6, approximately 1.2 ms was associated with submissions waiting behind a copy queue wait, 1.18 ms with submissions not yet sent, and 1.13 ms between lists in one submission. The remaining gap portions and the estimated 1.09 ms of timestamp instrumentation overlap other reported categories. Prioritize actual async overlap and fuller queue accounting before changing copy synchronization.

## 5. Memory and streaming

No captured 0.7.7 driving window reported VRAM pressure. Measured VRAM averaged about 6.1 GiB, with roughly 1.3–1.6 GB GPU budget headroom in the recent card summaries. System committed memory was previously constrained by Armoury Crate; removing it eliminated about 4.4 GiB of ASUS process commit. During the latest Build 6 run with Chrome open, system commit headroom averaged 4.23 GiB and Vodka private commit averaged 18.04 GiB.

The 192 MiB cache and Balanced preload policy already reduce the number of retained pipelines substantially, but did not deliver the originally desired 3–4 GiB reduction in Vodka's own private commit. Runtime/process allocation attribution is still required to identify which heaps and caches hold that memory. These findings support keeping memory on the investigation list while prioritizing GPU execution performance.

## 6. Recommended order for further work

1. Run the existing five-worker/native-async configuration against eight-worker/auto on a consistent driving route, with Chrome/YouTube held consistent and diagnostics enabled for GPU timing. Repeat with diagnostics off for actual FPS.
2. Add full GPU timing category totals and, when possible, bounded worker-specific thin-list latency diagnostics. Capture all categories before the top-40 report truncation so the 17 ms of unlisted GPU work can be classified.
3. Use the identified shader containers as a focused offline regression corpus. Profile real GPU code before introducing a translator change to raw-load elimination, descriptor promotion or wave operations. Preserve visual and synchronization semantics.
4. If memory again becomes limiting, add allocation attribution for the roughly 18 GiB of process commit, particularly heaps, pipelines, and disposable data. Keep that experiment independent from the GPU timing comparison.

The most immediate actionable setting is five recording workers with async compute left enabled. Do this A/B test before creating another optimization build.
