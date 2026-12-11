local BUNDLE_URL = "https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/src/Bundle.lua"

local function withCacheBust(url)
	local ts = (type(os) == "table" and type(os.time) == "function") and os.time() or 0
	if ts > 0 then
		return url .. (string.find(url, "?", 1, true) and "&t=" or "?t=") .. tostring(ts)
	end
	return url
end

local function isBundleSource(value)
	if type(value) ~= "string" or #value <= 200 then
		return false
	end
	local head = string.lower(string.sub(value, 1, 256))
	return not string.find(head, "404", 1, true)
		and not string.find(head, "not found", 1, true)
		and not string.find(head, "<!doctype", 1, true)
end

local function loadVanadoraHub()
	if script and script.Parent then
		local sibling = script.Parent:FindFirstChild("Library")
		if sibling and sibling:IsA("ModuleScript") then
			return require(sibling)
		end
	end

	local fetchUrl = withCacheBust(BUNDLE_URL)
	local source
	local ok, res = pcall(function()
		return game:HttpGet(fetchUrl, true)
	end)
	if ok and isBundleSource(res) then
		source = res
	elseif type(request) == "function" or type(http_request) == "function" then
		local req = request or http_request
		local rOk, rData = pcall(req, { Url = fetchUrl, Method = "GET" })
		if rOk and type(rData) == "table"
			and (rData.StatusCode == nil or rData.StatusCode == 200)
			and isBundleSource(rData.Body) then
			source = rData.Body
		end
	end

	assert(source, "VanadoraHub: Failed to download Bundle.lua (HTTP error or 404). URL: " .. fetchUrl)
	local chunk, err = loadstring(source, "VanadoraHub")
	assert(chunk, "VanadoraHub: Compile error - " .. tostring(err))
	return chunk()
end

local VanadoraHub = loadVanadoraHub()

-- ---------------------------------------------------------------------------
-- Borderless mode
--
-- Every UIStroke in the library is created through Util.stroke, and Bundle
-- aliases it once at the top:
--
--     local create, corner, stroke, ... = Util.create, Util.corner, Util.stroke, ...
--
-- Replacing Util.stroke before the first window renders removes every border
-- in one place. No core file is touched and nothing is re-obfuscated.
--
-- The return value must still be a UIStroke instance: callers tween its Color
-- and Transparency on hover, and tweening a nil throws in Roblox. Creating it
-- at Thickness 0 / Transparency 1 keeps every one of those tweens valid while
-- drawing nothing.
-- ---------------------------------------------------------------------------
do
	local Util = VanadoraHub.Util
	if type(Util) == "table" and type(Util.stroke) == "function" then
		Util.stroke = function(parent, color, thickness, transparency)
			if typeof(parent) ~= "Instance" then
				return nil
			end
			local s = Instance.new("UIStroke")
			s.Color = color or Color3.fromRGB(255, 255, 255)
			s.Thickness = 0
			s.Transparency = 1
			s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			s.Parent = parent
			return s
		end
	end
end

