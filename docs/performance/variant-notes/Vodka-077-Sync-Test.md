# Vodka 0.7.7 Build 7 — Sync Test

Open `vodka-launcher.exe` after closing the previous launcher. Build 7 is based on Build 6 and has an independent copy of its settings, saves and cache. It defaults to five recording workers, async compute enabled, RT off, GPU timing enabled, and a 10 ms thin trace threshold, matching the earlier five-worker benchmark.

The runtime coalesces the graphics-side shared-resource and untracked-resource dependency waits into one wait for the larger value of the same compute queue fence. This preserves both dependencies and avoids a redundant queue wait when the second value supersedes the first.

The existing GPU timestamps now also report:

- `GPU work by category`: full per-queue draw, compute, layer and other GPU work totals before the regular top-40 truncation.
- `GPU submission gaps by cross-queue dependency reason`: sent-but-not-started gaps tagged with the specific fence wait reason (title fence, shared resource, layer sends, untracked resource, setup list or relay fetch). These are associated queue gaps and can include other causes; they do not directly measure the fence's blocking duration.

The existing descriptor cache and memory changes remain active. Set `card-times.txt` and `thin-trace-ms.txt` to `0` while closed for uninstrumented play. Keep the other settings and driving route consistent during comparisons. The new runtime has not been gameplay tested at staging time.

Build ID: `6a4f304a73eb-local-sync07`. Source: `B:\GTA62\vodka-audit-077`.
