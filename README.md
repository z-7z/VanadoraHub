# VanadoraHub v1.8.0

Standalone, executor-ready Roblox UI library (`VanadoraHub/`) featuring header **Credits** & **Settings** tabs, **20 anime-matched color themes** (14 legacy + 6 Theme Pack v2) with **66 strictly transparent PNG character cutouts (no backgrounds)**, **decorated 3-stage Loading Screen v2.0**, **lag-free pooled `Heartbeat` theme switching**, live **Custom Font** loader, file-backed **Config** profiles, and choreographed zero-`CanvasGroup` animations. Core runtime files (`Bundle.lua`, `Library.lua`, `Elements.lua`, `Util.lua`) are shipped as protected single-line Luau builds (`v5.2` — flat `setmetatable` CFF BST architecture + Live **Quad-BST** SoA VM + dual 32-bit salts + `ForgeCipher-4` + `ShardVault` + `AT v5.2`).

## Quick Start

```lua
-- Run the full demo
loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/VanadoraHub/Example.client.lua", true))()

-- Or load the bundled library directly
local VanadoraHub = loadstring(game:HttpGet("https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/VanadoraHub/Bundle.lua", true))()
```

See [`VanadoraHub/README.md`](./VanadoraHub/README.md) for full documentation and file sizes.

- **Download archive:** [`VanadoraHub-v1.8.0.zip`](./VanadoraHub-v1.8.0.zip)