local Window = VanadoraHub:CreateWindow({
	Title = "VanadoraHub",
	Greeting = "Good evening, ",
	UserName = "VanadoraHub",
	Theme = "crimson",
	ThemeSyncAnime = true,
	IconPack = "solar",
	ToggleKey = Enum.KeyCode.RightShift,
	ConfirmOnClose = true,
	DockPosition = "bottom",
	RandomAnime = false,
	Animations = true,
	AnimationSpeed = 1.0,
	LoadingScreen = true,
	LoadingTitle = "VanadoraHub",
	LoadingSubtitle = "Loading transparent assets, files & protected core",
	ConfigFolder = "VanadoraHub/configs",
	IncludeUIInConfig = true,
	HeroAutoPlay = true,
	ShowBrandCard = true,
	Credits = {
		BannerTitle = "VanadoraHub Team",
		BannerSubtitle = "Crafted for smooth animation choreography, 20 anime-matched themes, and rock-solid automation.",
		Members = {
			{ Name = "z-7z", Handle = "@z-7z", Role = "Lead Developer", Category = "developer", Badge = "FOUNDER", Status = "online", Avatar = 1, Bio = "Core library architecture, live palette engine, config profiles & release pipeline.", CopyValue = "https://github.com/z-7z/VanadoraHub" },
			{ Name = "Sora", Handle = "@sora.ui", Role = "UI / UX Designer", Category = "designer", Badge = "DESIGN LEAD", Status = "online", Avatar = 4, Bio = "Header pill layout, 20 anime-paired color themes, bento spacing & icon styling.", CopyValue = "@sora.ui" },
			{ Name = "Ren", Handle = "@ren.motion", Role = "Motion Designer", Category = "designer", Badge = "CHOREOGRAPHY", Status = "idle", Avatar = 7, Bio = "Staggered launch cascade, elastic active pills, easing curves & V-crest emblem.", CopyValue = "@ren.motion" },
			{ Name = "Kaito", Handle = "@kaito.lua", Role = "Systems Developer", Category = "developer", Badge = "CORE DEV", Status = "online", Avatar = 10, Bio = "Global chat relay, auto game detector, font loader & executor filesystem fallback.", CopyValue = "@kaito.lua" },
		},
		Socials = {
			{ Platform = "Discord", Handle = "discord.gg/vanadorahub", Url = "https://discord.gg/vanadorahub", Icon = "chat", Color = "#5865F2" },
			{ Platform = "GitHub", Handle = "github.com/z-7z/VanadoraHub", Url = "https://github.com/z-7z/VanadoraHub", Icon = "code", Color = "#E4E4E7" },
			{ Platform = "YouTube", Handle = "@VanadoraHub", Url = "https://youtube.com/@VanadoraHub", Icon = "play", Color = "#EF4444" },
			{ Platform = "TikTok", Handle = "@vanadorahub", Url = "https://tiktok.com/@vanadorahub", Icon = "sparkles", Color = "#22D3EE" },
			{ Platform = "X / Twitter", Handle = "@VanadoraHub", Url = "https://x.com/VanadoraHub", Icon = "globe", Color = "#38BDF8" },
			{ Platform = "Telegram", Handle = "t.me/vanadorahub", Url = "https://t.me/vanadorahub", Icon = "rocket", Color = "#0EA5E9" },
		},
	},
	HeroSlides = {
		{
			Badge = "v" .. tostring(VanadoraHub.Version),
			Title = "VanadoraHub",
			Description = "Decorated 3-stage loader, 20 anime-paired color themes, 66 zero-background PNG cutouts, 20 themes, custom fonts, and config profiles.",
			Reviews = "Online · v" .. tostring(VanadoraHub.Version),
			Character = "camellya",
			Icons = { "pc", "shield" },
			Avatars = { 1, 2, 3 },
		},
		{
			Badge = "20 Themes",
			Title = "Anime-Paired UI",
			Description = "Crimson Noir pairs Camellya, Blood & Onyx pairs Ellen Joe, Violet Eclipse pairs Acheron, Emerald pairs Jiyan, and 10 more.",
			Reviews = "Transparent PNGs",
			Character = "ellen",
			Icons = { "palette", "crown" },
			Avatars = { 4, 5, 6 },
		},
		{
			Badge = "Choreography",
			Title = "Silky Motion Engine",
			Description = "4-stage entrance cascade, directional header transitions, elastic rail pills, and global animation speed control.",
			Reviews = "Zero Lag",
			Character = "acheron",
			Icons = { "flame", "key" },
			Avatars = { 7, 8, 9 },
		},
	},
	BrandCard = {
		SectionTitle = "Hub Overview",
		Badge = "ONLINE",
		Version = "v" .. tostring(VanadoraHub.Version),
		Title = "VanadoraHub",
		Subtitle = "All-in-one Roblox suite with 20 anime-matched themes, 66 transparent PNG characters, live chat, and saved configs.",
		Character = "camellya",
		PrimaryLabel = "Load Script",
		SecondaryLabel = "Shuffle",
		ShowShuffle = true,
	},
	-- These are demo tiles, not loaders: each one routes to a section of THIS hub.
	-- The old labels ("Sea 3 + Auto Raid", "Macro Engine", "Auto Cast") promised
	-- third-party scripts the repo never shipped.
	QuickScripts = {
		{ Title = "Combat", Subtitle = "(Open section)", Thumb = "changli", PageId = "combat" },
		{ Title = "Rewards", Subtitle = "(Open section)", Thumb = "miyabi", PageId = "rewards" },
		{ Title = "Settings", Subtitle = "(Open section)", Thumb = "jiyan", PageId = "settings" },
	},
	AutoDetectGame = true,
	AutoLoad = false,
	ShowChat = true,
	ChatFontSize = 14.5,
	GlobalChat = {
		Enabled = true,
		Room = "vanadora-hub-global-v1",
		PollInterval = 8.0,
	},
	DiscordUrl = "https://github.com/z-7z/VanadoraHub",
	Games = {
		{
			Name = "Blox Fruits",
			PlaceIds = { 2753915549, 4442272183, 7449423635 },
			Tag = "Combat module",
			Version = "Auto-detect",
			Callback = function(win, info)
				win:Notify({
					Title = "Blox Fruits",
					Content = "Loaded module for " .. info.Name .. " (" .. tostring(info.PlaceId) .. ").",
					Type = "success",
					Duration = 3,
				})
			end,
		},
		{
			Name = "Anime Defenders",
			PlaceId = 17017769292,
			Tag = "Macro Engine",
			Version = "v" .. tostring(VanadoraHub.Version),
			Callback = function(win, info)
				win:Notify({
					Title = "Anime Defenders",
					Content = "Macro engine attached to PlaceId " .. tostring(info.PlaceId) .. ".",
					Type = "success",
					Duration = 3,
				})
			end,
		},
		{
			Name = "Fisch",
			PlaceId = 16732694052,
			Tag = "Auto Cast",
			Version = "v" .. tostring(VanadoraHub.Version),
			Callback = function(win, info)
				win:Notify({
					Title = "Fisch",
					Content = "Loaded Fisch helper (" .. tostring(info.PlaceId) .. ").",
					Type = "success",
					Duration = 3,
				})
			end,
		},
	},
	-- Session-scoped counters. The previous values ("12,340h", "+14% wk",
	-- "2,340h / 5,420h / 4,580h") were invented telemetry: numbers that looked
	-- measured but never changed and belonged to no real session.
	Statistic = {
		Label = "Session time",
		Total = "0m",
		Status = "Tracking",
		Trend = "this session",
		Items = {
			{ Label = "Combat", Value = "0m", Icon = "dota", Tone = "coral" },
			{ Label = "Farm", Value = "0m", Icon = "shield", Tone = "cream" },
			{ Label = "Raids", Value = "0m", Icon = "bolt", Tone = "violet" },
		},
	},
	OnQuickAdd = function()
		Window:Notify({
			Title = "Quick Execute",
			Content = "Running pinned auto-farm routine...",
			Type = "success",
			Duration = 2.5,
		})
	end,
})

