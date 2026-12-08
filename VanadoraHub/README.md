# VanadoraHub v1.6.1

A standalone, executor-ready Roblox UI library with a sleek bento dashboard aesthetic, side-by-side header **Credits** & **Settings** tabs, **14 color themes paired with matching transparent PNG female anime character cutouts (zero opaque backgrounds)**, **up-front concurrent asset & font preloading**, **zero-lag pooled `Heartbeat` theme switching**, live **Custom Font** & preset font engine, file-backed **Config** profile manager, live **Size / Glass / Roundness** controls, choreographed zero-`CanvasGroup` animations, bespoke frameless winged `V`-crest logo & wordmark, modernized hover-pausing notifications with actions, automatic live game detection & script loader (`Latest Loaded`), real in-server (`TextChatService` + legacy) & cross-server global public chat drawer, [Footagesus/Icons](https://github.com/Footagesus/Icons) (`Solar` + `Lucide`), and universal `getcustomasset` PNG-enforced caching.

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
	Theme = "crimson", -- Red & Black (auto-pairs Kurumi Tokisaki)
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

## What's New in v1.6.1

- **Lag-Free Theme, Accent, Font & Settings Switching (`~2.25 ms/theme`, `0` runtime `GetDescendants()` scans)**:
  - **Cached binding registries**: theme bindings, text objects, `UICorner`s, and glass frames are indexed once on creation and maintained incrementally via `DescendantAdded` (`0` full-tree `GetDescendants()` scans during theme/accent/font/corner/glass changes).
  - **Single pooled `Heartbeat` color interpolator**: replaces hundreds of simultaneous `TweenService:Create()` calls per theme click with one CubicOut `Color3:Lerp` loop covering only visible elements (hidden pages & `UIGradient`s update instantly in O(1); rapid theme clicks smoothly redirect in place with `0` leaked connections). Reduces tween spawns across all 14 themes from thousands to **14** (1 border shimmer pulse per switch).
  - **In-place Settings updates & deferred offscreen renders**: clicking a theme, accent, font, weight, or size offset updates active strokes/pills in place (`_syncThemeCardIndicators` / `_syncFontTabIndicators`) instead of destroying and rebuilding 280+ Instances. Offscreen `Home` artwork and `Credits` updates defer until navigation (`_homeArtDirty`, `_creditsDirty`).
- **Preload Everything Up Front (`AnimeArt.PreloadAll`, `Util.preloadImages`, `Util.preloadFonts`)**:
  - Startup launches a concurrency-capped worker pool (`6` parallel downloads) prioritizing brand vectors and the active theme first, then caching **all 14 `ThemeCharacters`**, thumbnails, avatars, and extra portraits together (`57` unique PNG URLs), warming GPU textures and all `14` preset font families via batched `ContentProvider:PreloadAsync`.
  - Requests scaled `680px` PNGs from Fandom CDN (5×–8× smaller & faster) while verifying the `\137PNG` magic header and automatically falling back to `?format=original` if a CDN serves WebP — plus a fresh `v161_` disk cache prefix so stale opaque images are never reused.
  - Added `Window:PreloadAllAssets(opts)`, `Window:GetPreloadStatus()`, `Util.isImageCached(url)`, and `Util.getPreloadStatus()`.
- **100% Transparent PNG Anime Character Cutouts (Zero Backgrounds, Zero `.jpg`)**:
  - Replaced all 16 opaque/splash/wish/screenshot/`.jpg` entries with verified `truecolour-alpha` / official cutout PNGs: `rem` (`Rem_Anime_Season_3_Design.png`), `emilia` (`Emilia_Anime_Season_3_Design.png`), `bocchi` (`Hitori_Gotoh_Character_Design_2.png`), `chahaein` (`Cha_Hae-In_Anime.png`), `acheron`/`kafka`/`firefly`/`sparkle`/`robin` (`Character_*_Portrait.png`), `arlecchino` (`Arlecchino_Portrait.png`), `changli`/`camellya` (`*_Full_Sprite.png`), `zerotwo` (`Zero_Two_Combat_Suit.png`), `marin` (`Marin_Kitagawa_Anime_Infobox.png`), `kurumi` (`Charakurumi4_0.png`), and `esdeath` (`Esdeath.png`).
  - Added **6 additional transparent ZZZ Agent PNG cutouts** (`anby`, `rina`, `yanagi`, `caesar`, `trigger`, `qingyi`) for `35` total `PortraitKeys` in `ShuffleAnime()`.
- **UI Polish & Live Roblox Fixes (Soft Borders, Rail Indicator, Safe Area & Live Theme Colors)**:
  - **Softer, cleaner `UIStroke` borders across the entire UI**: reduced decorative stroke weight and opacity across `Library.lua` and `Elements.lua` (`Shell` `0.85px / 0.80`, rails & section cards `0.75px / 0.88`, control rows `0.75px / 0.90` with subtle `0.68` hover, Home/Settings/Credits cards & pills `0.75px / 0.82–0.90`, dashed outlines `0.85px / 0.72–0.76`) while keeping functional rings intact (`fallbackRing`, status dot cutout rings, slider thumb, and active selection indicators).
  - **Fixed `NavActiveIndicator` stuck at `Y = 0` above the brand logo**: `SelectPage()` now calculates exact indicator `Y` coordinates via `Window:_computeRailIndicatorY(id)` from visible button `LayoutOrder` instead of reading `nb.btn.Position.Y.Offset` (which Roblox `UIListLayout` always reports as `0`). Automatically shifts when buttons are hidden and hides cleanly on `Settings`/`Credits`.
  - **Mobile Roblox Topbar safe-area inset**: `updateScale()` now reads `GuiService:GetGuiInset()` so the top-left corner clears the Roblox chat/menu Topbar on compact viewports without shifting desktop centering or overriding manual window dragging (`_userDragged`).
  - **Live theme color callbacks & `Deferred` signal guard**: updated `Elements.lua` and `Library.lua` hover/leave/value callbacks to read live `Window.Colors` (fixing rows reverting to the previous theme on touch/hover after `SetTheme()`), added `_prevPaletteLookup` fallback in `_initDynamicStyleBinder()` for `SignalBehavior = Deferred`, and synced active rail icon/glow colors on every theme change.
- **Upgraded Core Protection (`v2.7` Turbo — 3-Stage Polymorphic Bootstraps + Key-Entangled Anti-Tamper v3 + Randomized VM Dispatch)**:
  - Preserves selective sensitive-layer Custom XOR (`baseEnvelope: false`, hidden Bytecode VM, `0` `L1_LL1` barcode identifiers, `0` leading `--` comments) and removes all legacy v1.x Anti-Tamper & VM fingerprints (`stack overflow`, fixed `opsum * 97`, fixed `(ao*173+97)%509` opcode formula, `305419896`, `task.wait()` hook surface, fixed `4096` budget, plaintext error strings).
  - **3-Stage Polymorphic One-Shot Bootstrap Pipeline (`Stage 0 → Stage 1 → Stage 2`):** shuffles stage definitions & check order per build, adds a decoy trap gate, resolves sensitive API names (`os.clock`, `getmetatable`, `debug`, `setfenv`) via inline Custom XOR, locks each handoff behind a one-shot 31-bit nonce gate (wiping closures immediately after unlock), and mathematically entangles a 32-bit runtime seal (`bs1`) directly into both the **Key Ratchet** and the **Key-Derivation Circuit (`verifier(bs1)`)** — so stripping or NOPing Stage 0/1 silently corrupts the 256-bit `ChaCha20-Poly1305` payload key.
  - **Hardened Anti-Tamper v3 & Per-Build Polymorphic VM:** detects `rawequal` spoofing, library metatable spies (`buffer`/`bit32`/`table`/`math`), callable-table proxy hooks, `pcall` error-swallowing, behavioral `buffer`/`bit32`/`string` tampering (entangled straight into Guard Shard `pen` masks), clock slowdowns & rewinds, and randomizes the VM opcode affine formula `(ao * M + B) % P`, seeded positional XOR-poly `opsum` hash, check budget, and `ao = false` loop-poisoning with unique opaque 2-char hex error codes per build (plus one-shot nonce-sealed lazy O(1) Custom XOR string-pool gate, Dual Poly-XOR MAC API Vault, per-blob `u16` tags, and dual rolling chunk digests).
  - **Same `Turbo` load speed (`0.526s` standalone `Bundle.lua`, `-18.9%` smaller than `v2.5`, faster in-game loops with `task.wait()` removed from VM dispatch).**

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
- **14 Color Themes Paired with Matching Female Anime Characters** (`Theme.Order` / `AnimeArt.ThemeCharacters`):

| Key | Display Name | Palette | Primary Character | Hero Rotation |
| --- | --- | --- | --- | --- |
| `crimson` | **Crimson Noir** | Red & Black | Kurumi Tokisaki (`kurumi`) | `kurumi`, `ellen`, `arlecchino` |
| `bloodmoon` | **Blood & Onyx** | Black & Ruby | Ellen Joe (`ellen`) | `ellen`, `yor`, `jane` |
| `burgundy` | **Burgundy Velvet** | Burgundy & Coral | Hoshimi Miyabi (`miyabi`) | `ellen`, `astra`, `chisato` |
| `scarlet` | **Scarlet Rose** | Scarlet & Cream | Chisato Nishikigi (`chisato`) | `chisato`, `makima`, `sparkle` |
| `sakura` | **Sakura Bloom** | Pink & Rose Noir | Mitsuri Kanroji (`mitsuri`) | `mitsuri`, `bocchi`, `nicole` |
| `amethyst` | **Violet Eclipse** | Purple & Black | Acheron (`acheron`) | `acheron`, `kafka`, `vivian` |
| `lavender` | **Butterfly Lilac** | Lilac & Twilight | Shinobu Kocho (`shinobu`) | `shinobu`, `fern`, `robin` |
| `midnight` | **Sapphire Night** | Blue & Navy | Rem (`rem`) | `rem`, `takina`, `zhuyuan` |
| `cyber` | **Cyber Cyan** | Cyan & Dark Slate | Zhu Yuan (`zhuyuan`) | `zhuyuan`, `miyabi`, `rem` |
| `frost` | **Silver Frost** | Ice Blue & Silver | Frieren (`frieren`) | `frieren`, `emilia`, `robin` |
| `emerald` | **Emerald Jade** | Green & Forest Noir | Firefly (`firefly`) | `firefly`, `reze`, `zhuyuan` |
| `sunset` | **Sunset Flame** | Orange & Espresso | Burnice White (`burnice`) | `burnice`, `nobara`, `power` |
| `obsidian` | **Obsidian Gold** | Black & Gold | Cha Hae-In (`chahaein`) | `chahaein`, `evelyn`, `firefly` |
| `monochrome` | **Phantom Noir** | Black & White | Arlecchino (`arlecchino`) | `arlecchino`, `takina`, `yor` |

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

## Distribution Files

Core runtime modules (`Bundle.lua`, `Library.lua`, `Elements.lua`, `Util.lua`) are shipped as **protected, single-line, executor-safe Luau builds (`v2.7` Turbo) with a 3-stage polymorphic one-shot Bootstrap pipeline, selective Custom XOR encryption on sensitive layers, per-build randomized VM dispatch, and Key-Entangled Anti-Tamper v3** (no full-file Base64 envelope, hidden Bytecode VM, zero `L1_LL1` barcode identifiers, zero leading `--` header comments, zero `CanvasGroup` usage, zero legacy v1.x static signatures). Sensitive layers — Dual Poly-XOR MAC-authenticated API vault, ChaCha20/SHA-256 constant tables, opcode inverse map, rotating key fragments & seal-entangled key-derivation circuits, deduplicated lazy O(1) Custom XOR user string pool with one-shot nonce gate, per-blob `u16`-authenticated header MACs/salts/AADs, randomized ARX state-chain & dual rolling chunk digest tables, 3 key-entangled encrypted guard shards, Anti-Patch/Anti-NOP key ratchet checkpoints, and chunk byte masks — use rolling stateful Custom XOR layered over dual independent `HKDF-SHA256` ChaCha20-Poly1305 AEAD layers (unrolled scalar `buffer.readu32`/`writeu32` engine). Data/catalog and demo modules (`Theme.lua`, `Icons.lua`, `AnimeArt.lua`, `Example.client.lua`) remain editable plain Luau source.

### File Sizes (v1.6.1 — Protected Core Build v2.7 Turbo)

| File | Size | Format | Role |
| --- | ---: | :---: | --- |
| `Theme.lua` | 25,565 B | Plain | 14 anime-paired palettes, font presets, weights, window size presets & easing curves |
| `Util.lua` | 162,029 B | Protected (`v2.7` Custom XOR) | Instance helpers, concurrent `PreloadImages`/`PreloadFonts` worker pool, PNG-enforced Fandom scaling, speed-scaled tweens, FS + memory fallback, custom font loader |
| `Icons.lua` | 20,237 B | Plain | Solar & Lucide vector icon packs + fallback emblem |
| `AnimeArt.lua` | 35,180 B | Plain | 100% transparent PNG female anime cutout catalog (35 portraits) + `ThemeCharacters` 14-theme pairing + `PreloadAll` |
| `Elements.lua` | 153,776 B | Protected (`v2.7` Custom XOR) | UI controls (`Toggle`, `Slider`, `Dropdown`, `Button`, `Input`, `Checkbox`, `Keybind`, etc.) with soft strokes & live theme callbacks |
| `Library.lua` | 394,090 B | Protected (`v2.7` Custom XOR) | Core window, pooled `Heartbeat` theme engine, `NavActiveIndicator` layout calc, mobile Topbar safe-area inset, soft borders, `Settings`/`Credits`/`Home` views |
| `Bundle.lua` | 536,125 B | Protected (`v2.7` Custom XOR) | Standalone single-file bundle combining all 6 library modules (`-18.9%` smaller vs `v2.5`) |
| `Example.client.lua` | 17,312 B | Plain | Interactive demo showcasing VanadoraHub features |
| **Total (`.lua`)** | **1,344,314 B** | — | — |

Verified under official Luau `0.744` (`luau-compile --binary` check `8/8`) and end-to-end execution across standalone `Bundle.lua` (`0.526s` load, `0.275s` `CreateWindow`, `0.407s` 14-theme switch, `NavActiveIndicator` verified at `Y = 101 / 151 / 201` + `Settings`/`Credits` hide, mobile `844×390` `58px` Topbar clearance `62.0px`, live `SetTheme("cyber")` hover check), modular 6-file `require()` (`0.546s` load), and `Example.client.lua` (`1.006s` total, `z-7z/VanadoraHub` URL verified, `0` `CanvasGroup`s, clean `env`, intact `_G` sentinel), plus **10/10 adversarial Anti-Tamper checks** (chunk byte flip `88`, slow clock `78`, rewound clock `78`, `rawequal` true/false spoofing `e1`/`11`, `buffer`/`bit32` metatable spies `62`/`62`, `pcall` error-swallowing `bc`, `buffer.readu32` 1-bit hook `47`, and callable-table proxy `bf` — all rejected with opaque 2-char hex codes).

## License & Credits

- Licensed under the **MIT License** (`LICENSE`, `Copyright (c) 2026 z-7z`).
- Embedded vector icon asset IDs sourced from [Footagesus/Icons](https://github.com/Footagesus/Icons) (MIT): **Solar** icons (CC BY 4.0) and **Lucide** icons (ISC).
- Typography wordmark rendered with **Cinzel** (SIL Open Font License 1.1).
