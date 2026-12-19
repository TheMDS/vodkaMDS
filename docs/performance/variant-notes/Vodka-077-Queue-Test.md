# Build 11 - Vodka 0.7.7 Queue Test

Runtime ID: 6a4f304a73eb-local-queue11
SHA-256: 78ACFF11E5229FFE387072ED2D99871B45D1D91B837D3A30E33B1ACC5D7FD645

Build 10 submission worker and shader policy retained. The new runtime caches already completed cross-queue fence values to avoid redundant CPU fence queries and reports the submit-ahead timings over the actual accumulated frame interval. It also associates compute work on no-draw graphics lists with observed graphics states, layout transitions, named textures, readbacks/value writes, deferred CPU steps, and setup sync/RT. The audit is conservative, examines retained metadata at landing, and does not prove safe compute queue eligibility.

All 39 test shaders passed DXIL validation and matched Build 10 byte-for-byte. Latest data and cache copied from Build 10. Actual FPS and classification pending gameplay test.

Source patch: B:\GTA62\build11-077-source.patch
Validation: B:\GTA62\gpu-audit-batch\build11-validation\validation.txt
