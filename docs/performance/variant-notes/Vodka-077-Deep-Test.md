# Build 12 - Vodka 0.7.7 Deep Test

Runtime ID: 6a4f304a73eb-local-deep12
SHA-256: B6436AA4097499DDAA0776167A95A14706776C66C1657F3641E2496C19775981

Build 10 is the settings baseline. Build 11 migration profiling is disabled and the completed-fence cache experiment reverted; corrected submit-ahead statistics retained. Four changes:

- Lean retention: earlier reclaim threshold (9 GiB enter, 11 GiB recover) for idle upload backing and pager storage; host-list idle cap 768 and scratch 128 MiB.
- Card copies: merge adjacent planned transfers where the source and destination resource identities and both ranges are contiguous, preserving ordering. Trace reports saved commands.
- Descriptor reuse: content-keyed identical layout decode memo across command lists on a worker, and expanded exact per-recording transient table cache eligibility (48 entries, same slot/scope checks).
- Shader translation: Standard profile for three currently expensive compute programs; smaller static DXIL and fewer handle operations. Register pressure and actual GPU performance are unmeasured.

All 44 shader containers passed DXIL validation and output matched all expected baseline/candidate blobs byte-for-byte. Five workers, RT off, async compute, unchanged texture/mip/streaming settings. Latest saves from Build 11 and cache from Build 10 were copied. Shader preparation can occur after the profile configuration changes.

Each of the three new runtime sidecar flags can be set to 0 before launch; remove the last three shader profile rules to revert the shader experiment.

Source patch: B:\GTA62\build12-077-source.patch
Validation: B:\GTA62\gpu-audit-build12\actual-build12\validation.txt
Profile sweep: B:\GTA62\gpu-audit-build12\profiles.json
