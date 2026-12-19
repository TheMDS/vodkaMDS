# Vodka 0.7.6 memory test (local-memory02)

Start vodka-launcher.exe in this folder. Skip launcher updates during testing.
This build has its own saves, settings, and caches. Progress stays here.
The previous test build remains in the adjacent Vodka-076-VRAM-Test folder.

The defaults retain previously used graphics pipelines instead of preloading speculative shadows and predictions. The decoded zlib cache has a 192 MiB limit on this PC. New areas may need additional pipeline or decompression work.

For a comparison, leave the 60 FPS cap, Series S, 1080p, DLSS Performance and RT off. Drive the same route for three minutes after loading. The original test averaged 41 FPS with peak private commit of 18.89 GiB. Check logs/launcher.log for local-memory02, preload mode Drawn, decoded zlib working set mb=192, kept_preloaded, committed_mb and hitch warnings.

The first build's experimental ray-tracing.txt setting remains off. Change it to hardware while closed to restore lighting for a separate test.
