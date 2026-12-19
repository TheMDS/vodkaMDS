# Vodka 0.7.7 Build 6 — Descriptor Test

Close the other game and launcher instances, then open `vodka-launcher.exe`. This is Build 5's 0.7.7 runtime source with local descriptor changes. It uses its own copied game settings, saves and cache. The official 0.7.7 launcher is unchanged.

The two new changes are:

- A bounded per-recording-thread cache of decoded descriptor layout metadata in `tablefill.rs`. It has 64 slots and caches layouts with at most 32 entries. It validates the layout address, complete decoded header and exact original layout words before reusing a result. The cache stores no descriptor records, GPU-visible slots or resource ownership, and replay mode retains its existing direct decoder.
- A cheaper transient-table cache hash in `draw.rs`. It combines four descriptor record words and the entry shape before one multiply per entry. Existing exact record and shape comparisons, scope checks, and resource lifetime rules remain in place.

When GPU timing is enabled, the `descriptor tables from the title's fills` report now lists layout hits, layout misses, transient hits and eligible transient misses. The first two measure the metadata cache; the latter two measure the existing exact descriptor-record cache. These changes target CPU-side descriptor preparation and can reduce submission idle time. Their effect on actual GPU list execution time has yet to be measured.

The initial sidecars match the last instrumented Build 5 driving run: `ray-tracing.txt=hardware`, `card-times.txt=1`, and `thin-trace-ms.txt=10`. Set both timing files to `0` while the game is closed for a separate normal-play comparison. Keep the same 60 FPS cap, DLSS Performance, 1080p, route and hardware RT setting for the first capture.

Build ID `6a4f304a73eb-local-descriptor06`. Source `B:\GTA62\vodka-audit-077`. Skip launcher updates to preserve the custom runtime.