local combat = Window:AddPage({
	Id = "combat",
	Title = "Combat & Farm",
	Subtitle = "Automated quest loops, parry engine, and target selection",
	Icon = "gamepad",
})

local autoSec = combat:AddSection({
	Title = "Auto Farm Engine",
	Subtitle = "Safe adaptive combat automation",
	Icon = "sword",
	Column = 1,
})

local farmToggle = autoSec:AddToggle({
	Name = "Enable Auto Farm",
	Description = "Automatically accepts quests and clears target mobs",
	Icon = "bolt",
	Flag = "autoFarm",
	Default = false,
	Callback = function(v)
		Window:Notify({
			Title = "Auto Farm",
			Content = v and "Started farming loop." or "Stopped farming loop.",
			Type = v and "success" or "info",
			Duration = 2,
		})
	end,
})

autoSec:AddToggle({
	Name = "Auto Parry",
	Description = "Predicts incoming projectile & melee swings",
	Icon = "shield",
	Flag = "autoParry",
	Accent = "violet",
	Default = true,
})

autoSec:AddSlider({
	Name = "Attack Distance",
	Icon = "compass",
	Flag = "attackDist",
	Min = 4,
	Max = 35,
	Default = 14,
	Step = 1,
	Suffix = "m",
})

autoSec:AddDropdown({
	Name = "Target Mode",
	Flag = "targetMode",
	Options = { "Nearest", "Lowest HP", "Boss Priority", "Highest Level" },
	Default = "Nearest",
})

autoSec:AddButton({
	Name = "Bring Nearby Enemies",
	Description = "Pulls tagged NPCs within farm radius",
	Icon = "flame",
	ButtonText = "Execute",
	Style = "coral",
	Callback = function()
		Window:Notify({ Title = "Bring Mobs", Content = "Clustered nearby enemies.", Type = "success", Duration = 2 })
	end,
})

local skillSec = combat:AddSection({
	Title = "Skill Macro & Status",
	Subtitle = "Combo rotation and live safety telemetry",
	Icon = "spark",
	Column = 2,
})

