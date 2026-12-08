# VanadoraHub v1.6.1

A standalone, executor-ready Roblox UI library with a sleek bento dashboard aesthetic, side-by-side header **Credits** & **Settings** tabs, **14 color themes paired with 46 iconic transparent PNG anime character cutouts (zero opaque backgrounds)**, a **3-stage pre-launch Loading Screen (`Download Assets` → `Download Files` → `Decrypt Files`)**, **up-front concurrent asset & font preloading**, **zero-lag pooled `Heartbeat` theme switching**, live **Custom Font** & preset font engine, file-backed **Config** profile manager, live **Size / Glass / Roundness** controls, choreographed zero-`CanvasGroup` animations, bespoke frameless winged `V`-crest logo & wordmark, modernized hover-pausing notifications with actions, automatic live game detection & script loader (`Latest Loaded`), real in-server (`TextChatService` + legacy) & cross-server global public chat drawer, [Footagesus/Icons](https://github.com/Footagesus/Icons) (`Solar` + `Lucide`), and universal `getcustomasset` PNG-enforced caching.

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
- **3-Stage Pre-Launch Loading Screen (`LoadingScreen = true` by default)**:
  - Runs asynchronously inside a yieldable `task.spawn` worker (zero `thread is not yieldable` risk on Delta/executors) with zero `CanvasGroup`s, smooth `stat_ring` spinner, theme-synced gradients, responsive mobile `UIScale` + Topbar inset, and animated progress bar:
    1. **`Download Assets`** — concurrent preload of brand logos, active & all 14 theme anime portraits, and fonts with live `done / total` progress counter + smart timeout fallback so slow networks never hang.
    2. **`Download Files`** — creates/verifies local cache folders (`VanadoraHub/`, `assets`, `configs`, `fonts`) and downloads optional `config.LoadingFiles` entries (`{ Name, Url, SavePath }`).
    3. **`Decrypt Files`** — verifies theme palettes, icon packs, character catalog, and computes layout scale & `NavActiveIndicator` offset before smoothly revealing the main window (plus `Window:IsLoading()`, `Window:DismissLoading(instant)`, and `config.OnLoaded(win)`).
  - Non-blocking builder UX: `CreateWindow()` returns immediately so `AddPage()` / `AddSection()` / controls build cleanly behind the loader while assets download.
- **Curated Iconic Anime Character Catalog (`46` 100% Transparent PNG Cutouts — zero backgrounds)**:
  - Replaced filler/duplicate portraits with iconic official transparent PNG cutouts paired to all 14 themes: **Kurumi Tokisaki**, **Ryomen Sukuna**, **Satoru Gojo**, **Toji Fushiguro**, **Sung Jin-Woo**, **Roronoa Zoro**, **Monkey D. Luffy**, **Shanks**, **Zero Two**, **Esdeath**, **2B (YoRHa)**, **Kyojuro Rengoku**, **Tengen Uzui**, **Ai Hoshino**, **Marin Kitagawa**, **Raiden Shogun**, **Yae Miko**, **Xiao**, **Furina**, **Hu Tao**, **Ganyu**, **Arlecchino**, **Camellya**, **Changli**, **Yinlin**, **Carlotta**, **Shorekeeper**, **Jinhsi**, **Jiyan**, **Cantarella**, **Zani**, **Phrolova**, **Cartethyia**, **Makima**, **Power**, **Reze**, **Yor Forger**, **Frieren**, **Fern**, **Shinobu Kocho**, **Mitsuri Kanroji**, **Acheron**, **Kafka**, **Rem**, **Cha Hae-In**, and **Hoshimi Miyabi** (with `AnimeArt.LegacyAliases` keeping old character keys working seamlessly).
- **Upgraded Core Protection (`v2.8` PV28 Proto-Vault + Anti-AI Polymorphic VM + 3-Stage Bootstraps + Anti-Tamper v3)**:
  - **Lazy On-Demand Per-Proto Bytecode Encryption & Immediate Re-Zeroing (`PV28`):** after `loadstring(Bundle)()`, **`98.5%` of functions (`715 / 726` protos)**, **`87.2%` of bytecode (`330,894 / 379,644 B`)**, and **`44.9%` of strings (`1,509 / 3,360`)** remain encrypted & locked in memory. Each proto decrypts only upon first actual invocation, immediately wipes its encrypted & staging buffers (`buffer.fill(..., 0)`), and strips the standard Luau magic byte (`14`) in favor of a per-build random magic byte.
  - **Execution-Path Parent `opsum` Key Chaining:** `725 / 725` (`100%`) of child protos are cryptographically bound to the runtime `opsum` hash of their exact unmodified parent proto (propagated on `NEWCLOSURE`/`DUPCLOSURE` without decrypting children).
  - **Full 32-bit Instruction & `aux` Word Per-Proto Per-PC Scrambling:** scrambles opcode + all operand fields (`A/B/C/D/E`) and `aux` words by `(protoId, pc)` on top of the 256-byte opcode bijection.
  - **Anti-AI / Anti-Extraction Polymorphic VM:** shuffles all `85` top-level `if/elseif` opcode dispatch branches per build, injects **`18` realistic decoy opcode handlers** (`103` total shuffled branches), hides the `90`-entry opmode table `N` behind Custom XOR, eliminates all static VM tags (`S1..S3`, `B1..B7`, `stack overflow`, `opsum * 97`, `task.wait()`), injects all 5 vault subkeys dynamically from the runtime-derived AEAD key (never embedded in the VM source), and wraps hidden VM loading with decoy `loadstring` chaff calls so naive `loadstring` dumpers capture fake VM code.
  - Preserves **3-stage polymorphic one-shot Bootstraps** (fixed `bit32.extract` bounds `field + width <= 32`), selective sensitive-layer **Custom XOR** (`baseEnvelope: false`), `0` `L1_LL1` barcode identifiers, `0` leading `--` comments, `0` `task.wait()` inside VM (`thread is not yieldable`-safe on Delta), and **Anti-Tamper v3** (`10/10` adversarial attacks rejected with opaque 2-char hex codes).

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

Core runtime modules (`Bundle.lua`, `Library.lua`, `Elements.lua`, `Util.lua`) are shipped as **protected, single-line, executor-safe Luau builds (`v2.8` PV28 Proto-Vault) with lazy on-demand per-function/per-string encryption, execution-path parent `opsum` key chaining, full 32-bit instruction/aux scrambling, shuffled 103-branch anti-AI polymorphic VM (with 18 decoy handlers & decoy `loadstring` chaff), 3-stage polymorphic one-shot Bootstraps, selective Custom XOR on sensitive layers, and Key-Entangled Anti-Tamper v3** (no full-file Base64 envelope, zero `L1_LL1` barcode identifiers, zero leading `--` header comments, zero `CanvasGroup` usage, zero `task.wait()` inside VM dispatch). Data/catalog and demo modules (`Theme.lua`, `Icons.lua`, `AnimeArt.lua`, `Example.client.lua`) remain editable plain Luau source.

### File Sizes (v1.6.1 — Protected Core Build v2.8 Proto-Vault)

| File | Size | Format | Role |
| --- | ---: | :---: | --- |
| `Theme.lua` | 25,569 B | Plain | 14 anime-paired palettes, font presets, weights, window size presets & easing curves |
| `Util.lua` | 190,788 B | Protected (`v2.8` PV28 + Custom XOR) | Instance helpers, concurrent `PreloadImages`/`PreloadFonts` worker pool, `getgenv()` fallback, no-poison retry cache, PNG-enforced Fandom scaling, speed-scaled tweens, FS + memory fallback, custom font loader |
| `Icons.lua` | 20,237 B | Plain | Solar & Lucide vector icon packs + fallback emblem |
| `AnimeArt.lua` | 39,683 B | Plain | 46 iconic 100% transparent PNG anime cutouts + `LegacyAliases` + `ThemeCharacters` 14-theme pairing + `PreloadAll` |
| `Elements.lua` | 174,537 B | Protected (`v2.8` PV28 + Custom XOR) | UI controls (`Toggle`, `Slider`, `Dropdown`, `Button`, `Input`, `Checkbox`, `Keybind`, etc.) with soft strokes & live theme callbacks |
| `Library.lua` | 601,084 B | Protected (`v2.8` PV28 + Custom XOR) | Core window, 3-stage Loading Screen (`Download Assets` / `Download Files` / `Decrypt Files`), pooled `Heartbeat` theme engine, `NavActiveIndicator` layout calc, mobile Topbar safe-area inset |
| `Bundle.lua` | 858,991 B | Protected (`v2.8` PV28 + Custom XOR) | Standalone single-file bundle combining all 6 library modules (`726`+ independently encrypted protos, lazy encrypted strings) |
| `Example.client.lua` | 17,707 B | Plain | Interactive demo with `?t=` cache-busting loader & 3-stage Loading Screen enabled |
| **Total (`.lua`)** | **1,928,596 B** | — | — |

Verified under official Luau `0.744` (`luau-compile --binary` check `8/8`) and end-to-end execution across standalone `Bundle.lua` (`0.787s` load, `0.406s` `CreateWindow`, `0.618s` 14-theme switch, 3-stage Loading Screen + `OnLoaded` + auto-reveal verified, `NavActiveIndicator` `Y = 101 / 151 / 201` + `Settings` hide, mobile `844×390` `58px` Topbar clearance `62.0px`, live `SetTheme("cyber")` hover check), Delta non-yieldable proxy-env simulation (`3` `loadstring` calls with `705 B` & `900 B` decoys wrapping the shuffled VM, `0` yields), modular 6-file `require()` (`0.670s` load, `46` characters + `LegacyAliases` verified), `Example.client.lua` (`1.502s` total, `z-7z/VanadoraHub` cache-busted URL verified, `0` `CanvasGroup`s, clean `env`, intact `_G` sentinel), PV28 memory-lock audit (**`715/726` protos (`98.5%`)**, **`330,894/379,644 B` (`87.2%`)**, **`1,509/3,360` strings (`44.9%`)** still encrypted after load, **`725/725` parent-chained**), and **10/10 adversarial Anti-Tamper checks** (all rejected with opaque 2-char hex codes: `47`, `3d`, `3d`, `3d`, `3d`, `3c`, `3c`, `db`, `ad`, `fe`).

## License & Credits

- Licensed under the **MIT License** (`LICENSE`, `Copyright (c) 2026 z-7z`).
- Embedded vector icon asset IDs sourced from [Footagesus/Icons](https://github.com/Footagesus/Icons) (MIT): **Solar** icons (CC BY 4.0) and **Lucide** icons (ISC).
- Typography wordmark rendered with **Cinzel** (SIL Open Font License 1.1).
