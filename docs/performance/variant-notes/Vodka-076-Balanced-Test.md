# Vodka 0.7.6 Build 3

Use vodka-launcher.exe for normal play. Close the other launcher first.
This build uses its own data, bindings, cache and save copies. Progress does
not sync back to the other builds. Skip updates to preserve the local build.

Balanced mode keeps the 192 MiB decoded cache, the earlier GPU cleanup patch,
and the ray-tracing.txt setting. It considers up to 64 transition pipelines and
128 related graphics variants in addition to draw history. Admission checks
protect system and video memory. Keep the same route and settings for the
first three-minute comparison. In logs/launcher.log check for Balanced,
prediction replay admission, related_preloads, cut_preloads, and hitch warnings.

For a separate profiling run, close the launcher and open GPU-Timing.cmd.
It sets LARP_CARD_TIMES only for that launcher and its children. GPU timestamps
can affect performance. Look for "the card's time by what ran" in the log.
Graphics and compute queues may overlap, so do not sum their times.
Use the normal launcher again to play without profiling.