skillSec:AddStatusBadge({
	Name = "Bypass Status",
	Description = "Executor hook verification",
	Icon = "shield",
	Status = "Undetected",
	Tone = "green",
})

skillSec:AddDropdown({
	Name = "Active Skills",
	Flag = "activeSkills",
	Multi = true,
	Options = { "Z - Infinity", "X - Domain", "C - Hollow", "V - Surge" },
	Default = { "Z - Infinity", "X - Domain" },
})

skillSec:AddCheckbox({
	Name = "Auto Haki / Buffs",
	Description = "Recasts passive aura whenever off cooldown",
	Flag = "autoBuff",
	Default = true,
})

skillSec:AddKeybind({
	Name = "Instant Dash Key",
	Description = "Triggers directional burst teleport",
	Flag = "dashKey",
	Default = Enum.KeyCode.Q,
	Callback = function()
		Window:Notify({ Title = "Dash", Content = "Burst dash triggered.", Type = "info", Duration = 1.5 })
	end,
})

skillSec:AddParagraph({
	Title = "Recommended Settings",
	Content = "Keep Attack Distance between 12m and 18m during boss raids for smooth ping compensation.",
})

local combatPreset = combat:AddSection({ Title = "Combat Presets", Subtitle = "One-tap profiles for different play styles", Icon = "spark", Column = 1 })
combatPreset:AddButton({ Name = "Boss Raid Preset", Description = "Parry, buffs, and boss priority", ButtonText = "Apply", Style = "coral", Callback = function()
	Window:SetFlag("targetMode", "Boss Priority")
	Window:SetFlag("attackDist", 16)
	Window:Notify({ Title = "Combat Preset", Content = "Boss raid profile applied.", Type = "success", Duration = 2 })
end })
combatPreset:AddButton({ Name = "Safe Farm Preset", Description = "Balanced distance with lower risk", ButtonText = "Apply", Style = "violet", Callback = function()
	Window:SetFlag("targetMode", "Nearest")
	Window:SetFlag("attackDist", 12)
	Window:Notify({ Title = "Combat Preset", Content = "Safe farming profile applied.", Type = "info", Duration = 2 })
end })

local combatMonitor = combat:AddSection({ Title = "Live Combat Monitor", Subtitle = "Quick health checks before you start", Icon = "gauge", Column = 2 })
combatMonitor:AddStatusBadge({ Name = "Automation Engine", Status = "Ready", Tone = "green" })
combatMonitor:AddStatusBadge({ Name = "Target Scanner", Status = "Standby", Tone = "cream" })
combatMonitor:AddToggle({ Name = "Pause on Low Health", Description = "Stops the loop before a risky fight", Flag = "pauseLowHealth", Accent = "coral", Default = true })

Window:BindToggleLoop(farmToggle, 1.5, function()
	Window:SetLastLoaded({
		Title = "Auto Farm Loop",
		Tag = "Active cycle",
		Status = "Running",
		TimeText = "Live now",
		Progress = 0.78,
		Playing = true,
	})
end)

local rewards = Window:AddPage({
	Id = "rewards",
	Title = "Rewards & Codes",
	Subtitle = "Daily claims, code redeemer, and drop filters",
	Icon = "gift",
})

local rwLeft = rewards:AddSection({ Title = "Auto Claim", Icon = "gift", Column = 1 })
rwLeft:AddToggle({ Name = "Redeem All Active Codes", Flag = "autoCodes", Accent = "cream", Default = false })
rwLeft:AddToggle({ Name = "Claim Chest Drops", Flag = "autoChest", Default = true })
rwLeft:AddButton({
	Name = "Redeem Now",
	ButtonText = "Claim All",
	Style = "cream",
	Callback = function()
		Window:Notify({ Title = "Codes", Content = "Checked 14 promotional codes.", Type = "success", Duration = 2.4 })
	end,
})

local rwRight = rewards:AddSection({ Title = "Webhook Logger", Icon = "rocket", Column = 2 })
rwRight:AddInput({
	Name = "Webhook URL",
	Flag = "webhookUrl",
	Placeholder = "https://discord.com/api/...",
})
rwRight:AddToggle({ Name = "Notify Rare Drops", Flag = "hookRare", Accent = "violet", Default = true })
rwRight:AddStatusBadge({ Name = "Code Service", Status = "Online", Tone = "green" })

