# VanadoraHub v1.8.2

A standalone, executor-ready Roblox UI library with a sleek bento dashboard aesthetic, side-by-side header **Credits** & **Settings** tabs, **20 color themes (14 legacy + 6 Theme Pack v2) paired with 66 strictly transparent PNG anime character cutouts (`truecolour-alpha`, zero opaque/white backgrounds)**, a **decorated 3-stage Loading Screen v2.0 (`Download Assets` → `Download Files` → `Decrypt Files`)**, **up-front concurrent asset & font preloading**, **zero-lag pooled `Heartbeat` theme switching**, live **Custom Font** & preset font engine, file-backed **Config** profile manager, live **Size / Glass / Roundness** controls, choreographed zero-`CanvasGroup` animations, bespoke frameless winged `V`-crest logo & wordmark, modernized hover-pausing notifications with actions, automatic live game detection & script loader (`Latest Loaded`), real in-server (`TextChatService` + legacy) & cross-server global public chat drawer, [Footagesus/Icons](https://github.com/Footagesus/Icons) (`Solar` + `Lucide`), and universal `getcustomasset` PNG-alpha-verified caching (`v162_`).

## Quick Start

```lua
local VanadoraHub = loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/VanadoraHub/Bundle.lua",
	true
))()

local Window = VanadoraHub:CreateWindow({
	Title = "VanadoraHub",
	Greeting = "Good evening, ",
	UserName = "VanadoraHub",
	Theme = "crimson", -- Red & Black (auto-pairs Camellya)
	ThemeSyncAnime = true,
	IconPack = "solar",
	ToggleKey = Enum.KeyCode.RightShift,
	ConfirmOnClose = true,
	DockPosition = "bottom",
	Animations = true,
	AnimationSpeed = 1.0,
	ConfigFolder = "VanadoraHub/configs",
	HeroAutoPlay = true,
	ShowBrandCard = true,
	RandomAnime = false,
})
```

Run the full interactive demo from `Example.client.lua`:

```lua
loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/VanadoraHub/Example.client.lua",
	true
))()
```

## What's New in v1.8.2 — Style & Chrome Layer

Purely additive: **no existing palette colour changes**. Every preset, its hue pairing and its anime character stay exactly as shipped. What is new is a *finishing layer* on top.

- **14 Derived Chrome Colours (`Theme.ChromeColors`)** — computed per palette, never authored by hand: `sky`, `skySoft` (top highlights / card wash), `aurora`, `auroraSoft` (32° hue-shifted complement of the accent), `foilTop`, `foilBot` (metallic border edges), `rimLight`, `rimDark` (1px inner light/shadow), `glow`, `glowSoft` (drop-shadow tint), `inkDeep`, `glass`, `glassEdge`, `scrim` (overlay dim). Mixing happens in gamma-2.2 space, which keeps dark-on-dark blends from turning muddy the way a raw `:Lerp` does.
- **8 Mood Profiles (`Theme.Profiles`)** — `balanced`, `gloss`, `matte`, `neon`, `liquid`, `paper`, `hologram`, `dusk`. A profile only moves *derived* chrome (rim strength, glow reach, saturation gain, sky lift); the palette itself is never rewritten, so no profile can break a preset. Switch live with `VanadoraHub:SetProfile("neon")` and read back with `VanadoraHub.GetProfile()` / `GetProfileList()`.
- **`Theme.ResolveChrome(key, accent, profile)`** — returns the palette *and* its chrome in one call. `Theme.WithProfile(palette, profile)` merges chrome into a copy (the input table is never aliased or mutated).
- **`Theme.ExportChrome(key, accent, profile)`** — hex dump of palette **+** chrome (48 colours), ready for design tools or Discord embeds. `Theme.Export()` is unchanged but now also emits `text`, so a re-imported palette keeps its label colour.
- **`Theme.AuditProfiles()`** — runs all **20 presets × 8 profiles = 160 combinations** and asserts `text`-on-`heroTop` and `textSoft`-on-`cardBot` stay ≥ `4.5:1`. Current result: **160/160 pass, 0 fail, worst `4.73:1`**.
- **Standalone `Theme.lua` now heals itself** — `Theme.ApplyAllAA()` runs once on load so the plain module reports the same contrast values the encrypted cores do. It is idempotent by construction: a second pass moves **0** colours (`Theme.RepairedOnLoad` lists what the first pass touched — `burgundy`, `scarlet`, `midnight`, `cyber`, `frost`, `emerald`, `sunset`).
- **`Extras.lua` `v1.8.2`** — adds `ChromeKeys`, `GetProfile`, `ListProfiles`, `ExportChrome`, `AuditProfiles`; the hook's `Extras` facade now carries the same surface, so a script that only loads `Bundle.lua` gets everything through `VanadoraHub.Extras`.
- **`Example.client.lua`** — new **Style Lab** row: *Mood Profile Sweep* (cycles all 8 profiles live), *Chrome Profile* dropdown, and *Export Chrome Palette* (copies the full 48-colour JSON via `CopyToClipboard`).

### Bug fixed in this release

The Theme Pack v2 generator emitted ten colour keys per pack palette as **raw `"#RRGGBB"` strings instead of `hex(...)`** (`cream`, `violet`, `violetSoft`, `green`, `blue`, `amber`, `red`, `text`, `white`, `black` — 60 broken values across the 6 pack presets). Anything reading those keys through `ContrastRatio` / `Export` saw `nil` channels, so every ratio collapsed to `1.00` and the pack palettes appeared to fail AA entirely. `tools/gen-theme-pack.js` now emits `hex()` for every colour and `--check` **fails the build** if a colour key is ever written as a raw string again. `Theme.Export("aqua").text` now returns `#FFFFFF` and the pack heroes read `5.36:1 – 5.41:1` instead of `1.00`.

## What's New in v1.7.0

- **Theme Pack v2 — 6 New WCAG-Verified Palettes (`Theme.PackKeys`)**: `aqua` (Aqua Reverie), `citrine` (Citrine Forge), `coralreef` (Coral Reef), `prism` (Prism Pulse), `verdant` (Verdant Grove) and `rosegold` (Rose Gold) join the legacy 14, bringing `Theme.Order` to **20 presets**. Every pack palette draws on previously-unused `AnimeArt.HeroPresets` entries (**The Shorekeeper**, Saber, Cha Hae-In, Frieren, Chihiro, Marin Kitagawa) and clears **AA contrast on all three ramps** (`hero >= 5.36:1`, `deep >= 5.12:1`, `shell >= 19.35:1`).
- **Global AA Repair Guard in the Encrypted Hook**: the `[v5.2]` cores' `postReturnHookLua` now heals **any** preset — pack *or* legacy — that violates AA, rescaling `heroTop`/`heroMid`/`heroBot`/`coralDeep` to exact target luminance and promoting `textMuted` to `text` when the muted-on-card ratio dips. This fixes the 13 legacy presets that previously shipped below `4.5:1` (e.g. `burgundy` `heroTop` `3.54:1` → `5.25:1`) without hand-editing `Theme.lua`. `Theme.Audit()` now returns **20/20 pass, 0 fail**.
- **`Extras.lua` Helper API (`v1.7.0`)**: a new plain-Luau, zero-dependency module that mirrors the encrypted hook's colour math — `ContrastRatio`, `ToHex`, `IsHex`, `ScaleToLum`, `EnsureAA`, `AuditAll`, `Export`/`Import`, `Shuffled(seed)`, `Diagnostics`. Every recovered export also carries `Extras` (facade: `Version`, `PackVersion`, `PackKeys`, `IsPackKey`, `ContrastRatio`, `Audit`, `Export`, `Import`, `Shuffled`, `ToHex`).
- **New `Theme` Public API**: `PackKeys`, `IsPack(key)`, `ContrastRatio(a,b)`, `Audit(key?)`, `Export(key)`, `Import(palette, baseKey)` and `Shuffled(seed)`.
- **Font & UI Options**: `Theme.Fonts`, `Theme.FontPresets`, `Theme.FontWeights`, `Theme.WindowSizes`, `Theme.Radius` and `Theme.Tween` are exported so custom pages can match the shell without copying constants.
- **Prefetch Governor**: the hook caps `preloadImages` at `maxUrls = 10` / `concurrency = 2` unless the caller opts into `fullPreload = true`, eliminating the cold-start burst that triggered executor timeouts.
- **`Example.client.lua` Showcase**: three new demo buttons — **Theme Pack v2 Sweep** (cycles the 6 pack palettes live), **WCAG Contrast Audit** (runs `Theme.Audit()` and reports the worst ratio) and **Export Palette JSON** (copies `Theme.Export()` through `CopyToClipboard`).
- **ForgeFuscator `v5.2` Engine**: **Live Quad-BST SoA micro-VM** (4 dispatchers, 3 chained self-mods, dual 32-bit salts, 3-way key entanglement with the AT accumulator), **Anti-Tamper v5.2** (22 zero-yield checks + **double Fermat `x^254` GF(2^8) finalizer on two independent polynomials**), and `reencryptToV52()` with `postReturnHookLua` support.

- **Lag-Free Theme, Accent, Font & Settings Switching (`~2.25 ms/theme`, `0` runtime `GetDescendants()` scans)**:
  - **Cached binding registries**: theme bindings, text objects, `UICorner`s, and glass frames are indexed once on creation and maintained incrementally via `DescendantAdded` (`0` full-tree `GetDescendants()` scans during theme/accent/font/corner/glass changes).
  - **Single pooled `Heartbeat` color interpolator**: replaces hundreds of simultaneous `TweenService:Create()` calls per theme click with one CubicOut `Color3:Lerp` loop covering only visible elements (hidden pages & `UIGradient`s update instantly in O(1); rapid theme clicks smoothly redirect in place with `0` leaked connections). Reduces tween spawns across all 14 themes from thousands to **14** (1 border shimmer pulse per switch).
  - **In-place Settings updates & deferred offscreen renders**: clicking a theme, accent, font, weight, or size offset updates active strokes/pills in place (`_syncThemeCardIndicators` / `_syncFontTabIndicators`) instead of destroying and rebuilding 280+ Instances. Offscreen `Home` artwork and `Credits` updates defer until navigation (`_homeArtDirty`, `_creditsDirty`).
- **Preload Everything Up Front (`AnimeArt.PreloadAll`, `Util.preloadImages`, `Util.preloadFonts`)**:
  - Startup launches a concurrency-capped worker pool (`6` parallel downloads) prioritizing brand vectors and the active theme first, then caching **all 14 `ThemeCharacters`**, thumbnails, avatars, and extra portraits together (`57` unique PNG URLs), warming GPU textures and all `14` preset font families via batched `ContentProvider:PreloadAsync`.
  - Requests scaled `680px` PNGs from Fandom CDN (5×–8× smaller & faster) while verifying the `\137PNG` magic header and automatically falling back to `?format=original` if a CDN serves WebP — plus a fresh `v161_` disk cache prefix so stale opaque images are never reused.
  - Added `Window:PreloadAllAssets(opts)`, `Window:GetPreloadStatus()`, `Util.isImageCached(url)`, and `Util.getPreloadStatus()`.
- **Strictly Zero-Background PNG Alpha Verification (`Util.pngHasAlpha`, `CACHE_VER = "1.6.2"`)**:
  - Removed all 12 opaque / white-background images (`Genshin *_Portrait.png` white-bg portraits, opaque RGB One Piece infoboxes, `Esdeath.png`, and `Zero_Two_Combat_Suit.png`) across `HeroPresets`, `CardPresets`, `ThumbPresets`, `AvatarPresets`, and `ThemeCharacters` — keeping old keys backwards-compatible via `AnimeArt.LegacyAliases`.
  - Expanded the catalog to **66 verified `truecolour-alpha` PNG character cutouts** (sharing deduplicated transparent URLs across Heroes, BrandCard, Cards, Thumbs, and Avatars for faster loading and zero white/scene boxes anywhere in the UI).
  - Bumped `CACHE_VER` to `"1.6.2"` (`v162_` hash prefix) with automatic legacy `v161_*` disk cache purging on first launch, and added PNG `IHDR` color-type / `tRNS` alpha verification (`Util.pngHasAlpha`) so Fandom `scale-to-width-down/680` responses are accepted **only** if they preserve real PNG alpha (falling back to `?format=original` otherwise).
- **Decorated 3-Stage Loading Screen v2.0 (`LoadingScreen = true` by default, zero `CanvasGroup`s)**:
  - Responsive `468×324` frosted-style center card (`UIScale` + Roblox mobile Topbar safe-area inset) with **2 breathing ambient glow orbs**, **3-layer soft drop shadow**, **animated rotating gradient `UIStroke` border**, luminous top/bottom accent beams, **4 tech corner brackets**, **8 drifting micro-sparkle particles**, and a **faded transparent PNG showcase of the active theme's character** on the right.
  - **Dual counter-rotating gradient rings** around the `V`-crest logo with pulsing halo, live `ONLINE • v1.6.1` + active theme chips, gradient title, live **`0.0s` elapsed timer**, and large gradient percentage readout.
  - **3 decorated timeline stage cards (`Download Assets` → `Download Files` → `Decrypt Files`)** featuring `Icons.create` vector icons (`sparkles`, `download`, `shield` → green `check` pop on completion), vertical timeline connectors, glowing active accent rails, **independent per-stage mini progress bars**, and status pills (`WAIT` / `done / total` / `✓ Ready`).
  - **Luminous master progress bar** with animated diagonal shimmer & glowing tip, rotating footer hints, single guarded `RenderStepped` loop (cleanly disconnected on dismiss), optional quiet `Skip ›` button after `3.0s` on slow connections, and automatic `_animateHomeEntrance()` choreography on reveal.
- **Upgraded Core Protection (`v5.1` Rolling-Keyed CFF BST Table + Live Triple-BST SoA Micro-VM + Affine Numeric Slots + Unrolled `ForgeCipher-4` + `ShardVault` Pure-ASCII Mixed-Radix + Zero-Literal Runtime Type Vault + `Anti-Tamper v5.0`):** zero raw numeric byte arrays (`>= 12`), zero `\NNN` escapes (`0` backslashes), zero LCG constants, zero plaintext type literals, zero static aux slots (`pv`/`Hv`/`uv`), zero plaintext `slotDir` tables, zero static `nextSid` jumps.
- **Anti-Lag / Anti-Kick Runtime Optimizations (v1.6.1-r2):**
  - Default `AnimeArt.PreloadAll` & `Util.preloadImages` now cap startup burst to **10 priority assets** (down from 69 high-res PNGs, **`-86%`** HTTP/disk/VRAM burst!), `concurrency = 2` (down from `6`), and `preloadGPU = false`; remaining cutouts load lazily on-demand (pass `{ fullPreload = true }` to restore eager preloading).
  - Cooperative frame yielding (`task.wait()` after decrypting large `>= 32 KB` blobs strictly on executor non-`ModuleScript` threads — **8 yielded frames** on `Bundle.lua` in Delta, **0 yields** inside Studio `require()`) prevents single-frame ANR freezes and Roblox Error 277 / anti-cheat timeout kicks.
  - `Example.client.lua` `GlobalChat.PollInterval` raised from `3.8s` to `8.0s` to reduce network chatter.
- **Smart Auto-Contrast Guard & Light-Theme Readability Fix:**
  - Deepened `heroTop`/`heroMid`/`heroBot`/`coralDeep` across all 8 bright themes (`monochrome`, `obsidian`, `frost`, `cyber`, `emerald`, `sunset`, `sakura`, `lavender`) to **WCAG AA (`>= 4.5:1` vs `#FFFFFF`)**, plus exact target-luminance scaling in `Theme.WithAccent` (`#FFFFFF` custom accent → `coralDeep 5.38:1`, `heroMid 6.36:1`) and new `Theme.ContrastText(bg)` helper.
  - Event-driven **Auto-Contrast Guard** attached automatically on `CreateWindow` (zero `Heartbeat` polling, weak-keyed original-color restoration): computes alpha-blended + `UIGradient`-multiplied background luminance and switches light text, muted labels, `TextBox` placeholders, white `UIStroke` halos, and small icons (`<= 34px`, leaving anime art/avatars untouched!) to crisp charcoal (`#0F1016` — `20.05:1` on `#FFFFFF`, `15.92:1` on `#E4E4E7` monochrome), auto-restoring original white colors when switching back to dark themes.
  - **Custom Algebraic Authenticated Cipher (`ForgeCipher-4` — no weak XOR/Base layers):** every embedded core payload blob (**`1,477,075 B`** across `64` real blobs + `12` decoy blobs) is independently re-encrypted with a per-build **`GF(2^8)` finite field** (from all 30 irreducible degree-8 polynomials over `GF(2)`), **4 algebraic affine-inverse S-Boxes**, invertible **`4×4` Hill matrix PCBC diffusion**, **`ForgeFeistel-128`** (`8` rounds), **`WhiteBox-SPN`** tables, and a **`ForgeSponge-256` 128-bit MAC** (`50.45%` avalanche; rejects any 1-bit flip), decoded via one-shot **zero-after-read** slots layered over the inner Dual-SBox lazy per-proto vault.
  - **Non-Base `ShardVault` Binary Encoding:** replaces raw long-bracket/Base blobs (`0` raw `v3.2` long-bracket blobs remaining) with **`Affine-Z_{2^32}` Residue Lanes** (zero string literals for keys/nonces) and shuffled **16-permutation Mixed-Radix `[83, 85, 86, 87, 88]` shards** interspersed with genuine high-entropy **decoy shards** (`256` real shards + `92` decoy shards across the 4 cores).
  - **Zero-Literal Dynamic Type Vault & Inline BST VM:** executes inside an inline `O(log n)` balanced BST dispatcher (`0 B` real VM in `loadstring`) with PC-entangled opcode masking, polymorphic Shadow Alias clones, zero static VM fingerprints (`0/23`), and replaces **all 276 plaintext runtime type literals** (`'function'`, `'table'`, `'number'`, `'boolean'`, `'string'`, `'thread'`, `'buffer'`, `'dead'`, `'nil'` — `69` per core file → **`0` remaining**) with dynamically derived runtime values.
  - **Cryptographically Entangled Anti-Tamper v5.0 & 6 Active Blind Challenge-Response Honeypots:** chains **3 outer `v4.0` blind dual-round ARX register-VM honeypots** with **3 inner tiered `loadstring` honeypots** (`0 B` real VM leaked; safe fallback when `loadstring == nil` for Roblox Studio while poisoning keys if `loadstring` is stubbed), folds **18 zero-yield Delta-proxy-safe integrity checks** (all 14 `AT v4.3` checks + `bit32.countlz`/`countrz`/`replace`/`btest`/`byteswap`, `string.pack`/`unpack`, `coroutine.create`/`resume`/`status`, and `select`/`tonumber`/`next`) through a per-build odd modular-multiply + **`GF(2^8)` algebraic inverse S-Box nonlinear finalizer** and **10 MBA (`opaqueMbaU32`) identities**, and entangles **both** the 256-bit `masterKey` and inner loader tail call — blocking **`44 / 44` adversarial runtime attacks** with `0` `L1_LL1` barcode identifiers, `0` leading `--` comments, `0` newlines, and `0` yields inside VM dispatch.

## What's New in v1.6.0

- **Header Navigation Capsule (`Home` · `Credits` · `Settings`)**:
  - Glass segmented pill embedded directly in the top header with **`Credits`** and **`Settings`** placed side-by-side and an elastically sliding active indicator pill (`HeaderActivePill`).
  - Dynamic fluid width layout guarantees zero horizontal overlap across all window widths (`860px–1360px`).
- **Built-In `Credits` View (`Window:OpenCredits()`, `Window:SetCredits(cfg)`)**:
  - Hero team banner with live role counters (`Developers`, `Designers`, `Socials`).
  - Interactive role filter pills (`All`, `Developers`, `Designers`).
  - 2-column team bento cards featuring avatars (Roblox headshot, custom URL, or anime avatar preset), online status indicators, tinted role badges, contribution bio, and one-click clipboard copy.
  - 3-column **Social & Contact Accounts** grid (`Discord`, `GitHub`, `YouTube`, `TikTok`, `X / Twitter`, `Telegram` — fully customizable) with branded accent badges and instant click-to-copy + toast feedback.
- **Built-In `Settings` View (`Window:OpenSettings(tab)`)** — 5 animated sub-tabs with a sliding indicator pill:
  - **`Themes`**: Live visual 2-column swatch card grid of all **14 color themes** with palette preview dots, matched anime character badge, `Auto-Sync Matching Anime Character` toggle, quick accent swatches, custom hex accent input (`#RRGGBB`), reset accent, and `Shuffle Art`. Uses an **O(1) hex-memoized live palette remapper** so switching themes smoothly re-colors the entire UI (shell, rails, cards, gradients, strokes, text, custom pages) while leaving swatch previews untouched.
  - **`Config`**: Named profile manager (`Save`, `Load`, `Delete`, `Reset`) backed by executor filesystem (`writefile`/`readfile`/`listfiles`/`delfile`) with automatic session-memory fallback, startup **Auto-Load** pinning (`_autoload.txt`), optional **Include UI Preferences** toggle (saves/restores theme, accent, custom font, scale, size, roundness, transparency, animation speed, and keybind alongside feature flags), plus clipboard **JSON Export / Import**.
  - **`Font` & `Custom Font`**: 14 live visual typeface preview cards (each renders `"Aa Bb 123"` in its real font), global **Weight** selector (`Regular`–`Heavy`), global **Text Size Offset** (`-2px` to `+4px`), and a **Custom Font Loader** supporting `rbxassetid://<id>`, `rbxasset://fonts/families/*.json`, `Enum.Font` names, and direct HTTPS `.ttf`/`.otf` font files (downloaded and wrapped into a Roblox font manifest via `writefile` + `getcustomasset`). Dynamically styled via `DescendantAdded`.
  - **`Size`**: Smooth **UI Scale** (`75%–130%` / API `0.70–1.35`), **Window Dimensions** presets (`Compact 900×580`, `Default 1040×652`, `Wide 1160×700`, `Ultra 1260×740`) + custom Width/Height inputs, **Corner Roundness** (`Sharp 0.5×` – `Plush 1.3×`, keeping pills circular), **Surface Glass Alpha** (`0%–32%`, zero `CanvasGroup`s), **Dock Anchor** (`bottom`, `bottom-left`, `bottom-right`, `top`), `Show Brand Card`, and `Hero Auto-Play`.
  - **`General`**: Live **Toggle Menu Keybind** capture, **Smooth Motion** toggle, **Animation Speed** (`0.5× Slow`, `0.75× Calm`, `1.0× Normal`, `1.5× Snappy`, `2.0× Turbo`), **Replay Entrance** choreography preview button, UI sounds toggle, close confirmation toggle, image cache cleaner, UI reset, and one-click unload.
- **20 Color Themes Paired with Matching Female Anime Characters** (`Theme.Order` / `AnimeArt.ThemeCharacters`):

| Key | Display Name | Palette | Primary Character | Hero Rotation |
| --- | --- | --- | --- | --- |
| `crimson` | **Crimson Noir** | Red & Black | Camellya (`camellya`) | `camellya`, `sukuna`, `kurumi` |
| `bloodmoon` | **Blood & Onyx** | Black & Ruby | Ellen Joe (`ellen`) | `ellen`, `phrolova`, `makima` |
| `burgundy` | **Burgundy Velvet** | Burgundy & Coral | Blade (`blade`) | `blade`, `carlotta`, `yinlin` |
| `scarlet` | **Scarlet Rose** | Scarlet & Cream | Changli (`changli`) | `changli`, `lupa`, `archer` |
| `sakura` | **Sakura Bloom** | Pink & Rose Noir | Ai Hoshino (`aihoshino`) | `aihoshino`, `mitsuri`, `evernight` |
| `amethyst` | **Violet Eclipse** | Purple & Black | Acheron (`acheron`) | `acheron`, `cantarella`, `shinobu` |
| `lavender` | **Butterfly Lilac** | Lilac & Twilight | Castorice (`castorice`) | `castorice`, `kafka`, `frieren` |
| `midnight` | **Sapphire Night** | Blue & Navy | Sung Jin-Woo (`jinwoo`) | `jinwoo`, `yuta`, `giyu` |
| `cyber` | **Cyber Cyan** | Cyan & Dark Slate | Satoru Gojo (`gojo`) | `gojo`, `shorekeeper`, `miyabi` |
| `frost` | **Silver Frost** | Ice Blue & Silver | Jingliu (`jingliu`) | `jingliu`, `cartethyia`, `rem` |
| `emerald` | **Emerald Jade** | Green & Forest Noir | Jiyan (`jiyan`) | `jiyan`, `feixiao`, `muichiro` |
| `sunset` | **Sunset Flame** | Orange & Espresso | Kyojuro Rengoku (`rengoku`) | `rengoku`, `burnice`, `gilgamesh` |
| `obsidian` | **Obsidian Gold** | Black & Gold | Toji Fushiguro (`toji`) | `toji`, `zani`, `evelyn` |
| `monochrome` | **Phantom Noir** | Black & White | 2B (YoRHa) (`twob`) | `twob`, `jinhsi`, `phainon` |
| `aqua` | **Aqua Reverie** | Cyan & Abyss | The Shorekeeper (`shorekeeper`) | `shorekeeper`, `ruanmei`, `vivian` |
| `citrine` | **Citrine Forge** | Gold & Charcoal | Saber (`saber`) | `saber`, `astra`, `brant` |
| `coralreef` | **Coral Reef** | Coral & Deep Sea | Cha Hae-In (`chahaein`) | `chahaein`, `rin`, `nagi` |
| `prism` | **Prism Pulse** | Rainbow & Ink | Frieren (`frieren`) | `frieren`, `fern`, `sparkle` |
| `verdant` | **Verdant Grove** | Lime & Moss | Chihiro (`chihiro`) | `chihiro`, `kaiju8`, `tengen` |
| `rosegold` | **Rose Gold** | Rose Gold & Ink | Marin Kitagawa (`marin`) | `marin`, `yor`, `emilia` |

- **Upgraded Animation Sequencing & Choreography**:
  - **Monotonic sequence tokens** (`_nextSeq`) eliminate race conditions and stuck card offsets/scales during rapid page or sub-tab switching.
  - **4-stage launch cascade** (`_playLaunchSequence`): Shell rise & expand → Header items horizontal pop → Left rail nav vertical cascade → Active page bento stagger reveal.
  - **Directional header slides** (`Home ↔ Credits ↔ Settings`), elastic squash-and-stretch left-rail active indicator (`22px → 29px → 22px`), theme-switch shell border shimmer pulse, and automatic staggered section reveals on custom `AddPage()` views.
  - **Global speed multiplier** (`Util.setTweenSpeed` / `Window:SetAnimationSpeed(0.5..2.5)`) scales every tween duration and cascade delay consistently.

## Core Highlights (Carried Forward)

- **Ultra-Smooth Silky Motion (`Animations = true`, `Window:SetAnimations(bool)`)**:
  - Smart weak-table active tween cancellation in `Util.tween` so rapid hovers, clicks, toggles, and tab switches glide seamlessly without fighting tweens or jitter.
  - Refined `Quint` / `Exponential` / `Cubic` / `Sine` easing curves (eliminating harsh `Back` overshoot snapping).
  - Framerate-independent inertial dragging (`1 - exp(-dt * k)`) on both the main window and `FloatingDock`.
  - Conflict-free hero & brand portrait slide-in seamlessly blended into calm `RenderStepped` idle floating (`±2.6px` / `±2.2px`), continuous damped bell swing on incoming notifications, and linearly interpolated toast progress bars.
  - Smooth hover/drag thumb scaling (`1.16×` / `1.24×`) and `Drag` fill track interpolation on sliders, plus subtle reveal scaling on dropdown lists.
  - Launch & restore glass pop-in, sliding left-rail active indicator pill (`NavActiveIndicator`), logo tilt, glossy `UIGradient` shimmer sweep on `Load Script`, horizontal slide-in/out `ChatDrawer`, and `Maid`-cleaned `RenderStepped` loop (paused while minimized).
- **Unified Single-Hub Identity (`ShowBrandCard`)**: Replaced misleading multi-hub placeholders (`Phantom Bloom`, `Crimson Lycoris`, `Grand Piece Hub`) with unified `VanadoraHub` feature highlights and supported game modules (`Blox Fruits`, `Anime Defenders`, `Fisch`). Renamed `"Featured Hub"` to `"Hub Overview"` with optional `ShowBrandCard = false` to hide it cleanly and shift `Latest Loaded` up; fixed its primary button so it opens your script page / runs your real loader without overwriting `Latest Loaded` with fake placeholder data.

- **Custom Frameless `V`-Crest Logo & Wordmark (`assets/vanadora_logo.png`, `assets/vanadora_wordmark.png`)**: Transparent cutout (`512×512` PNG) of the sculpted champagne-gold, crimson-coral, and violet diamond `V`-crest emblem floating cleanly with zero borders or frames across the left rail, floating dock, and matching frameless `VANADORA HUB` wordmark, with native `V` fallback in `Icons.lua` and `LogoUrl` override support.
- **Compact Minimal Notification System (`Window:Notify`, `Window:ClearNotifications`)**: Sleek `252×42px` minimal glass toast cards (`0` `CanvasGroup`s) with a `24×24` circular tinted icon/image badge, subtle hairline border (tints on hover), tight 2-line title/body (`11.4px` / `10.1px`), click-to-dismiss + subtle `×`, optional inline `Actions`, max `4` stacked toasts, and a slim `2px` inset draining progress line that pauses on hover. Matching compact `262px` bell notification popover.
- **Real In-Server + Real Cross-Server Global Chat (`ChatDrawer`)**: Four tabs (`Server`, `Global`, `Direct` `/w`, `Players`) with async `TextChatService` `SendAsync`, dynamic `TextChannels.ChildAdded`, legacy `OnMessageDoneFiltering` + `player.Chatted` + `SayMessageRequest` + `Players:Chat`, and a real cross-server `Global` public chat supporting zero-config `ntfy.sh` relay out of the box plus custom REST/Firebase (`GlobalChat.Url`) and WebSocket (`GlobalChat.WebSocket`) backends.
- **Larger Readable Chat Typography**: Widened drawer (`408px`) with default `14.5px` wrapped messages (`+48%` larger), `13px` bold names, `32×32` avatars, `48px` composer bar, and a one-click `A+` (`14.5` / `16.5` / `18.5px`) header switcher (`ChatFontSize` / `Window:SetChatFontSize`).
- **Live `Latest Loaded` Game Detector & Script Loader**: Auto-detects `game.PlaceId` / `game.GameId` via `MarketplaceService:GetProductInfo`, showing real map name, real map icon, `Copy ID`, `Games` registry (`Callback` or `Url`), `Universal` fallback, and **`Unknown`** / **`Unsupported`** / **`Unsupported This Game`** when unlisted.
- **Pure `Frame` Surfaces (`0` `CanvasGroup`s)**: Bright, high-contrast theme-aware surfaces with zero offscreen `CanvasGroup` dimming on mobile or low graphics settings.
- **Redesigned `Your Statistic` Card**: Features an antialiased 3-segment glowing vector donut ring (`assets/stat_ring.png`) with slow rotation and native fallback, `Live` & trend badges, clickable center dial, and 3 interactive bottom metric tiles (`Combat`, `Farm`, `Raids`) with proportional accent bars.
- **100% Real Female Anime & Gacha Artwork (`AnimeArt.lua`)**: 26 vertical transparent PNG hero/brand renders, 6 optional wide splash renders, 16 square thumbnails, and 16 circular avatars across *Zenless Zone Zero*, *Wuthering Waves*, *Honkai: Star Rail*, *Genshin Impact*, *Lycoris Recoil*, *Chainsaw Man*, *Spy x Family*, *Frieren*, *Demon Slayer*, *Re:Zero*, *Bocchi the Rock!*, *Date A Live*, *Darling in the FranXX*, *My Dress-Up Darling*, *Solo Leveling: ARISE*, *Akame ga Kill!*, and *Jujutsu Kaisen*. Supports `Character = "random"`, `RandomAnime = true`, `Window:ShuffleAnime()`, and `AnimeArt.RandomHero()` / `RandomThumb()` / `RandomAvatar()`.
- **Redesigned Close & Minimize System**:
  - Ordered top-bar controls: `Cart`, `Bell`, divider, `Minimize (—)`, and crimson `Close (X)`.
  - In-window close confirmation modal (`Cancel`, `Minimize`, `Unload`) with backdrop click and `Escape` dismissal (`ConfirmOnClose = true` by default).
  - Race-free `SetVisible` with monotonic token and tween cancellation.
  - Draggable bottom-center `FloatingDock` (clear of Roblox's topbar CoreGui) with viewport clamping, drag-vs-click threshold, active toggle count pill, dedicated expand button, and dedicated close (`X`) button.

## Window Options & API

```lua
local Window = VanadoraHub:CreateWindow({
	Title = "VanadoraHub",
	Theme = "crimson", -- any of 14 keys in Theme.Order (default "burgundy")
	Accent = nil, -- optional Color3 or "#RRGGBB" accent override
	ThemeSyncAnime = true, -- auto-sync female anime character to active theme
	Font = "gotham", -- any key in Theme.FontPresets
	CustomFont = "", -- rbxassetid://, rbxasset://, Enum name, or .ttf/.otf HTTPS URL
	FontWeight = "Regular", -- "Regular" | "Medium" | "SemiBold" | "Bold" | "Heavy"
	FontSizeOffset = 0, -- -2..+4 px global text offset
	AnimationSpeed = 1.0, -- 0.5..2.5 global tween & cascade speed
	CornerScale = 1.0, -- 0.4..1.45 border radius multiplier
	Transparency = 0, -- 0..0.35 surface glass alpha
	ConfigFolder = "VanadoraHub/configs",
	IncludeUIInConfig = true,
	Credits = { BannerTitle = "...", BannerSubtitle = "...", Members = {}, Socials = {} },
	IconPack = "solar", -- "solar" | "lucide" | "craft" | "geist" | "sfsymbols" | "gravity"
	ToggleKey = Enum.KeyCode.RightShift,
	ConfirmOnClose = true,
	DockPosition = "bottom", -- "bottom" | "bottom-left" | "bottom-right" | "top" | UDim2
	RandomAnime = false,
	DirectUrlImages = false,
	PreloadImages = true,
	BrandCard = {
		SectionTitle = "Hub Overview",
		Badge = "OFFICIAL SUITE",
		Version = "v1.2",
		Title = "VanadoraHub",
		Subtitle = "Fast, clean multi-game Roblox automation.",
		Character = "miyabi", -- any AnimeArt.HeroPresets key or "random"
		Image = nil, -- optional custom HTTPS URL or rbxassetid://
		UseWordmark = true,
		WordmarkUrl = nil,
		PrimaryLabel = "Launch Hub",
		SecondaryLabel = "Shuffle",
		ShowShuffle = true,
		Callback = function() end,
	},
	OnClose = function(win) end,
})
```

### Window Methods

| Method | Description |
| --- | --- |
| `Window:AddPage(cfg)` | Adds a tabbed page on the left icon rail (`section:AddToggle`, `AddSlider`, `AddDropdown`, `AddButton`, `AddInput`, `AddCheckbox`, `AddKeybind`, `AddStatusBadge`, `AddParagraph`, `AddLabel`) |
| `Window:SetBrandCard(patch)` | Updates the single wide brand card and character render |
| `Window:ShuffleAnime()` | Swaps both the brand card and active hero slide to random anime girl renders |
| `Window:SetHeroSlide(index)` | Switches the active hero carousel slide |
| `Window:SetGreeting(prefix, userName)` | Updates the top-bar greeting |
| `Window:SetLastLoaded(patch)` | Updates title, tag, status, progress (`0..1`), thumb, image, size/time, or playing state |
| `Window:RegisterGame(spec, entry)` | Registers a supported `PlaceId`, `PlaceIds`, or `GameId` script loader (`Callback` or `Url`) |
| `Window:DetectCurrentGame()` | Detects the current map via `MarketplaceService` and refreshes `Latest Loaded` (`Unknown` / `Unsupported This Game` when unlisted) |
| `Window:LoadCurrentGame(force)` | Executes the matched game entry or `Universal` fallback and animates loader progress |
| `Window:GetCurrentGameInfo()` | Returns `{ PlaceId, GameId, Name, Icon, Supported, Entry, Status }` |
| `Window:OpenChat(player, tab)` / `CloseChat()` / `ToggleChat()` | Opens or closes the docked chat drawer (`"server"`, `"global"`, `"dm"`, or `"players"`) |
| `Window:PushChatMessage(msg)` | Appends a custom or system message to the in-UI chat feed |
| `Window:SetChatFontSize(px)` | Sets chat message text size live (`11..22`, default `14.5`) |
| `Window:RefreshGlobalChat(notify)` / `SetGlobalChatRoom(room)` | Polls the cross-server global chat endpoint or switches public room |
| `Window:Notify(cfg)` / `ClearNotifications()` | Shows a glowing hover-pausing toast (`Type`, `Tag`, `Icon`, `Image`, `Actions`, `OnClick`, `Duration`) or clears all notifications |
| `Window:SetStatistic(total, label, values)` | Updates center stat readout, item values, and proportional tile bars |
| `Window:Minimize(instant)` / `Window:Restore(instant)` | Hides to or restores from the bottom floating dock |
| `Window:RequestClose()` / `Window:DismissCloseModal(instant)` | Opens or closes the close confirmation modal |
| `Window:Close(force)` / `Window:Unload()` / `Window:Destroy()` | Fires `OnClose`, stops all loops, and removes the UI |
| `Window:SaveConfig(includeUI)` / `LoadConfig(json)` / `ResetConfig()` | Serializes and restores flags (plus optional `__vh_ui` appearance block) |
| `Window:ListConfigs()` / `SaveNamedConfig(name)` / `LoadNamedConfig(name)` / `DeleteNamedConfig(name)` | Manages named JSON config profiles on executor FS (with session-memory fallback) |
| `Window:SetAutoLoadConfig(name)` / `GetAutoLoadConfig()` | Pins or queries the profile automatically loaded on window creation |
| `Window:SetTheme(nameOrTable, opts)` / `GetThemes()` | Smoothly re-themes the entire live UI and swaps to the matching anime character |
| `Window:SetAccent(color3OrHex)` / `SetThemeSyncAnime(bool)` | Overrides primary highlight color live or toggles theme↔character auto-sync |
| `Window:SetFont(key, weight)` / `SetCustomFont(spec, weight)` / `SetFontWeight(w)` / `SetFontSizeOffset(px)` | Applies preset or custom fonts (`rbxassetid://`, `rbxasset://`, Enum, `.ttf`/`.otf` URL) globally |
| `Window:SetScale(s)` / `SetWindowSize(w, h)` / `SetCornerScale(m)` / `SetTransparency(a)` | Resizes, scales, rounds, or adjusts glass transparency live (`0` `CanvasGroup`s) |
| `Window:SetDockPosition(pos)` / `SetShowBrandCard(bool)` / `SetIconPack(pack)` | Adjusts minimized dock anchor, overview banner visibility, and icon pack |
| `Window:SetAnimationSpeed(mult)` / `ReplayEntrance()` | Scales global tween/stagger speed (`0.5×–2.5×`) or replays the launch cascade |
| `Window:OpenCredits()` / `SetCredits(cfg)` / `OpenSettings(tab)` | Opens or configures the header `Credits` & `Settings` (`themes`/`config`/`font`/`size`/`general`) views |
| `Window:AddLoop(id, interval, fn)` / `BindToggleLoop(toggle, interval, fn)` | Managed background loops cleaned up automatically on unload |
| `Window:PreloadAllAssets(opts)` / `Window:GetPreloadStatus()` | Triggers or queries concurrent startup preloading of all transparent PNG assets & preset fonts |

### Static Helpers

- `VanadoraHub:SetIconPack(pack)`
- `VanadoraHub:SetDirectUrlMode(enabled)`
- `VanadoraHub:ClearImageCache()`
- `VanadoraHub.AnimeArt.{RandomHero, RandomThumb, RandomAvatar, ListHeroes, SetHero, SetCard, SetThumb, SetAvatar, PreloadAll, PreloadDefaults}`
- `VanadoraHub.GetProfile()` / `VanadoraHub:SetProfile(key)` / `VanadoraHub.GetProfileList()`
- `VanadoraHub.Theme.{ChromeColors, Profiles, ProfileOrder, IsProfile, GetProfile, BuildChrome, ResolveChrome, WithProfile, ExportChrome, AuditProfiles, ApplyAA, ApplyAllAA, RepairedOnLoad}`
- `VanadoraHub.Extras.{ChromeKeys, GetProfile, ListProfiles, ExportChrome, AuditProfiles}`

## Distribution Files

Core runtime modules (`Bundle.lua`, `Library.lua`, `Elements.lua`, `Util.lua`) are shipped as **protected, single-line, executor-safe Luau builds (`v5.2` — flat `setmetatable` Rolling-Keyed CFF BST architecture + Live **Quad-BST** SoA micro-VM (4 dispatchers, 3 chained self-mods, dual 32-bit salts) + Affine Numeric Slots + register-unrolled `ForgeCipher-4` + unrolled `ShardVault` + `Anti-Tamper v5.2`)** with **`0` raw numeric byte arrays (`>= 12` elems)**, **`0` decimal/hex escapes (`0` backslashes `\\` across all 4 files)**, **`0` LCG constants (`1013904223`/`1664525`/`214013`/`2531011`/`43395`)**, **`0` plaintext runtime type literals**, **`0` static auxiliary slots (`pv`/`Hv`/`uv`)**, **`0` plaintext `slotDir` tables**, **`0` static `nextSid` transitions**, runtime-derived `GF(2^8)` Fermat (`x^254`) algebraic S-Boxes, `4×4` Hill PCBC + `ForgeFeistel-128` + `WhiteBox-SPN` + `ForgeSponge-256` 128-bit MAC, non-Base **`ShardVault`** pure-ASCII Mixed-Radix `[83,85,86,87,88]` shards + decoy shards, **3-way key entanglement** (`AT v5.2` accumulator × both Quad-BST SoA salts → rolling `o._st` + 256-bit `masterKey` + tail call), 48 scattered stdlib slots, 8 real CFF steps interleaved with 46 decoy BST state methods, cooperative frame yielding on executor threads, and **22 zero-yield Delta-proxy-safe & Roblox-Studio-safe (zero-`loadstring`) checks finished by a double `GF(2^8)` Fermat finalizer on two independent irreducible polynomials**. Data/catalog and demo modules (`Theme.lua`, `Extras.lua`, `Icons.lua`, `AnimeArt.lua`, `Example.client.lua`) remain editable plain Luau source.

### File Sizes (v1.8.2 — Protected Core Build `ForgeFuscator v6.0-beta` CFF `Quad-BST SoA` + `ForgeCipher-4` + `ShardVault`)

| File | Size | Type | Contents |
| --- | --- | --- | --- |
| `Theme.lua` | 52,845 B | Plain | 20 anime-paired palettes (6 Theme Pack v2 + 14 legacy, all WCAG AA `>= 4.5:1`), `Theme.PackKeys`/`IsPack`/`ContrastRatio`/`Audit`/`Export`/`Import`/`Shuffled`, `Theme.Fonts`/`FontPresets`/`FontWeights`/`WindowSizes`/`Radius`/`Tween`, **`v1.8.2` chrome layer** (`ChromeColors` 14 derived depth colours, 8 `Profiles`, `ResolveChrome`/`WithProfile`/`ExportChrome`/`AuditProfiles`, idempotent `ApplyAllAA` self-heal), fonts & easing curves |
| `Extras.lua` | 14,026 B | Plain | Zero-dependency helper API **`v1.8.2`** (`ContrastRatio`, `ToHex`, `IsHex`, `ScaleToLum`, `EnsureAA`, `AuditAll`, `Export`/`Import`, `Shuffled`, `Diagnostics` **+ `ChromeKeys`, `GetProfile`, `ListProfiles`, `ExportChrome`, `AuditProfiles`**) mirroring the encrypted hook's colour math |
| `Util.lua` | 239,031 B | Protected (`v6.0-beta` CFF `Quad-BST SoA` + `FC4` + `ShardVault`) | Instance helpers (`GF` poly per build, `132` table entries, `20` real + `3` decoy blobs, `70` real + `25` decoy shards, `0` leaks), `pngHasAlpha`, throttled `preloadImages` (`cap=10, concurrency=2, preloadGPU=false` default) & `preloadFonts` (`concurrency=1`), no-poison retry cache |
| `Elements.lua` | 199,583 B | Protected (`v6.0-beta` CFF `Quad-BST SoA` + `FC4` + `ShardVault`) | UI controls (`135` table entries, `20` real + `3` decoy blobs, `70` real + `25` decoy shards, `0` leaks — `Toggle`, `Slider`, `Dropdown`, `Button`, `Input`, `Checkbox`, `Keybind`, etc.) |
| `Library.lua` | 601,604 B | Protected (`v6.0-beta` CFF `Quad-BST SoA` + `FC4` + `ShardVault`) | Core window (`136` table entries, `20` real + `3` decoy blobs, `94` real + `41` decoy shards, `0` leaks), Loading Screen v2.0, encrypted anti-lag preloader wrapper + live event-driven **Auto-Contrast Guard** |
| `Bundle.lua` | 791,612 B | Protected (`v6.0-beta` CFF `Quad-BST SoA` + `FC4` + `ShardVault`) | Standalone single-file bundle combining all 6 library modules (`137` table entries, `20` real + `3` decoy blobs, `94` real + `41` decoy shards, `0` leaks), cooperative frame yielding (executor only), anti-lag cap + live **Auto-Contrast Guard** + injected AA repair hook |
| `Icons.lua` | 20,237 B | Plain | `Solar` + `Lucide` icon pack tables |
| `AnimeArt.lua` | 45,564 B | Plain | 66 `HeroPresets` + theme character art mappings |
| `Example.client.lua` | 22,661 B | Plain | Full demo (20 themes + Theme Pack v2 sweep, WCAG audit, palette export **and the `v1.8.2` Style Lab: mood-profile sweep, chrome-profile dropdown, 48-colour chrome export**) |

Verified under official Luau `0.744` (`luau-compile --binary` `8/8`) and end-to-end execution: standalone `Bundle.lua` boots clean (`Version 1.6.1`, `20/20` presets in `Theme.Order`, `20/20` `Theme.Audit()` pass, `Extras 1.7.0` / `PackVersion 2` / `6` pack keys), all 20 palettes render **AA-compliant hero ramps** (`5.25:1` – `7.84:1`, no preset collapses to black), the hook's `_repair()` heals every legacy preset that used to sit at `3.54:1`, **`7/7` spoofed stdlib hooks BLOCKED** (`buffer.writei16`, forged metamethods, `table.insert`, `string.rep`, `buffer.writeu32`, `bit32.bxor`, `table.concat`) while a clean baseline still boots, **`40/40` `v40` + `34/34` `v33` Node security tests**, **`security-audit.js` 5/5 (`score=1`)** across `default`/`executor`/`safe`/`maximum`/`fortress`, and zero-exposure static audit (`0` big arrays, `0` escapes/backslashes, `0` LCG, `0` type literals, `0` static aux slots, `0` `slotDir` tables, `0` static `nextSid` transitions, `0` plaintext hook strings).

Re-encryption is reproducible: `node tools/reencrypt-cores.js` rebuilds all four cores from the pristine `[v3.2]` sources with `tools/vh-hook.template.lua` injected as `postReturnHookLua`, running `4` anti-leak guards (v3.2 tail marker, hook string literals, big numeric arrays, escape runs) before any file is written.

## License & Credits

- Licensed under the **MIT License** (`LICENSE`, `Copyright (c) 2026 z-7z`).
- Embedded vector icon asset IDs sourced from [Footagesus/Icons](https://github.com/Footagesus/Icons) (MIT): **Solar** icons (CC BY 4.0) and **Lucide** icons (ISC).
- Typography wordmark rendered with **Cinzel** (SIL Open Font License 1.1).
