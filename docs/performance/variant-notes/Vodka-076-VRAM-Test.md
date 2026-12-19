# Vodka 0.7.6 local VRAM test

Open `vodka-launcher.exe` in this folder. Keep the 30 FPS cap and DLSS
Performance for the first run. Leave the resolution and upscaler alone during
the run so a render-target rebuild doesn't affect the comparison.

This copy uses the installed game files and separate copies of data, bindings,
settings and caches. Progress here stays in this folder. Use the original
launcher for normal play. Close one launcher before opening the other.
Skip launcher updates here because an update can replace the custom runtime.

## Ray tracing

The runtime reads `ray-tracing.txt` beside `vodka.exe` at startup. Its single
word overrides the stock launcher's hardware setting.

- `off` uses Vodka's experimental empty ray-tracing scene. Lighting or
  reflections can look wrong. This mode still needs a DXR-capable GPU.
- `hardware` restores hardware tracing. Exit the game before changing it.

## Checking results

In `logs/launcher.log`, look for `local build: ray-tracing.txt` and
`host ray tracing:` to confirm the selected mode. Compare the same area
after loading settles. Monitor `card memory summary` lines for `AliasPool`,
`card_mb`, `budget_mb` and `level`. A single spike during loading doesn't
establish a leak. After a settings reset the cleanup log reports keys and
slots. Clearing descriptors does not prove a heap was freed.

Source revision 0f331e0875b1fec4acfb663a098a4d4bd7bc0fdc plus local edits in
`B:/GTA62/vodka-audit-076/crates/larp-gpu/src`. The launcher is unchanged.