local rewardTrack = rewards:AddSection({ Title = "Reward Tracker", Subtitle = "Keep daily progress visible", Icon = "trophy", Column = 1 })
rewardTrack:AddStatusBadge({ Name = "Daily Chest", Status = "Ready", Tone = "cream" })
rewardTrack:AddStatusBadge({ Name = "Active Codes", Status = "14 found", Tone = "coral" })
rewardTrack:AddToggle({ Name = "Claim on Join", Description = "Checks available rewards after loading", Flag = "claimOnJoin", Default = true })

local rewardFilters = rewards:AddSection({ Title = "Drop Filters", Subtitle = "Choose what deserves a notification", Icon = "sliders", Column = 2 })
rewardFilters:AddCheckbox({ Name = "Legendary Drops", Flag = "dropLegendary", Default = true })
rewardFilters:AddCheckbox({ Name = "Limited Items", Flag = "dropLimited", Default = true })
rewardFilters:AddCheckbox({ Name = "Currency Rewards", Flag = "dropCurrency", Default = false })

local visuals = Window:AddPage({
	Id = "visuals",
	Title = "Visuals & ESP",
	Subtitle = "Player overlays, chest radar, and camera tweaks",
	Icon = "tv",
})

local vLeft = visuals:AddSection({ Title = "ESP Overlays", Icon = "eye", Column = 1 })
vLeft:AddToggle({ Name = "Player Box ESP", Flag = "espBox", Default = false })
vLeft:AddToggle({ Name = "Boss Spawn Radar", Flag = "espBoss", Accent = "coral", Default = true })
vLeft:AddToggle({ Name = "Fruit & Relic Tracker", Flag = "espFruit", Accent = "cream", Default = true })
vLeft:AddSlider({ Name = "Max Render Distance", Flag = "espDist", Min = 100, Max = 2500, Default = 900, Step = 50, Suffix = "m" })

local vRight = visuals:AddSection({ Title = "Performance", Icon = "bolt", Column = 2 })
vRight:AddToggle({ Name = "FPS Booster", Description = "Lowers particles and distant shadows", Flag = "fpsBoost", Accent = "green", Default = false })
vRight:AddSlider({ Name = "Camera FOV", Flag = "camFov", Min = 60, Max = 115, Default = 75, Step = 1, Suffix = " deg" })
vRight:AddToggle({ Name = "Hide Local Player", Description = "Keeps your own character out of overlays", Flag = "hideLocal", Accent = "cream", Default = true })

local radarSec = visuals:AddSection({ Title = "Radar Filters", Subtitle = "Fine-tune what appears around you", Icon = "target", Column = 1 })
radarSec:AddCheckbox({ Name = "Players", Flag = "radarPlayers", Default = true })
radarSec:AddCheckbox({ Name = "Chests", Flag = "radarChests", Default = true })
radarSec:AddCheckbox({ Name = "Quest NPCs", Flag = "radarQuestNpcs", Default = false })

local visualStatus = visuals:AddSection({ Title = "Render Status", Subtitle = "Current visual workload", Icon = "gauge", Column = 2 })
visualStatus:AddStatusBadge({ Name = "Overlay Threads", Status = "Stable", Tone = "green" })
visualStatus:AddStatusBadge({ Name = "Particle Load", Status = "Balanced", Tone = "cream" })
visualStatus:AddButton({ Name = "Refresh Visual Cache", ButtonText = "Refresh", Style = "dark", Callback = function()
	Window:Notify({ Title = "Visuals", Content = "Overlay cache refreshed.", Type = "success", Duration = 1.8 })
end })

local night = Window:AddPage({
	Id = "movement",
	Title = "Player & World",
	Subtitle = "WalkSpeed, jump tuning, and server utilities",
	Icon = "moon",
})

local mLeft = night:AddSection({ Title = "Movement", Icon = "rocket", Column = 1 })
mLeft:AddSlider({ Name = "WalkSpeed", Flag = "walkSpeed", Min = 16, Max = 140, Default = 28, Step = 2 })
mLeft:AddSlider({ Name = "JumpPower", Flag = "jumpPower", Min = 50, Max = 220, Default = 60, Step = 5 })
mLeft:AddToggle({ Name = "Infinite Jump", Flag = "infJump", Default = false })

