# Build 10 - Vodka 0.7.7 Submission Test

Runtime ID: 6a4f304a73eb-local-submission10
SHA-256: E986644B5D52252E1CEC012F3CEE2F2C715438855ED59666933A383C6323751C

The new runtime enables the upstream LARP_SUBMIT_AHEAD queue worker and a local submission audit. Queued work is limited to 16 pending calls to limit detached recording memory. It batches draw-count telemetry updates, records duplicate title/translated list slots, repeated detached recordings and previously submitted host-list parts, and logs any requested phase split whose prerequisites are missing. The audit reports once per 120 presents.

Shader gating and phase split flags from Build 9 are omitted; only Build 8's three Standard profiles remain. All 39 test shaders validated and all 39 emitted DXIL files matched the prior default/Build 8 profile outputs byte-for-byte. Five workers, async compute, RT off, card timings and thin trace stay configured. All 49 latest data files from Build 9 match the copies. Build 8's independent cache was copied for compatibility.

This experiment needs gameplay testing. The submit-ahead worker can be disabled by setting LARP_SUBMIT_AHEAD=0 in performance-experiments.txt before launch. Its order and drain timing counters will show whether it reduces title-side submission time without excessive backlog or memory overhead.

Source patch: B:\GTA62\build10-077-source.patch
Validation: B:\GTA62\gpu-audit-batch\build10-validation\validation.txt
Handoff: B:\GTA62\README.md