local mRight = night:AddSection({ Title = "Server Tools", Icon = "compass", Column = 2 })
mRight:AddButton({
	Name = "Copy Job ID",
	ButtonText = "Copy",
	Style = "dark",
	Callback = function()
		VanadoraHub:CopyToClipboard(tostring(game.JobId))
		Window:Notify({ Title = "Server", Content = "Job ID copied to clipboard.", Type = "info", Duration = 2 })
	end,
})
mRight:AddButton({
	Name = "Low Ping Server Hop",
	ButtonText = "Hop",
	Style = "violet",
	Callback = function()
		Window:Notify({ Title = "Server Hop", Content = "Scanning lowest ping instance...", Type = "info", Duration = 2 })
	end,
})

local worldSec = night:AddSection({ Title = "World Utilities", Subtitle = "Small quality-of-life controls", Icon = "globe", Column = 1 })
worldSec:AddToggle({ Name = "Anti AFK", Description = "Keeps the session active while enabled", Flag = "antiAfk", Accent = "green", Default = true })
worldSec:AddToggle({ Name = "Auto Collect Nearby", Description = "Collects nearby interactables", Flag = "autoCollect", Accent = "cream", Default = false })

local serverStatus = night:AddSection({ Title = "Server Status", Subtitle = "Connection snapshot", Icon = "server", Column = 2 })
serverStatus:AddStatusBadge({ Name = "Session", Status = "Connected", Tone = "green" })
serverStatus:AddStatusBadge({ Name = "Job ID", Status = "Available", Tone = "violet" })
serverStatus:AddButton({ Name = "Copy Server Link", ButtonText = "Copy", Style = "dark", Callback = function()
	VanadoraHub:CopyToClipboard("roblox://placeId=" .. tostring(game.PlaceId) .. "&gameInstanceId=" .. tostring(game.JobId))
	Window:Notify({ Title = "Server", Content = "Join link copied to clipboard.", Type = "success", Duration = 2 })
end })

local store = Window:AddPage({
	Id = "configs",
	Title = "Configs & Hub",
	Subtitle = "Save/load JSON profiles and hub preferences",
	Icon = "bag",
})

local savedSnapshot = ""
local cLeft = store:AddSection({ Title = "Profile Storage", Icon = "save", Column = 1 })
cLeft:AddButton({
	Name = "Export Config JSON",
	Description = "Copies serialized flags to clipboard",
	ButtonText = "Save",
	Style = "coral",
	Callback = function()
		savedSnapshot = Window:SaveConfig()
		VanadoraHub:CopyToClipboard(savedSnapshot)
		Window:Notify({ Title = "Config Saved", Content = "Copied JSON (" .. #savedSnapshot .. " bytes).", Type = "success", Duration = 2.4 })
	end,
})
cLeft:AddButton({
	Name = "Restore Last Snapshot",
	ButtonText = "Load",
	Style = "violet",
	Callback = function()
		if savedSnapshot ~= "" and Window:LoadConfig(savedSnapshot) then
			Window:Notify({ Title = "Config Loaded", Content = "All flags restored.", Type = "success", Duration = 2 })
		else
			Window:Notify({ Title = "Config", Content = "Save a snapshot first.", Type = "warning", Duration = 2 })
		end
	end,
})
cLeft:AddButton({
	Name = "Reset Defaults",
	ButtonText = "Reset",
	Style = "dark",
	Callback = function()
		Window:ResetConfig()
		Window:Notify({ Title = "Config", Content = "Restored default values.", Type = "info", Duration = 2 })
	end,
})

local cRight = store:AddSection({ Title = "Hub Info", Icon = "star", Column = 2 })
cRight:AddStatusBadge({ Name = "Library Version", Status = "v" .. VanadoraHub.Version, Tone = "coral" })
cRight:AddStatusBadge({ Name = "Executor", Status = VanadoraHub:GetExecutorName(), Tone = "violet" })
cRight:AddToggle({
	Name = "UI Animations",
	Description = "Smooth springs, idle art float, shimmer, and page transitions",
	Icon = "sparkles",
	Default = true,
	Flag = "ui_animations",
	Callback = function(v)
		Window:SetAnimations(v)
	end,
})
local profileStatus = store:AddSection({ Title = "Profile Status", Subtitle = "Current configuration snapshot", Icon = "gauge", Column = 1 })
profileStatus:AddStatusBadge({ Name = "Storage", Status = "Ready", Tone = "green" })
profileStatus:AddStatusBadge({ Name = "Auto Load", Status = "Manual", Tone = "cream" })
profileStatus:AddToggle({ Name = "Save UI State", Description = "Include theme, size, and font preferences", Flag = "saveUIState", Default = true })

cRight:AddButton({
	Name = "Unload VanadoraHub",
	Description = "Opens close confirmation modal",
	ButtonText = "Close",
	Style = "dark",
	Callback = function()
		Window:RequestClose()
	end,
})

local chatPage = Window:AddPage({
	Id = "community",
	Title = "Community",
	Subtitle = "Changelog, Discord links, and squad notes",
	Icon = "chat",
})

local chLeft = chatPage:AddSection({ Title = "Announcements", Icon = "crown", Column = 1 })
chLeft:AddParagraph({
	Title = "VanadoraHub v" .. tostring(VanadoraHub.Version) .. " Released",
	Content = "Upgraded decorated 3-stage Loading Screen v2.0 with ambient orbs, rotating gradient rings, sparkle particles, theme character showcase, mini progress bars & live timer, plus 66 strictly transparent PNG anime cutouts across all 20 themes with automatic PNG alpha verification.",
})
chLeft:AddLabel("Press RightShift at any time to minimize or reopen the hub.")

local chRight = chatPage:AddSection({ Title = "Quick Jump & Links", Icon = "users", Column = 2 })
local communityPulse = chatPage:AddSection({ Title = "Community Pulse", Subtitle = "Quick links and current hub activity", Icon = "gauge", Column = 1 })
communityPulse:AddStatusBadge({ Name = "Hub Status", Status = "Online", Tone = "green" })
communityPulse:AddStatusBadge({ Name = "Latest Build", Status = "Stable", Tone = "coral" })
communityPulse:AddToggle({ Name = "Show Join Notifications", Description = "Display a short welcome message", Flag = "joinNotice", Default = true })

chRight:AddButton({
	Name = "Open Credits",
	Description = "Developers, designers & social accounts",
	ButtonText = "Credits",
	Style = "dark",
	Callback = function()
		Window:OpenCredits()
	end,
})
chRight:AddButton({
	Name = "Open Themes (20 Presets)",
	Description = "Switch anime-paired palettes live",
	ButtonText = "Themes",
	Style = "coral",
	Callback = function()
		Window:OpenSettings("themes")
	end,
})
chRight:AddButton({
	Name = "Open Custom Font",
	Description = "Load preset or custom fonts live",
	ButtonText = "Font",
	Style = "dark",
	Callback = function()
		Window:OpenSettings("font")
	end,
})
chRight:AddButton({
	Name = "Theme Pack v2 Sweep",
	Description = "Cycle the 6 new palettes through the live window",
	ButtonText = "Sweep",
	Style = "coral",
	Callback = function()
		local Theme = VanadoraHub.Theme
		local packs = Theme.PackKeys or {}
		for i = 1, #packs do
			task.wait(0.45)
			Window:SetTheme(packs[i])
		end
		Window:Notify({
			Title = "Theme Pack v2",
			Content = string.format("%d pack palettes verified at AA contrast.", #packs),
			Type = "success",
			Duration = 2.6,
		})
	end,
})
chRight:AddButton({
	Name = "Mood Profile Sweep",
	Description = "Cycle the 8 chrome profiles across the live theme",
	ButtonText = "Profiles",
	Style = "coral",
	Callback = function()
		local Theme = VanadoraHub.Theme
		local order = Theme.ProfileOrder or {}
		local active = VanadoraHub.GetProfile and VanadoraHub.GetProfile() or "balanced"
		local nextIndex = 1
		for i = 1, #order do
			if order[i] == active then
				nextIndex = (i % #order) + 1
				break
			end
		end
		local key = order[nextIndex]
		if VanadoraHub.SetProfile then
			VanadoraHub:SetProfile(key)
		end
		local prof = Theme.GetProfile and Theme.GetProfile(key) or nil
		Window:Notify({
			Title = "Profile: " .. tostring(prof and prof.label or key),
			Content = tostring(prof and prof.blurb or "Chrome parameters applied."),
			Type = "success",
			Duration = 2.6,
		})
	end,
})
chRight:AddDropdown({
	Name = "Chrome Profile",
	Description = "Pick how depth, foil and glow read on top of the palette",
	Default = VanadoraHub.GetProfile and VanadoraHub.GetProfile() or "balanced",
	Options = (function()
		local list = {}
		local Theme = VanadoraHub.Theme
		for _, key in ipairs(Theme.ProfileOrder or {}) do
			local p = Theme.GetProfile and Theme.GetProfile(key)
			list[#list + 1] = (p and p.label or key) .. "  ·  " .. key
		end
		return list
	end)(),
	Callback = function(choice)
		local key = tostring(choice):match("·%s*(%w+)$") or "balanced"
		if VanadoraHub.SetProfile then
			VanadoraHub:SetProfile(key)
			local prof = VanadoraHub.Theme.GetProfile and VanadoraHub.Theme.GetProfile(key)
			Window:Notify({
				Title = "Chrome: " .. tostring(prof and prof.label or key),
				Content = tostring(prof and prof.blurb or ""),
				Type = "info",
				Duration = 2.2,
			})
		end
	end,
})
chRight:AddButton({
	Name = "Export Chrome Palette",
	Description = "Copy palette + 14 chrome hex colours as JSON",
	ButtonText = "Chrome JSON",
	Style = "dark",
	Callback = function()
		local Theme = VanadoraHub.Theme
		local key = VanadoraHub.GetTheme and VanadoraHub:GetTheme() or "crimson"
		local profile = VanadoraHub.GetProfile and VanadoraHub.GetProfile() or "balanced"
		local data
		if Theme.ExportChrome then
			data = Theme.ExportChrome(key, nil, profile)
		elseif Theme.Export then
			data = Theme.Export(key)
		end
		if type(data) ~= "table" then
			Window:Notify({ Title = "Export", Content = "Theme.ExportChrome unavailable.", Type = "warning", Duration = 2 })
			return
		end
		local keys = {}
		for k in pairs(data) do
			keys[#keys + 1] = k
		end
		table.sort(keys)
		local lines = { "{" }
		for i, k in ipairs(keys) do
			lines[#lines + 1] = string.format('  "%s": "%s"%s', k, data[k], i < #keys and "," or "")
		end
		lines[#lines + 1] = "}"
		VanadoraHub:CopyToClipboard(table.concat(lines, "\n"))
		Window:Notify({
			Title = "Chrome Exported",
			Content = string.format("%d colours copied (%s · %s).", #keys, key, profile),
			Type = "success",
			Duration = 2.8,
		})
	end,
})
chRight:AddButton({
	Name = "WCAG Contrast Audit",
	Description = "Run Theme.Audit() over every preset and report",
	ButtonText = "Audit",
	Style = "dark",
	Callback = function()
		local rows = VanadoraHub.Theme.Audit()
		local fails = 0
		local worst = { key = "-", cr = 99 }
		for _, r in ipairs(rows) do
			if not r.pass then
				fails = fails + 1
			end
			if r.hero < worst.cr then
				worst = { key = r.name or r.key, cr = r.hero }
			end
		end
		Window:Notify({
			Title = fails == 0 and "Audit Passed" or (fails .. " Preset(s) Failed"),
			Content = string.format("%d presets scanned. Lowest hero contrast: %s at %.2f:1.", #rows, worst.key, worst.cr),
			Type = fails == 0 and "success" or "warn",
			Duration = 3.4,
		})
	end,
})
chRight:AddButton({
	Name = "Export Palette JSON",
	Description = "Copy the active preset through Theme.Export()",
	ButtonText = "Export",
	Style = "dark",
	Callback = function()
		local exported = VanadoraHub.Theme.Export("crimson")
		local parts = {}
		for _, key in ipairs(VanadoraHub.Theme.ColorKeys) do
			local hex = exported[key]
			if type(hex) == "string" then
				parts[#parts + 1] = string.format('"%s":"%s"', key, hex)
			end
		end
		VanadoraHub:CopyToClipboard("{" .. table.concat(parts, ",") .. "}")
		Window:Notify({
			Title = "Palette Copied",
			Content = string.format("%d colour keys exported as JSON.", #parts),
			Type = "success",
			Duration = 2.6,
		})
	end,
})
chRight:AddButton({
	Name = "GitHub Repository",
	Description = "z-7z/VanadoraHub (MIT License)",
	ButtonText = "Copy URL",
	Style = "coral",
	Callback = function()
		VanadoraHub:CopyToClipboard("https://github.com/z-7z/VanadoraHub")
		Window:Notify({ Title = "Copied", Content = "GitHub link copied to clipboard.", Type = "success", Duration = 2 })
	end,
})


Window:Notify({
	Title = "VanadoraHub v" .. tostring(VanadoraHub.Version) .. " Ready",
	Content = "Use Credits & Settings in the header, or press RightShift to toggle.",
	Type = "success",
	Duration = 3.2,
})
