-- Service access.
--
-- Every core used to open with `game:GetService("X")` calls, which is fine in a
-- stock Roblox client and fatal everywhere else: an executor running under a
-- game that restricts service access, a test harness, a sandboxed runner. One
-- refused service took the whole artifact down before any of its own code ran.
--
-- These helpers never raise. A missing service yields a placeholder that
-- answers to any index, so a core that only calls `Service.SomeEvent:Connect`
-- keeps loading instead of dying at line 1. Code that genuinely needs the
-- service checks `__vh_live`.
local __vh_live = {}
local function __vh_service(name)
	local g = (function() local ok, v = pcall(function() return game end) if ok then return v end end)()
	if g == nil then return setmetatable({}, { __index = function() return function() end end }), false end
	local fn = nil
	do
		local ok, v = pcall(function() return g.GetService end)
		if ok then fn = v end
	end
	if type(fn) ~= "function" then return setmetatable({}, { __index = function() return function() end end }), false end
	local ok, svc = pcall(fn, g, name)
	if ok and svc ~= nil then __vh_live[name] = svc return svc, true end
	return setmetatable({}, { __index = function() return function() end end }), false
end

local HttpService = __vh_service("HttpService")
local MarketplaceService = __vh_service("MarketplaceService")
local Players = __vh_service("Players")
local ReplicatedStorage = __vh_service("ReplicatedStorage")
local RunService = __vh_service("RunService")
local UserInputService = __vh_service("UserInputService")
local Workspace = __vh_service("Workspace")
local TextChatService = __vh_service("TextChatService")

-- ---------------------------------------------------------------------------
-- Standalone entry guard
--
-- This file is a module: it expects the sibling ModuleScripts (Theme, Util,
-- Icons, AnimeArt, Elements) to sit beside it, because that is what `require`
-- walks. Running it straight from loadstring(game:HttpGet(url))() leaves the
-- script object nil, and the first require then dies with
--     attempt to index nil with 'Theme'
-- which is exactly the error users reported. When the module tree is missing,
-- boot the single-file Bundle instead so every entry point returns a library.
-- ---------------------------------------------------------------------------
do
	local okTree, treeProbe = pcall(function()
		return script.Theme
	end)
	if not (okTree and treeProbe ~= nil) then
		local okFetch, body = pcall(function()
			return game:HttpGet("https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/src/Bundle.lua", true)
		end)
		if okFetch and type(body) == "string" and #body > 200 then
			local chunk = loadstring(body, "VanadoraHub")
			if type(chunk) == "function" then
				local okRun, bundle = pcall(chunk)
				if okRun and type(bundle) == "table" then
					return bundle
				end
			end
		end
	end
end

local Theme = require(script.Theme)
local Util = require(script.Util)
local Icons = require(script.Icons)
local AnimeArt = require(script.AnimeArt)
local Elements = require(script.Elements)

local create, corner, stroke, gradient, label, tween, safeCall, topEdge =
	Util.create, Util.corner, Util.stroke, Util.gradient, Util.label, Util.tween, Util.safeCall, Util.topEdge
local F, T, R = Theme.Fonts, Theme.Tween, Theme.Radius

local function connectOnce(sig, fn)
	if not sig or type(fn) ~= "function" then
		return
	end
	if type(sig.Once) == "function" then
		local ok = pcall(function()
			sig:Once(fn)
		end)
		if ok then
			return
		end
	end
	local conn
	conn = sig:Connect(function(...)
		if conn then
			pcall(function()
				conn:Disconnect()
			end)
			conn = nil
		end
		fn(...)
	end)
end

local VanadoraHub = {}
VanadoraHub.Version = "1.8.2"
VanadoraHub.Theme = Theme

local function attachPressBounce(btn, scaleObj, pressScale, restScale)
	if not btn or not scaleObj then
		return
	end
	local downSc = pressScale or 0.96
	local upSc = restScale or 1
	local isHover = false
	btn.MouseEnter:Connect(function()
		isHover = true
	end)
	btn.MouseLeave:Connect(function()
		isHover = false
	end)
	btn.MouseButton1Down:Connect(function()
		tween(scaleObj, T.Press, { Scale = downSc })
	end)
	btn.MouseButton1Up:Connect(function()
		tween(scaleObj, T.Smooth, { Scale = isHover and upSc or 1 })
	end)
end

local function attachShimmer(win, id, parent, zIndex, col, periodSec)
	if not parent or not win._animations then
		return nil
	end
	local sweep = create("Frame", {
		Name = "ShimmerSweep",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = col or Color3.new(1, 1, 1),
		BackgroundTransparency = 0.80,
		BorderSizePixel = 0,
		ZIndex = zIndex or 20,
	}, parent)
	corner(sweep, 999)
	local sg = gradient(sweep, 22, nil, {
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.38, 1),
		NumberSequenceKeypoint.new(0.50, 0.42),
		NumberSequenceKeypoint.new(0.62, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	sg.Offset = Vector2.new(-1.15, 0)
	win:AddLoop("_shim_" .. tostring(id), periodSec or 3.6, function()
		if not win._animations or not win._visible or not sweep.Parent then
			return
		end
		sg.Offset = Vector2.new(-1.15, 0)
		tween(sg, TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
			Offset = Vector2.new(1.15, 0),
		})
	end)
	return sweep
end
VanadoraHub.Util = Util
VanadoraHub.Icons = Icons
VanadoraHub.AnimeArt = AnimeArt
VanadoraHub.ActiveWindows = {}

function VanadoraHub:SetIconPack(packName)
	Icons.SetPack(packName)
end

function VanadoraHub:SetDirectUrlMode(enabled)
	Util.setDirectUrlMode(enabled)
end

function VanadoraHub:ClearImageCache()
	Util.clearImageCache()
end

local function getRegistry()
	local env = nil
	pcall(function()
		if type(getgenv) == "function" then
			env = getgenv()
		end
	end)
	if type(env) ~= "table" then
		pcall(function()
			if type(shared) == "table" then
				env = shared
			end
		end)
	end
	if type(env) == "table" then
		local okSet, tbl = pcall(function()
			env.__VanadoraHubWindows = env.__VanadoraHubWindows or {}
			return env.__VanadoraHubWindows
		end)
		if okSet and type(tbl) == "table" then
			return tbl
		end
	end
	return VanadoraHub.ActiveWindows
end

function VanadoraHub:CopyToClipboard(text)
	return Util.copyToClipboard(text)
end

function VanadoraHub:GetExecutorName()
	return Util.getExecutorName()
end

function VanadoraHub:DestroyAll()
	local reg = getRegistry()
	for k, win in pairs(reg) do
		reg[k] = nil
		if type(win) == "table" and type(win.Destroy) == "function" then
			pcall(win.Destroy, win)
		end
	end
end

local Section = {}
Section.__index = Section

function Section:AddToggle(cfg) return Elements.Toggle(self, cfg) end
function Section:AddCheckbox(cfg) return Elements.Checkbox(self, cfg) end
function Section:AddButton(cfg) return Elements.Button(self, cfg) end
function Section:AddSlider(cfg) return Elements.Slider(self, cfg) end
function Section:AddDropdown(cfg) return Elements.Dropdown(self, cfg) end
function Section:AddInput(cfg) return Elements.Input(self, cfg) end
function Section:AddKeybind(cfg) return Elements.Keybind(self, cfg) end
function Section:AddStatusBadge(cfg) return Elements.StatusBadge(self, cfg) end
function Section:AddLabel(cfg) return Elements.Label(self, cfg) end
function Section:AddParagraph(cfg) return Elements.Paragraph(self, cfg) end

local Page = {}
Page.__index = Page

function Page:AddSection(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or (cfg or {})
	local C = self.Window.Colors
	local colIdx = (cfg.Column == 2 or cfg.Side == "Right") and 2 or 1
	local parentCol = colIdx == 2 and self.RightCol or self.LeftCol
	self._secOrder[colIdx] += 1

	local card = create("Frame", {
		Name = "Section_" .. tostring(cfg.Title or "Group"),
		LayoutOrder = self._secOrder[colIdx],
		Size = UDim2.new(1, 0, 0, 48),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, parentCol)
	local secSc = create("UIScale", { Scale = 1 }, card)
	if self._sectionCards then
		table.insert(self._sectionCards, { obj = card, scale = secSc })
	end
	corner(card, 20)
	gradient(card, 90, {
		ColorSequenceKeypoint.new(0, C.cardTop),
		ColorSequenceKeypoint.new(1, C.cardBot),
	})
	-- Borderless: matches the home dashboard cards.

	Util.padding(card, 13, 13, 13, 13)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, card)

	local head = create("Frame", {
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, cfg.Subtitle and 30 or 20),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, card)
	local textLeft = 2
	if cfg.Icon then
		local dot = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = C.coral,
			BackgroundTransparency = 0.82,
			BorderSizePixel = 0,
			ZIndex = 6,
		}, head)
		corner(dot, 7)
		Icons.create(dot, cfg.Icon, 12, C.coralSoft, UDim2.fromScale(0.5, 0.5), 7)
		textLeft = 30
	end
	label({
		Position = UDim2.fromOffset(textLeft, 0),
		Size = UDim2.new(1, -textLeft, 0, 16),
		Text = tostring(cfg.Title or "Section"),
		TextSize = 12.5,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 6,
	}, head)
	if cfg.Subtitle then
		label({
			Position = UDim2.fromOffset(textLeft, 16),
			Size = UDim2.new(1, -textLeft, 0, 13),
			Text = tostring(cfg.Subtitle),
			TextSize = 9.5,
			Font = F.Regular,
			TextColor3 = C.textMuted,
			ZIndex = 6,
		}, head)
	end

	local body = create("Frame", {
		Name = "Body",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, card)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, body)

	return setmetatable({
		Window = self.Window,
		Page = self,
		Card = card,
		Body = body,
		_order = 0,
	}, Section)
end

function Page:Select()
	self.Window:SelectPage(self.Id)
end

local Window = {}
Window.__index = Window

local DEFAULT_HERO_SLIDES = {
	{
		Badge = "Official",
		Title = "VanadoraHub",
		Description = "Fast, clean script hub built for speed, safety, and smooth automation across your favorite Roblox games.",
		Reviews = "Online · v1.5",
		Character = "ellen",
		Icons = { "pc", "shield" },
		Avatars = { 2, 3, 4 },
		ButtonAction = nil,
	},
	{
		Badge = "Auto Farm",
		Title = "Combat & Raids",
		Description = "Adaptive quest loops, instant boss parry, dungeon auto-clear, and silent ESP tuned for zero frame drops.",
		Reviews = "Built-in Module",
		Character = "vivian",
		Icons = { "bolt", "crown" },
		Avatars = { 5, 6, 7 },
		ButtonAction = nil,
	},
	{
		Badge = "Update v1.5",
		Title = "Live Chat & Loader",
		Description = "Automatic map detection, real in-server & cross-server global chat, spectate, and smooth dashboard motion.",
		Reviews = "Latest Release",
		Character = "chisato",
		Icons = { "flame", "key" },
		Avatars = { 8, 2, 9 },
		ButtonAction = nil,
	},
}

-- Bump this on every shipped build. The badge is the only way to tell from
-- in-game which build is actually running: if the badge does not match the
-- release you just downloaded, the executor served a cached copy.
local BUILD_STAMP = "2026-12-08.b"

local HUB_OVERVIEW_IMAGE_URL = "https://raw.githubusercontent.com/z-7z/VanadoraHub/main/assets/file_00000000e76c81fa8415f1610240ebe6.png?v=2"

local DEFAULT_BRAND_CARD = {
	SectionTitle = "Hub Overview",
	Badge = "ONLINE",
	Version = BUILD_STAMP,
	Title = "VanadoraHub",
	Subtitle = "All-in-one Roblox automation suite with auto game detection, live server & global chat, and saved configs.",
	Character = "miyabi",
	Image = "https://raw.githubusercontent.com/z-7z/VanadoraHub/main/assets/file_00000000e76c81fa8415f1610240ebe6.png?v=2",
	ImageOnly = true,
	UseWordmark = true,
	WordmarkUrl = nil,
	PrimaryLabel = "Load Script",
	SecondaryLabel = "Shuffle",
	ShowShuffle = false,
	Callback = nil,
}

local DEFAULT_QUICK_SCRIPTS = {
	{
		Title = "Blox Fruits",
		Subtitle = "(Sea 3 + Auto Raid)",
		Thumb = "changli",
	},
	{
		Title = "Anime Defenders",
		Subtitle = "(Macro Engine)",
		Thumb = "miyabi",
	},
	{
		Title = "Fisch",
		Subtitle = "(Auto Cast)",
		Thumb = "astra",
	},
}

local DEFAULT_STATS = {
	Label = "Total hours",
	Total = "12,340h",
	Status = "Live",
	Trend = "+14% wk",
	Items = {
		{ Label = "Combat", Value = "2,340h", Icon = "dota", Tone = "coral" },
		{ Label = "Farm", Value = "5,420h", Icon = "shield", Tone = "cream" },
		{ Label = "Raids", Value = "4,580h", Icon = "bolt", Tone = "violet" },
	},
}

-- Placeholder shown only until DetectCurrentGame() resolves the real map. The old
-- values ("Anime Defenders", "1h 23m", "265KB / 1.2MB") were fabricated numbers
-- presented as fact, which read as broken data. These defaults say "scanning"
-- instead of inventing a session the player never had.
local DEFAULT_LAST_LOADED = {
	Code = "VH",
	SubCode = "HUB",
	Image = "https://raw.githubusercontent.com/z-7z/VanadoraHub/main/assets/vanadora_logo.png?v=16",
	Title = "VanadoraHub Community",
	Tag = "Live chat",
	Status = "Online",
	TimeText = "Always on",
	SizeText = "Chat & themes",
	Progress = 0.82,
}

function VanadoraHub:CreateWindow(config)
	config = type(config) == "table" and config or {}
	local self = setmetatable({}, Window)
	local lp = Players.LocalPlayer
	local userName = tostring(config.UserName or (lp and lp.DisplayName) or "VanadoraHub")

	self.Title = tostring(config.Title or "VanadoraHub")
	self.Logo = config.Logo or "vanadora"
	self.LogoUrl = config.LogoUrl ~= nil and config.LogoUrl or AnimeArt.LogoUrl
	self.AvatarImage = config.AvatarImage
	self.AvatarUserId = config.AvatarUserId
	self._preloadImages = config.PreloadImages
	if config.IconPack then
		Icons.SetPack(config.IconPack)
	end
	if config.DirectUrlImages ~= nil then
		Util.setDirectUrlMode(config.DirectUrlImages)
	end
	self.GreetingPrefix = tostring(config.Greeting or "Good evening, ")
	self.UserName = userName
	self.ThemeName = type(config.Theme) == "string" and string.lower(config.Theme) or "burgundy"
	if not Theme.Presets[self.ThemeName] then
		self.ThemeName = "burgundy"
	end
	self._customAccent = Util.parseHexColor(config.Accent)
	self.Colors = Theme.Resolve(type(config.Theme) == "table" and config.Theme or self.ThemeName, self._customAccent)
	self._themeSyncAnime = config.ThemeSyncAnime ~= false
	self._fontPresetKey = string.lower(tostring(config.Font or "gotham"))
	self._customFontSpec = tostring(config.CustomFont or "")
	self._fontWeight = tostring(config.FontWeight or "Regular")
	self._fontSizeOffset = math.clamp(tonumber(config.FontSizeOffset) or 0, -2, 4)
	self._animSpeed = Util.setTweenSpeed(tonumber(config.AnimationSpeed) or 1.0)
	self._cornerScale = math.clamp(tonumber(config.CornerScale) or 1.0, 0.4, 1.45)
	self._glassAlpha = math.clamp(tonumber(config.Transparency) or 0, 0, 0.35)
	self._configFolder = tostring(config.ConfigFolder or "VanadoraHub/configs")
	self._includeUIInConfig = config.IncludeUIInConfig ~= false
	self._creditsConfig = type(config.Credits) == "table" and config.Credits or nil
	self._creditsFilter = "all"
	self._settingsTab = "themes"
	self._capturingKeybind = false
	self._seqTokens = {}
	self._themeBind = setmetatable({}, { __mode = "k" })
	self._themeSkip = setmetatable({}, { __mode = "k" })
	self._baseTextSizes = setmetatable({}, { __mode = "k" })
	self._baseCornerRad = setmetatable({}, { __mode = "k" })
	self._baseBgTrans = setmetatable({}, { __mode = "k" })
	self._fontSkip = setmetatable({}, { __mode = "k" })
	self._activeFontFace = nil
	self._activeFontEnum = nil
	self._iconPack = tostring(config.IconPack or "solar")
	self.ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift
	local rawSz = config.Size
	if typeof(rawSz) == "Vector2" then
		self.Size = Vector2.new(math.clamp(math.floor(rawSz.X), 860, 1360), math.clamp(math.floor(rawSz.Y), 540, 820))
	else
		self.Size = Vector2.new(1040, 652)
	end
	self.maid = Util.Maid.new()
	self.Flags = {}
	self._flagListeners = {}
	self._loops = {}
	self._pages = {}
	self._pagesById = {}
	self._navButtons = {}
	self._searchItems = {}
	self._notifHistory = {}
	self._unread = 1
	self._visible = true
	self._destroyed = false
	self._visToken = 0
	self._visTween = nil
	self._closeModalOpen = false
	self._shownMinHint = false
	self._confirmOnClose = config.ConfirmOnClose ~= false
	self._onClose = config.OnClose
	self._dockPosition = config.DockPosition or "bottom"
	self._randomAnime = config.RandomAnime == true
	self._animations = config.Animations ~= false
	self._heroAutoPlay = config.HeroAutoPlay ~= false
	self._showBrandCard = config.ShowBrandCard ~= false
	self._pulseDots = {}
	self._homeStaggerCards = {}
	self._heroHovered = false
	self._heroArtAnim = nil
	self._brandArtAnim = nil
	self._heroSheen = nil
	self._autoDetectGame = config.AutoDetectGame ~= false
	self._autoLoadGame = config.AutoLoad == true
	self._universalScript = type(config.Universal) == "table" and config.Universal or nil
	self._gamesRegistry = {}
	self._gamesByUniverse = {}
	self._gameLoading = false
	self._currentGame = {
		PlaceId = tonumber(game.PlaceId) or 0,
		GameId = tonumber(game.GameId) or 0,
		Name = "Detecting...",
		Icon = nil,
		Supported = false,
		Entry = nil,
		Status = "Unknown",
	}
	self._showChat = config.ShowChat ~= false
	self._onChatSend = config.OnChatSend
	self._discordUrl = config.DiscordUrl or "https://github.com/z-7z/VanadoraHub"
	self._onHubLinkClick = config.OnHubLinkClick
	local gCfg = type(config.GlobalChat) == "table" and config.GlobalChat or {}
	local rawRoom = tostring(gCfg.Room or config.GlobalChatRoom or "vanadora-hub-global-v1"):gsub("[^%w%-_]", "")
	if rawRoom == "" then
		rawRoom = "vanadora-hub-global-v1"
	end
	self._globalChat = {
		Enabled = config.GlobalChat ~= false and gCfg.Enabled ~= false,
		Room = rawRoom,
		BaseUrl = tostring(gCfg.BaseUrl or "https://ntfy.sh"):gsub("/+$", ""),
		Url = type(gCfg.Url) == "string" and gCfg.Url ~= "" and gCfg.Url or nil,
		WebSocket = type(gCfg.WebSocket) == "string" and gCfg.WebSocket ~= "" and gCfg.WebSocket or nil,
		PollInterval = math.max(2.0, tonumber(gCfg.PollInterval) or 3.8),
		HistoryWindow = tostring(gCfg.HistoryWindow or "6h"),
		Headers = type(gCfg.Headers) == "table" and gCfg.Headers or nil,
	}
	self._globalStatus = "Idle"
	self._globalSeenIds = {}
	self._globalPolling = false
	self._globalLastSend = 0
	self._globalSocket = nil
	self._chatTransport = "Local"
	self._chatOpen = false
	self._chatTab = "server"
	self._chatTarget = nil
	self._chatMessages = {}
	self._chatDedup = {}
	self._chatUnread = 0
	self._globalUnread = 0
	self._chatFontSize = math.clamp(tonumber(config.ChatFontSize) or 14.5, 11, 22)
	self._chatFilter = ""
	self._activeToasts = {}
	self._spectatingPlayer = nil
	self._origCameraSubject = nil
	self._playerChattedConns = {}
	self._tcsChannelConns = {}
	self._baseScale = 1
	self._userScale = math.clamp(tonumber(config.Scale) or 1, 0.65, 1.35)
	self._savedPos = UDim2.fromScale(0.5, 0.5)
	self._heroSlides = config.HeroSlides or DEFAULT_HERO_SLIDES
	self._heroIndex = 1
	self._heroActiveKey = nil
	local bc = {}
	for k, v in pairs(DEFAULT_BRAND_CARD) do
		bc[k] = v
	end
	if type(config.BrandCard) == "table" then
		for k, v in pairs(config.BrandCard) do
			bc[k] = v
		end
	elseif type(config.NewScripts) == "table" and type(config.NewScripts[1]) == "table" then
		local first = config.NewScripts[1]
		if first.Description and not bc.Subtitle then
			bc.Subtitle = first.Description
		end
		if first.Callback then
			bc.Callback = first.Callback
		end
	end
	if bc.Title == nil then
		bc.Title = self.Title
	end
	self._brandCard = bc
	if self._themeSyncAnime and not (type(config.BrandCard) == "table" and (config.BrandCard.Character or config.BrandCard.Image)) then
		local tc = AnimeArt.ForTheme(self.ThemeName)
		if tc and tc.brand then
			self._brandCard.Character = tc.brand
		end
	end
	if self._themeSyncAnime and not config.HeroSlides then
		local tc = AnimeArt.ForTheme(self.ThemeName)
		if tc and type(tc.heroes) == "table" and #tc.heroes > 0 then
			local cloned = {}
			for i, sl in ipairs(DEFAULT_HERO_SLIDES) do
				local c = {}
				for k, v in pairs(sl) do
					c[k] = v
				end
				c.Character = tc.heroes[((i - 1) % #tc.heroes) + 1]
				cloned[i] = c
			end
			self._heroSlides = cloned
		end
	end
	self._brandActiveKey = nil
	self._newScripts = config.NewScripts or {}
	self._quickScripts = config.QuickScripts or DEFAULT_QUICK_SCRIPTS
	self._friends = config.Friends or {}
	self._groups = config.Groups or {}
	local stCopy = {}
	local stSrc = config.Statistic or DEFAULT_STATS
	for k, v in pairs(stSrc) do
		stCopy[k] = v
	end
	if type(stSrc.Items) == "table" then
		local itemsCopy = {}
		for i, it in ipairs(stSrc.Items) do
			local row = {}
			for rk, rv in pairs(it) do
				row[rk] = rv
			end
			itemsCopy[i] = row
		end
		stCopy.Items = itemsCopy
	end
	self._stats = stCopy
	self._selectedStat = nil
	local llCopy = {}
	for k, v in pairs(DEFAULT_LAST_LOADED) do
		llCopy[k] = v
	end
	if type(config.LastLoaded) == "table" then
		for k, v in pairs(config.LastLoaded) do
			llCopy[k] = v
		end
	end
	self._lastLoaded = llCopy
	self._communityCard = true
	self._lastPlaying = llCopy.Playing == true
	self._onQuickAdd = config.OnQuickAdd
	self._onCartClick = config.OnCartClick
	self.VisibilityChanged = Util.Signal.new()
	self.PageChanged = Util.Signal.new()

	if config.Sounds == false then
		Util.setSoundEnabled(false)
	end
	if config.SoundVolume then
		Util.setSoundVolume(config.SoundVolume)
	end

	local uid = tostring(config.UniqueId or config.Name or self.Title)
	self._uniqueId = uid
	local reg = getRegistry()
	if reg[uid] and reg[uid] ~= self and type(reg[uid].Destroy) == "function" then
		pcall(reg[uid].Destroy, reg[uid])
	end
	reg[uid] = self
	VanadoraHub.ActiveWindows[uid] = self

	local parent = config.Parent or Util.getGuiParent()
	local guiName = tostring(config.Name or "VanadoraHubGUI")
	local stale = parent and parent:FindFirstChild(guiName)
	if stale then
		stale:Destroy()
	end

	local C = self.Colors
	self.Gui = create("ScreenGui", {
		Name = guiName,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 20,
	}, parent)

	local w, h = self.Size.X, self.Size.Y
	local root = create("Frame", {
		Name = "Shell",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, self.Gui)
	corner(root, R.Shell)
	gradient(root, 128, {
		ColorSequenceKeypoint.new(0, C.shellTop),
		ColorSequenceKeypoint.new(0.52, C.shellMid),
		ColorSequenceKeypoint.new(1, C.shellBot),
	})
	-- Borderless shell: the drop shadow already separates the window from the game.
	self._shellStroke = nil
	self.Container = root
	self.UIScale = create("UIScale", { Scale = 1 }, root)

	for si = 1, 3 do
		local pad = si * 4
		local sh = create("Frame", {
			Name = "ShellShadow_" .. si,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, si * 3),
			Size = UDim2.new(1, pad * 2, 1, pad * 2),
			BackgroundColor3 = Color3.fromHex("#1A0808"),
			BackgroundTransparency = 0.935 + si * 0.016,
			BorderSizePixel = 0,
			ZIndex = 1,
		}, root)
		corner(sh, R.Shell + pad * 0.35)
	end

	local function updateScale()
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local cw = self.Size.X
		local ch = self.Size.Y
		local sx = (vp.X - 32) / cw
		local sy = (vp.Y - 32) / ch
		self._baseScale = math.clamp(math.min(sx, sy, 1) * self._userScale, 0.42, 1.35)
		if self._visible then
			self.UIScale.Scale = self._baseScale
		end
	end
	self._updateScale = updateScale
	updateScale()
	if Workspace.CurrentCamera then
		self.maid:Give(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	end

	self:_buildLeftRail(root, h)
	self:_buildRightRails(root, w, h)
	self:_buildTopBar(root, w)

	self.PageHost = create("Frame", {
		Name = "PageHost",
		Position = UDim2.fromOffset(100, 68),
		Size = UDim2.fromOffset(w - 196, h - 86),
		BackgroundTransparency = 1,
		ZIndex = 4,
	}, root)

	self:_buildHomeDashboard()
	self:_buildCreditsPage()
	self:_buildSettingsPage()
	self:_buildChatDrawer(root, w, h)
	self:_buildFloatingDock()
	self:_buildPopovers(root)
	self:_buildCloseModal(root)
	self:_buildNotifications()

	self:_captureThemeBindings(self.Colors)
	self:_initDynamicStyleBinder()
	if self._customFontSpec ~= "" then
		self:SetCustomFont(self._customFontSpec, self._fontWeight, true)
	elseif self._fontPresetKey ~= "gotham" or self._fontWeight ~= "Regular" or self._fontSizeOffset ~= 0 then
		self:SetFont(self._fontPresetKey, self._fontWeight, true)
	end
	if math.abs(self._cornerScale - 1.0) > 0.005 then
		self:SetCornerScale(self._cornerScale, true)
	end
	if self._glassAlpha > 0.005 then
		self:SetTransparency(self._glassAlpha, true)
	end

	local gameSources = config.Games or config.SupportedGames
	if type(gameSources) == "table" then
		for k, v in pairs(gameSources) do
			if type(v) == "table" then
				if type(k) == "number" and (v.PlaceId == nil and v.PlaceIds == nil and v.GameId == nil) then
					self:RegisterGame(k, v)
				elseif type(k) == "string" and tonumber(k) then
					self:RegisterGame(tonumber(k), v)
				else
					self:RegisterGame(v.PlaceIds or v.PlaceId or v.GameId, v)
				end
			end
		end
	end
	if self._autoDetectGame then
		self:DetectCurrentGame()
	end
	if self._showChat then
		self:_initChatHooks()
	end

	if config.Draggable ~= false then
		local dragging = false
		local startPt = Vector2.zero
		local startPos = root.Position
		self._dragBar.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				startPt = Vector2.new(inp.Position.X, inp.Position.Y)
				startPos = self._dragTargetPos or root.Position
			end
		end)
		self.maid:Give(UserInputService.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local d = Vector2.new(inp.Position.X, inp.Position.Y) - startPt
				local nextPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				self._savedPos = nextPos
				if self._animations then
					self._dragTargetPos = nextPos
				else
					self._dragTargetPos = nil
					root.Position = nextPos
				end
			end
		end))
		self.maid:Give(UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end))
	end

	self.maid:Give(UserInputService.InputBegan:Connect(function(inp, processed)
		if self._capturingKeybind and inp.UserInputType == Enum.UserInputType.Keyboard then
			if inp.KeyCode == Enum.KeyCode.Escape then
				self._capturingKeybind = false
				if self._onKeybindCaptured then
					self._onKeybindCaptured(nil)
				end
				return
			end
			if inp.KeyCode ~= Enum.KeyCode.Unknown then
				self._capturingKeybind = false
				self:SetToggleKey(inp.KeyCode)
				if self._onKeybindCaptured then
					self._onKeybindCaptured(inp.KeyCode)
				end
				return
			end
		end
		if inp.KeyCode == Enum.KeyCode.Escape then
			if self._closeModalOpen then
				self:DismissCloseModal()
				return
			end
			if self._chatOpen then
				self:CloseChat()
				return
			end
		end
		if processed then
			return
		end
		local okFocus, focused = pcall(function()
			return UserInputService:GetFocusedTextBox()
		end)
		if okFocus and focused ~= nil then
			return
		end
		if self.ToggleKey and inp.KeyCode == self.ToggleKey then
			self:Toggle()
		end
	end))

	self:SelectPage("home")

	local autoName = self:GetAutoLoadConfig()
	if autoName and autoName ~= "" then
		task.defer(function()
			if not self._destroyed then
				self:LoadNamedConfig(autoName, true)
			end
		end)
	end

	if self._animations then
		self:_playLaunchSequence()
	end

	if RunService and RunService.RenderStepped then
		local animT = 0
		self.maid:Give(RunService.RenderStepped:Connect(function(dt)
			if self._destroyed then
				return
			end
			local step = math.min(tonumber(dt) or 0.016, 0.05)
			if not self._animations then
				if self._dragTargetPos and root and root.Parent then
					root.Position = self._dragTargetPos
					self._dragTargetPos = nil
				end
				if self._dockDragTarget and self.FloatingDock and self.FloatingDock.Parent then
					self.FloatingDock.Position = self._dockDragTarget
					self._dockDragTarget = nil
				end
				return
			end

			-- Smooth inertial dock drag (works while window is minimized)
			if self._dockDragTarget and self.FloatingDock and self.FloatingDock.Parent then
				local cur = self.FloatingDock.Position
				local tgt = self._dockDragTarget
				local alpha = 1 - math.exp(-step * 22)
				local nx = cur.X.Offset + (tgt.X.Offset - cur.X.Offset) * alpha
				local ny = cur.Y.Offset + (tgt.Y.Offset - cur.Y.Offset) * alpha
				if math.abs(tgt.X.Offset - nx) < 0.25 and math.abs(tgt.Y.Offset - ny) < 0.25 then
					self.FloatingDock.Position = tgt
					self._dockDragTarget = nil
				else
					self.FloatingDock.Position = UDim2.fromOffset(nx, ny)
				end
			end

			if not self._visible then
				return
			end

			-- Smooth inertial window drag (framerate-independent exponential damping)
			if self._dragTargetPos and root and root.Parent then
				local cur = root.Position
				local tgt = self._dragTargetPos
				local alpha = 1 - math.exp(-step * 20)
				local nx = cur.X.Offset + (tgt.X.Offset - cur.X.Offset) * alpha
				local ny = cur.Y.Offset + (tgt.Y.Offset - cur.Y.Offset) * alpha
				if math.abs(tgt.X.Offset - nx) < 0.25 and math.abs(tgt.Y.Offset - ny) < 0.25 then
					root.Position = tgt
					self._dragTargetPos = nil
				else
					root.Position = UDim2.new(tgt.X.Scale, nx, tgt.Y.Scale, ny)
				end
			end

			-- Damped silky bell swing on incoming notifications
			if self._bellSwingT and self._bellBtn and self._bellBtn.Parent then
				self._bellSwingT += step
				local bt = self._bellSwingT
				if bt >= 0.72 then
					self._bellBtn.Rotation = 0
					self._bellSwingT = nil
				else
					self._bellBtn.Rotation = math.sin(bt * 22) * math.exp(-bt * 5.2) * 14
				end
			end

			animT += step
			local onHome = self.ActivePage and self.ActivePage.Id == "home"
			if onHome then
				local decay = math.exp(-step * 8.5)
				local hArt = self._heroArtAnim
				if hArt and hArt.obj and hArt.obj.Parent then
					hArt.slideX = (hArt.slideX or 0) * decay
					hArt.slideY = (hArt.slideY or 0) * decay
					if math.abs(hArt.slideX) < 0.05 then hArt.slideX = 0 end
					if math.abs(hArt.slideY) < 0.05 then hArt.slideY = 0 end
					local dy = math.sin(animT * 1.05) * 2.6
					hArt.obj.Position = UDim2.new(
						hArt.base.X.Scale,
						hArt.base.X.Offset + hArt.slideX,
						hArt.base.Y.Scale,
						hArt.base.Y.Offset + hArt.slideY + dy
					)
				end
				local bArt = self._brandArtAnim
				if bArt and bArt.obj and bArt.obj.Parent then
					bArt.slideX = (bArt.slideX or 0) * decay
					bArt.slideY = (bArt.slideY or 0) * decay
					if math.abs(bArt.slideX) < 0.05 then bArt.slideX = 0 end
					if math.abs(bArt.slideY) < 0.05 then bArt.slideY = 0 end
					local dy = math.sin(animT * 0.92 + 1.4) * 2.2
					bArt.obj.Position = UDim2.new(
						bArt.base.X.Scale,
						bArt.base.X.Offset + bArt.slideX,
						bArt.base.Y.Scale,
						bArt.base.Y.Offset + bArt.slideY + dy
					)
				end
				if self._heroSheen and self._heroSheen.Parent then
					self._heroSheen.BackgroundTransparency = 0.82 + math.sin(animT * 0.85) * 0.045
				end
			end
			local pScale = 1 + (math.sin(animT * 2.3) * 0.5 + 0.5) * 0.16
			for i = #self._pulseDots, 1, -1 do
				local sc = self._pulseDots[i]
				if sc and sc.Parent then
					sc.Scale = pScale
				else
					table.remove(self._pulseDots, i)
				end
			end
		end))
	end

	if self._heroAutoPlay and #self._heroSlides > 1 then
		self:AddLoop("_heroAutoAdvance", 8.5, function()
			if not self._animations or not self._visible or self._heroHovered or self._chatOpen then
				return
			end
			if self.ActivePage and self.ActivePage.Id == "home" and #self._heroSlides > 1 then
				self:_renderHeroSlide(self._heroIndex + 1)
			end
		end)
	end

	return self
end

function Window:SetAnimations(enabled)
	self._animations = enabled == true
	return self
end

function Window:_registerPulseDot(dotFrame)
	if not dotFrame then
		return
	end
	local sc = create("UIScale", { Scale = 1 }, dotFrame)
	table.insert(self._pulseDots, sc)
end

function Window:_animateHomeEntrance()
	if not self._animations or self._destroyed then
		return
	end
	self:_staggerReveal(self._homeStaggerCards, "home_entrance", 0.032, 0.972)
end

local function mountBrandLogo(parent, px, zBase, logoUrl, fallbackKey, fallbackSize, fallbackCol)
	local fb = Icons.create(parent, fallbackKey or "vanadora", fallbackSize or math.floor(px * 0.58), fallbackCol or Color3.new(1, 1, 1), UDim2.fromScale(0.5, 0.5), zBase)
	if type(logoUrl) == "string" and logoUrl ~= "" then
		local img = create("ImageLabel", {
			Name = "BrandLogoImage",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(px, px),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "",
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = zBase + 1,
		}, parent)
		Util.resolveImageAsync(logoUrl, function(resolved)
			if resolved and resolved ~= "" and img.Parent then
				img.Image = resolved
				local function hideFb()
					if fb and fb.holder and fb.holder.Parent then
						fb.holder.Visible = false
					end
				end
				if not string.match(resolved, "^https?://") then
					hideFb()
				else
					pcall(function()
						if img.IsLoaded then
							hideFb()
						else
							connectOnce(img:GetPropertyChangedSignal("IsLoaded"), function()
								if img.Parent and img.IsLoaded then
									hideFb()
								end
							end)
						end
					end)
				end
			end
		end)
	end
	return fb
end

function Window:_buildLeftRail(root, totalH)
	local C = self.Colors
	local rail = create("Frame", {
		Name = "LeftRail",
		Position = UDim2.fromOffset(18, 18),
		Size = UDim2.fromOffset(64, totalH - 36),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, root)
	self._leftRail = rail
	corner(rail, R.Rail)
	gradient(rail, 90, {
		ColorSequenceKeypoint.new(0, C.railTop),
		ColorSequenceKeypoint.new(1, C.railBot),
	})
	-- Borderless: the rail gradient already separates it from the shell.

	local logoBtn = create("TextButton", {
		Name = "BrandMark",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 15),
		Size = UDim2.fromOffset(44, 44),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 6,
	}, rail)
	local logoScale = create("UIScale", { Scale = 1 }, logoBtn)
	mountBrandLogo(logoBtn, 44, 7, self.LogoUrl, self.Logo or "vanadora", 24, C.cream)
	attachPressBounce(logoBtn, logoScale, 0.90, 1.11)
	logoBtn.MouseEnter:Connect(function()
		Util.playSound("hover")
		tween(logoScale, T.Smooth, { Scale = 1.09 })
		if self._animations then
			tween(logoBtn, T.Silk, { Rotation = -4 })
		end
	end)
	logoBtn.MouseLeave:Connect(function()
		tween(logoScale, T.Smooth, { Scale = 1 })
		tween(logoBtn, T.Silk, { Rotation = 0 })
	end)
	logoBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		self:SelectPage("home")
	end)

	local navIndicator = create("Frame", {
		Name = "NavActiveIndicator",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(3, 101),
		Size = UDim2.fromOffset(3.5, 22),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 9,
	}, rail)
	corner(navIndicator, 999)
	gradient(navIndicator, 90, {
		ColorSequenceKeypoint.new(0, C.cream),
		ColorSequenceKeypoint.new(0.55, C.coral),
		ColorSequenceKeypoint.new(1, C.coralSoft),
	})
	self._navIndicator = navIndicator

	self._navHolder = create("Frame", {
		Name = "NavIcons",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 82),
		Size = UDim2.new(1, 0, 0, 380),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, rail)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, self._navHolder)

	local addSlot = create("Frame", {
		Name = "QuickAddSlot",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -18),
		Size = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, rail)
	Util.addDashedOutline(addSlot, UDim2.fromOffset(40, 40), 11, C.dashed, 4.5, 3.5, 1.2, 0.25, 6)

	local addBtn = create("TextButton", {
		Name = "QuickAddButton",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(25, 25),
		BackgroundColor3 = C.coral,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 7,
	}, addSlot)
	corner(addBtn, 999)
	local addSc = create("UIScale", { Scale = 1 }, addBtn)
	Icons.create(addBtn, "plus", 12, C.white, UDim2.fromScale(0.5, 0.5), 8)
	attachPressBounce(addBtn, addSc, 0.88, 1.12)
	addBtn.MouseEnter:Connect(function()
		tween(addSc, T.Spring, { Scale = 1.14 })
		if self._animations then
			tween(addBtn, T.Spring, { Rotation = 90 })
		end
	end)
	addBtn.MouseLeave:Connect(function()
		tween(addSc, T.Fast, { Scale = 1 })
		tween(addBtn, T.Fast, { Rotation = 0 })
	end)
	addBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		if type(self._onQuickAdd) == "function" then
			safeCall(self._onQuickAdd)
		else
			self:Notify({
				Title = self.Title,
				Content = "Quick action triggered. Bind OnQuickAdd to run your loader.",
				Type = "info",
				Duration = 2.4,
			})
		end
	end)
end

function Window:_addRailButton(id, iconName, title, order)
	local C = self.Colors
	local btn = create("TextButton", {
		Name = "Nav_" .. tostring(id),
		LayoutOrder = order,
		Size = UDim2.fromOffset(42, 38),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 7,
	}, self._navHolder)

	local glow = Util.addFeatheredGlow(btn, "ActiveGlow", UDim2.fromScale(0.5, 0.5), 46, 46, C.coral, 5, 0.94, 0.58, 6)
	glow.Visible = false

	local ic = Icons.create(btn, iconName, 19, C.white, UDim2.fromScale(0.5, 0.5), 8, C.railTop)
	local sc = create("UIScale", { Scale = 1 }, ic.holder)

	attachPressBounce(btn, sc, 0.86, 1.14)
	btn.MouseEnter:Connect(function()
		Util.playSound("hover")
		tween(sc, T.Spring, { Scale = 1.15 })
		if not self.ActivePage or self.ActivePage.Id ~= id then
			ic.setTransparency(0, T.Fast)
		end
	end)
	btn.MouseLeave:Connect(function()
		tween(sc, T.Fast, { Scale = 1 })
		if not self.ActivePage or self.ActivePage.Id ~= id then
			ic.setTransparency(0.22, T.Fast)
		end
	end)
	btn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		self:SelectPage(id)
	end)

	self._navButtons[id] = { btn = btn, glow = glow, icon = ic, scale = sc, order = order, title = title }
end

local function playerHeadshot(userId)
	local uid = tonumber(userId) or 0
	if uid > 0 then
		return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(math.floor(uid)) .. "&w=100&h=100"
	end
	return nil
end

local function makeHeadshotAvatar(parent, userId, px, zBase, fallbackIdx, imageOverride)
	local imgUrl = imageOverride or playerHeadshot(userId)
	if imgUrl then
		local holder = create("Frame", {
			Name = "PlayerAvatar",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(px, px),
			BackgroundColor3 = Color3.fromHex("#3B1A1C"),
			ClipsDescendants = true,
			BorderSizePixel = 0,
			ZIndex = zBase,
		}, parent)
		corner(holder, 999)
		local img = create("ImageLabel", {
			Name = "HeadshotImage",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "",
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = zBase + 1,
		}, holder)
		corner(img, 999)
		if imageOverride then
			Util.applyImage(img, imgUrl, false, 0)
		else
			task.spawn(function()
				local ok, content = pcall(function()
					local ready, thumb = Players:GetUserThumbnailAsync(tonumber(userId), Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
					return ready and thumb or nil
				end)
				if ok and type(content) == "string" and content ~= "" and img.Parent then
					img.Image = content
				elseif img.Parent then
					AnimeArt.Avatar(holder, fallbackIdx or 1, px, zBase + 1)
				end
			end)
		end
		return holder
	end
	return AnimeArt.Avatar(parent, fallbackIdx or 1, px, zBase)
end

function Window:_buildRightRails(root, totalW, totalH)
	local C = self.Colors
	local rx = totalW - 18 - 64

	local topH = math.floor((totalH - 52) * 0.655)
	local topRail = create("Frame", {
		Name = "FriendsRail",
		Position = UDim2.fromOffset(rx, 18),
		Size = UDim2.fromOffset(64, topH),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, root)
	self._friendsRail = topRail
	corner(topRail, R.Rail)
	gradient(topRail, 90, {
		ColorSequenceKeypoint.new(0, C.railTop),
		ColorSequenceKeypoint.new(1, C.railBot),
	})
	stroke(topRail, C.border, 1, 0.24)

	local lp = Players.LocalPlayer
	local selfUid = self.AvatarUserId or (lp and lp.UserId) or 0
	local selfWrap = create("TextButton", {
		Name = "SelfAvatar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
		Size = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 7,
	}, topRail)
	-- Borderless avatar ring.

	corner(selfWrap, 999)
	makeHeadshotAvatar(selfWrap, selfUid, 40, 7, 1, self.AvatarImage)
	selfWrap.MouseButton1Click:Connect(function()
		Util.playSound("click")
		local pCount = #Players:GetPlayers()
		self:Notify({
			Title = self.UserName,
			Content = "Executor: " .. Util.getExecutorName() .. " | Server: " .. tostring(pCount) .. " | " .. tostring(self:GetActiveToggleCount()) .. " active",
			Type = "info",
			Duration = 2.6,
		})
	end)

	local countPill = create("TextButton", {
		Name = "OnlineCountPill",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 60),
		Size = UDim2.fromOffset(44, 18),
		BackgroundColor3 = C.cardInner:Lerp(C.green, 0.16),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 7,
	}, topRail)
	corner(countPill, 999)
	stroke(countPill, C.green, 1, 0.35)
	local cDot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 6, 0.5, 0),
		Size = UDim2.fromOffset(5, 5),
		BackgroundColor3 = C.green,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, countPill)
	corner(cDot, 999)
	self:_registerPulseDot(cDot)
	self._onlineCountLbl = label({
		Position = UDim2.fromOffset(13, 0),
		Size = UDim2.new(1, -16, 1, 0),
		Text = "1",
		TextSize = 10,
		Font = F.Bold,
		TextColor3 = C.green,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 8,
	}, countPill)
	countPill.MouseButton1Click:Connect(function()
		Util.playSound("click")
		self:OpenChat(nil, "players")
	end)

	local pScroll = create("ScrollingFrame", {
		Name = "LivePlayersScroll",
		Position = UDim2.fromOffset(4, 86),
		Size = UDim2.new(1, -8, 1, -96),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
		ZIndex = 7,
	}, topRail)
	Util.padding(pScroll, 2, 0, 4, 0)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 9),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, pScroll)
	self._railPlayersScroll = pScroll

	local tip = create("Frame", {
		Name = "RailPlayerTip",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromOffset(rx - 8, 110),
		Size = UDim2.fromOffset(136, 28),
		BackgroundColor3 = C.railTop,
		Visible = false,
		BorderSizePixel = 0,
		ZIndex = 48,
	}, root)
	corner(tip, 999)
	stroke(tip, C.coralSoft, 1, 0.35)
	local tipLbl = label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		Text = "",
		TextSize = 11.5,
		Font = F.Bold,
		TextColor3 = C.white,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 49,
	}, tip)
	self._railTip = tip
	self._railTipLbl = tipLbl

	self._rebuildRailPlayers = function()
		if self._destroyed or not pScroll.Parent then
			return
		end
		for _, ch in ipairs(pScroll:GetChildren()) do
			if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then
				ch:Destroy()
			end
		end
		local list = Players:GetPlayers()
		self._onlineCountLbl.Text = tostring(#list)
		local others = {}
		local me = Players.LocalPlayer
		for _, pl in ipairs(list) do
			if pl ~= me then
				table.insert(others, pl)
			end
		end
		if #others == 0 then
			local solo = create("Frame", {
				Size = UDim2.fromOffset(48, 56),
				BackgroundTransparency = 1,
				ZIndex = 8,
			}, pScroll)
			Icons.create(solo, "users", 16, C.textDim, UDim2.new(0.5, 0, 0, 18), 8)
			label({
				Position = UDim2.fromOffset(0, 32),
				Size = UDim2.new(1, 0, 0, 14),
				Text = "Solo",
				TextSize = 8.2,
				Font = F.Medium,
				TextColor3 = C.textMuted,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 8,
			}, solo)
			return
		end
		for i, pl in ipairs(others) do
			local isTarget = self._chatTarget == pl
			local isSpec = self._spectatingPlayer == pl
			local slot = create("TextButton", {
				Name = "Player_" .. tostring(pl.UserId or i),
				LayoutOrder = i,
				Size = UDim2.fromOffset(38, 38),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 8,
			}, pScroll)
			corner(slot, 999)
			local sStroke = stroke(slot, isSpec and C.cream or (isTarget and C.coralSoft or C.border), isTarget and 1.8 or 1.1, isTarget and 0.05 or 0.45)
			local fSc = create("UIScale", { Scale = 1 }, slot)
			makeHeadshotAvatar(slot, pl.UserId, 36, 8, (i % 16) + 1)

			local dot = create("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 1, 0, -1),
				Size = UDim2.fromOffset(8, 8),
				BackgroundColor3 = isSpec and C.cream or C.green,
				BorderSizePixel = 0,
				ZIndex = 11,
			}, slot)
			corner(dot, 999)
			stroke(dot, C.railTop, 1.5)

			slot.MouseEnter:Connect(function()
				Util.playSound("hover")
				tween(fSc, T.Fast, { Scale = 1.09 })
				tween(sStroke, T.Fast, { Color = C.coralSoft, Transparency = 0.08 })
				local dName = tostring(pl.DisplayName or pl.Name)
				tipLbl.Text = dName .. "  ·  Chat"
				tip.Size = UDim2.fromOffset(math.clamp(#tipLbl.Text * 6.8 + 26, 98, 210), 28)
				local relY = math.clamp(slot.AbsolutePosition.Y - root.AbsolutePosition.Y + 19, 86, topH)
				if root.AbsoluteSize.Y <= 1 then
					relY = 104 + (i - 1) * 46
				end
				tip.Position = UDim2.fromOffset(rx - 8, relY)
				tip.Visible = not self._chatOpen
			end)
			slot.MouseLeave:Connect(function()
				tween(fSc, T.Fast, { Scale = 1 })
				local act = self._chatTarget == pl
				tween(sStroke, T.Fast, { Color = act and C.coralSoft or C.border, Transparency = act and 0.05 or 0.45 })
				tip.Visible = false
			end)
			slot.MouseButton1Click:Connect(function()
				Util.playSound("click")
				tip.Visible = false
				self:OpenChat(pl, "dm")
			end)
		end
	end

	self._rebuildRailPlayers()
	if Players.PlayerAdded then
		self.maid:Give(Players.PlayerAdded:Connect(function(pl)
			self._rebuildRailPlayers()
			if self._rebuildChatPlayers then
				self._rebuildChatPlayers()
			end
			if self._hookPlayerChatted then
				self._hookPlayerChatted(pl)
			end
			self:PushChatMessage({
				Sender = "System",
				Text = tostring(pl.DisplayName or pl.Name) .. " joined the server.",
				Channel = "server",
				IsSystem = true,
			})
		end))
	end
	if Players.PlayerRemoving then
		self.maid:Give(Players.PlayerRemoving:Connect(function(pl)
			if self._playerChattedConns[pl] then
				pcall(function()
					self._playerChattedConns[pl]:Disconnect()
				end)
				self._playerChattedConns[pl] = nil
			end
			if self._spectatingPlayer == pl then
				self:_stopSpectate()
			end
			if self._chatTarget == pl then
				self._chatTarget = nil
				if self._syncChatHeader then
					self._syncChatHeader()
				end
			end
			self:PushChatMessage({
				Sender = "System",
				Text = tostring(pl.DisplayName or pl.Name) .. " left the server.",
				Channel = "server",
				IsSystem = true,
			})
			task.defer(function()
				if not self._destroyed then
					self._rebuildRailPlayers()
					if self._rebuildChatPlayers then
						self._rebuildChatPlayers()
					end
				end
			end)
		end))
	end

	local botY = 18 + topH + 14
	local botH = totalH - botY - 18
	local botRail = create("Frame", {
		Name = "CommunityRail",
		Position = UDim2.fromOffset(rx, botY),
		Size = UDim2.fromOffset(64, botH),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 5,
	}, root)
	self._communityRail = botRail
	corner(botRail, R.Rail)
	gradient(botRail, 90, {
		ColorSequenceKeypoint.new(0, C.railTop),
		ColorSequenceKeypoint.new(1, C.railBot),
	})
	stroke(botRail, C.border, 1, 0.24)

	local function makeChatRailBtn(name, yPos, iconKey, bg, hoverBg, iconCol, onClick)
		local b = create("TextButton", {
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, yPos),
			Size = UDim2.fromOffset(38, 38),
			BackgroundColor3 = bg,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 7,
		}, botRail)
		corner(b, 999)
		local bs = stroke(b, C.border, 1, 0.26)
		local sc = create("UIScale", { Scale = 1 }, b)
		Icons.create(b, iconKey, 16, iconCol, UDim2.fromScale(0.5, 0.5), 8)
		b.MouseEnter:Connect(function()
			Util.playSound("hover")
			tween(b, T.Fast, { BackgroundColor3 = hoverBg })
			tween(bs, T.Fast, { Color = C.coralSoft, Transparency = 0.12 })
			tween(sc, T.Spring, { Scale = 1.09 })
		end)
		b.MouseLeave:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = bg })
			tween(bs, T.Fast, { Color = C.border, Transparency = 0.32 })
			tween(sc, T.Fast, { Scale = 1 })
		end)
		b.MouseButton1Click:Connect(function()
			Util.playSound("click")
			onClick()
		end)
		return b
	end

	local serverBtn = makeChatRailBtn("ServerChatBtn", 18, "chat", C.coral, C.coralSoft, C.white, function()
		if self._chatOpen and self._chatTab == "server" then
			self:CloseChat()
		else
			self:OpenChat(nil, "server")
		end
	end)
	local unreadBadge = create("Frame", {
		Name = "ChatUnreadBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 3, 0, -3),
		Size = UDim2.fromOffset(17, 17),
		BackgroundColor3 = C.cream,
		Visible = false,
		BorderSizePixel = 0,
		ZIndex = 11,
	}, serverBtn)
	corner(unreadBadge, 999)
	stroke(unreadBadge, C.railTop, 1.5)
	self._chatUnreadBadge = unreadBadge
	self._chatUnreadLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = "0",
		TextSize = 7.8,
		Font = F.Black,
		TextColor3 = C.creamDark,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 12,
	}, unreadBadge)

	local globalBtn = makeChatRailBtn("GlobalChatBtn", 72, "globe", C.violet, C.violetSoft, C.white, function()
		if self._chatOpen and self._chatTab == "global" then
			self:CloseChat()
		else
			self:OpenChat(nil, "global")
		end
	end)
	local gBadge = create("Frame", {
		Name = "GlobalUnreadBadge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 3, 0, -3),
		Size = UDim2.fromOffset(17, 17),
		BackgroundColor3 = C.cream,
		Visible = false,
		BorderSizePixel = 0,
		ZIndex = 11,
	}, globalBtn)
	corner(gBadge, 999)
	stroke(gBadge, C.railTop, 1.5)
	self._globalUnreadBadge = gBadge
	self._globalUnreadLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = "0",
		TextSize = 8.5,
		Font = F.Black,
		TextColor3 = C.creamDark,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 12,
	}, gBadge)

	makeChatRailBtn("PlayersDirBtn", 126, "users", C.searchBg, C.cardHover, C.cream, function()
		if self._chatOpen and self._chatTab == "players" then
			self:CloseChat()
		else
			self:OpenChat(nil, "players")
		end
	end)
end

function Window:_stopSpectate()
	if not self._spectatingPlayer then
		return
	end
	self._spectatingPlayer = nil
	pcall(function()
		local cam = Workspace.CurrentCamera
		local me = Players.LocalPlayer
		local hum = me and me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		if cam then
			cam.CameraSubject = hum or self._origCameraSubject
		end
	end)
	self._origCameraSubject = nil
	if self._rebuildRailPlayers then
		self._rebuildRailPlayers()
	end
	if self._syncChatHeader then
		self._syncChatHeader()
	end
end

function Window:_spectatePlayer(pl)
	if not pl then
		return
	end
	if self._spectatingPlayer == pl then
		self:_stopSpectate()
		self:Notify({ Title = "Spectate", Content = "Returned camera to your character.", Type = "info", Duration = 1.8 })
		return
	end
	local ok = pcall(function()
		local cam = Workspace.CurrentCamera
		local hum = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
		if not cam or not hum then
			error("no humanoid")
		end
		if not self._origCameraSubject then
			self._origCameraSubject = cam.CameraSubject
		end
		cam.CameraSubject = hum
	end)
	if ok then
		self._spectatingPlayer = pl
		self:Notify({ Title = "Spectating", Content = "Viewing " .. tostring(pl.DisplayName or pl.Name) .. ".", Type = "info", Duration = 2 })
		if self._rebuildRailPlayers then
			self._rebuildRailPlayers()
		end
		if self._syncChatHeader then
			self._syncChatHeader()
		end
	else
		self:Notify({ Title = "Spectate", Content = "Target character not spawned.", Type = "warning", Duration = 2 })
	end
end

function Window:_teleportToPlayer(pl)
	if not pl then
		return
	end
	local ok = pcall(function()
		local me = Players.LocalPlayer
		local myHrp = me and me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local targetHrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		if not myHrp or not targetHrp then
			error("missing hrp")
		end
		myHrp.CFrame = targetHrp.CFrame * CFrame.new(0, 0, 3.2)
	end)
	if ok then
		self:Notify({ Title = "Teleport", Content = "Moved near " .. tostring(pl.DisplayName or pl.Name) .. ".", Type = "success", Duration = 1.8 })
	else
		self:Notify({ Title = "Teleport", Content = "Could not locate player character.", Type = "warning", Duration = 2 })
	end
end

function Window:_buildChatDrawer(root, totalW, totalH)
	local C = self.Colors
	local dw = 408
	local dh = totalH - 52
	local drawer = create("Frame", {
		Name = "ChatDrawer",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromOffset(totalW - 92, 26),
		Size = UDim2.fromOffset(dw, dh),
		BackgroundColor3 = C.white,
		Visible = false,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 44,
	}, root)
	corner(drawer, 22)
	gradient(drawer, 145, {
		ColorSequenceKeypoint.new(0, C.railTop:Lerp(C.shellTop, 0.28)),
		ColorSequenceKeypoint.new(1, C.railBot:Lerp(C.cardTop, 0.22)),
	})
	stroke(drawer, C.coralSoft, 1.3, 0.28)
	local dScale = create("UIScale", { Scale = 1 }, drawer)
	self._chatDrawer = drawer
	self._chatScale = dScale

	local hdr = create("Frame", {
		Position = UDim2.fromOffset(16, 13),
		Size = UDim2.new(1, -32, 0, 42),
		BackgroundTransparency = 1,
		ZIndex = 45,
	}, drawer)

	local hBadge = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = C.coral,
		BorderSizePixel = 0,
		ZIndex = 46,
	}, hdr)
	corner(hBadge, 11)
	local hIcon = Icons.create(hBadge, "chat", 17, C.white, UDim2.fromScale(0.5, 0.5), 47)

	local hTitle = label({
		Position = UDim2.fromOffset(46, 1),
		Size = UDim2.new(1, -172, 0, 21),
		Text = "Server Chat",
		TextSize = 16.5,
		Font = F.Bold,
		TextColor3 = C.white,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 46,
	}, hdr)
	local hSub = label({
		Position = UDim2.fromOffset(46, 22),
		Size = UDim2.new(1, -172, 0, 16),
		Text = "Live Roblox server feed",
		TextSize = 11.2,
		Font = F.Medium,
		TextColor3 = C.textSoft,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 46,
	}, hdr)

	local function makeHdrBtn(name, xFromRight, wBtn, bg, strokeCol, txt, iconKey, iconCol, onClick)
		local b = create("TextButton", {
			Name = name,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -xFromRight, 0.5, 0),
			Size = UDim2.fromOffset(wBtn or 28, 28),
			BackgroundColor3 = bg,
			AutoButtonColor = false,
			Text = txt or "",
			TextSize = 10.5,
			Font = F.Black,
			TextColor3 = iconCol or C.cream,
			BorderSizePixel = 0,
			ZIndex = 46,
		}, hdr)
		corner(b, 999)
		stroke(b, strokeCol or C.border, 1, 0.30)
		if iconKey then
			Icons.create(b, iconKey, 12, iconCol or C.textSoft, UDim2.fromScale(0.5, 0.5), 47)
		end
		b.MouseButton1Click:Connect(function()
			Util.playSound("click")
			onClick(b)
		end)
		return b
	end

	local sizeBtn = makeHdrBtn("ChatFontBtn", 96, 32, C.searchBg, C.border, "A+", nil, C.cream, function()
		local cur = self._chatFontSize
		local nxt = cur < 16 and 16.5 or (cur < 18 and 18.5 or 14.5)
		self:SetChatFontSize(nxt)
	end)
	self._chatFontBtn = sizeBtn

	local syncBtn = makeHdrBtn("ChatSyncBtn", 64, 28, C.searchBg, C.border, "", "refresh", C.violetSoft, function()
		if self._chatTab == "global" then
			self:RefreshGlobalChat(true)
		else
			if self._rebuildRailPlayers then
				self._rebuildRailPlayers()
			end
			if self._rebuildChatPlayers then
				self._rebuildChatPlayers()
			end
			self._renderChatFeed()
		end
	end)

	local clrBtn = makeHdrBtn("ChatClearBtn", 32, 28, C.searchBg, C.border, "", "trash", C.textSoft, function()
		local tab = self._chatTab
		local kept = {}
		for _, m in ipairs(self._chatMessages) do
			if m.Channel ~= tab then
				table.insert(kept, m)
			end
		end
		self._chatMessages = kept
		if tab == "global" then
			table.clear(self._globalSeenIds)
		end
		self._renderChatFeed()
	end)

	makeHdrBtn("ChatCloseBtn", 0, 28, C.tagBg, C.coralSoft, "", "close", C.white, function()
		self:CloseChat()
	end)

	local tabRow = create("Frame", {
		Position = UDim2.fromOffset(16, 62),
		Size = UDim2.new(1, -32, 0, 36),
		BackgroundColor3 = C.cardInner,
		BorderSizePixel = 0,
		ZIndex = 45,
	}, drawer)
	corner(tabRow, 999)
	stroke(tabRow, C.border, 1, 0.26)

	local tabBtns = {}
	local tabDefs = {
		{ id = "server", text = "Server", col = C.coral },
		{ id = "global", text = "Global", col = C.violet },
		{ id = "dm", text = "Direct", col = C.coralSoft },
		{ id = "players", text = "Players", col = C.coral },
	}
	local tw = math.floor((dw - 40) / 4)
	for i, td in ipairs(tabDefs) do
		local tb = create("TextButton", {
			Name = "ChatTab_" .. td.id,
			Position = UDim2.fromOffset(4 + (i - 1) * tw, 4),
			Size = UDim2.fromOffset(tw, 28),
			BackgroundColor3 = td.col,
			BackgroundTransparency = td.id == "server" and 0 or 1,
			AutoButtonColor = false,
			Text = td.text,
			TextSize = 11.8,
			Font = F.Bold,
			TextColor3 = td.id == "server" and C.white or C.textSoft,
			BorderSizePixel = 0,
			ZIndex = 46,
		}, tabRow)
		corner(tb, 999)
		tabBtns[td.id] = tb
		tb.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self._chatTab = td.id
			if td.id == "global" then
				self._globalUnread = 0
				if self._globalUnreadBadge then
					self._globalUnreadBadge.Visible = false
				end
				self:RefreshGlobalChat(false)
			elseif td.id == "server" or td.id == "dm" then
				self._chatUnread = 0
				if self._chatUnreadBadge then
					self._chatUnreadBadge.Visible = false
				end
			end
			self._syncChatHeader()
		end)
	end

	local statusStrip = create("Frame", {
		Name = "ChatStatusStrip",
		Position = UDim2.fromOffset(16, 105),
		Size = UDim2.new(1, -32, 0, 28),
		BackgroundColor3 = C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 45,
	}, drawer)
	corner(statusStrip, 10)
	local statusStripStroke = stroke(statusStrip, C.border, 0.9, 0.38)

	local liveDot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = C.green,
		BorderSizePixel = 0,
		ZIndex = 46,
	}, statusStrip)
	corner(liveDot, 999)

	local statusStripLbl = label({
		Position = UDim2.fromOffset(23, 0),
		Size = UDim2.new(1, -102, 1, 0),
		Text = "TCS LIVE · Real Roblox chat",
		TextSize = 10.6,
		Font = F.Bold,
		TextColor3 = C.green,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 46,
	}, statusStrip)

	local stripAction = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.fromOffset(70, 20),
		BackgroundColor3 = C.cardInner,
		AutoButtonColor = false,
		Text = "Copy Link",
		TextSize = 9.2,
		Font = F.Bold,
		TextColor3 = C.cream,
		BorderSizePixel = 0,
		ZIndex = 46,
	}, statusStrip)
	corner(stripAction, 999)
	stripAction.MouseButton1Click:Connect(function()
		Util.playSound("click")
		if self._chatTab == "global" then
			Util.copyToClipboard(self._globalChat.Room)
			self:Notify({ Title = "Global Room", Content = "Copied room #" .. self._globalChat.Room, Type = "success", Duration = 2.2 })
		elseif type(self._onHubLinkClick) == "function" then
			safeCall(self._onHubLinkClick)
		else
			Util.copyToClipboard(self._discordUrl)
			self:Notify({ Title = self.Title, Content = "Hub link copied to clipboard!", Type = "success", Duration = 2.2 })
		end
	end)

	local dmBar = create("Frame", {
		Name = "ChatDmBar",
		Position = UDim2.fromOffset(16, 105),
		Size = UDim2.new(1, -32, 0, 50),
		BackgroundColor3 = C.searchBg,
		Visible = false,
		BorderSizePixel = 0,
		ZIndex = 45,
	}, drawer)
	corner(dmBar, 14)
	stroke(dmBar, C.coralSoft, 1.1, 0.38)
	local dmAvSlot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		BackgroundTransparency = 1,
		ZIndex = 46,
	}, dmBar)
	local dmNameLbl = label({
		Position = UDim2.fromOffset(48, 7),
		Size = UDim2.new(1, -154, 0, 18),
		Text = "Select a player",
		TextSize = 13.5,
		Font = F.Bold,
		TextColor3 = C.white,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 46,
	}, dmBar)
	local dmUserLbl = label({
		Position = UDim2.fromOffset(48, 26),
		Size = UDim2.new(1, -154, 0, 16),
		Text = "Real whisper (/w)",
		TextSize = 11.0,
		Font = F.Medium,
		TextColor3 = C.cream,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 46,
	}, dmBar)

	local function makeDmAction(name, xFromRight, iconKey, col, fn)
		local ab = create("TextButton", {
			Name = name,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -xFromRight, 0.5, 0),
			Size = UDim2.fromOffset(30, 30),
			BackgroundColor3 = C.cardInner,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 46,
		}, dmBar)
		corner(ab, 999)
		stroke(ab, C.border, 1, 0.26)
		Icons.create(ab, iconKey, 13, col, UDim2.fromScale(0.5, 0.5), 47)
		ab.MouseButton1Click:Connect(function()
			Util.playSound("click")
			fn()
		end)
		return ab
	end
	makeDmAction("DmSpecBtn", 74, "eye", C.cream, function()
		self:_spectatePlayer(self._chatTarget)
	end)
	makeDmAction("DmTpBtn", 40, "compass", C.coralSoft, function()
		self:_teleportToPlayer(self._chatTarget)
	end)
	makeDmAction("DmCopyBtn", 6, "copy", C.textSoft, function()
		if self._chatTarget then
			Util.copyToClipboard(self._chatTarget.Name)
			self:Notify({ Title = "Copied", Content = "@" .. tostring(self._chatTarget.Name) .. " copied.", Type = "success", Duration = 1.8 })
		end
	end)

	local feed = create("ScrollingFrame", {
		Name = "ChatFeed",
		Position = UDim2.fromOffset(16, 140),
		Size = UDim2.new(1, -32, 1, -210),
		BackgroundColor3 = C.cardInner,
		BackgroundTransparency = 0.20,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.coral,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
		ZIndex = 45,
	}, drawer)
	corner(feed, 16)
	stroke(feed, C.border, 1, 0.34)
	Util.padding(feed, 10, 10, 10, 10)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, feed)
	self._chatFeed = feed

	local playersWrap = create("Frame", {
		Name = "ChatPlayersWrap",
		Position = UDim2.fromOffset(16, 106),
		Size = UDim2.new(1, -32, 1, -122),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 45,
	}, drawer)

	local filterPill = create("Frame", {
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = C.cardInner,
		BorderSizePixel = 0,
		ZIndex = 46,
	}, playersWrap)
	corner(filterPill, 999)
	stroke(filterPill, C.border, 1, 0.30)
	Icons.create(filterPill, "search", 15, C.textSoft, UDim2.new(0, 16, 0.5, 0), 47)
	local filterBox = create("TextBox", {
		Name = "PlayerFilterInput",
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -46, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Search server players...",
		PlaceholderColor3 = C.textMuted,
		TextColor3 = C.white,
		TextSize = 13,
		Font = F.Regular,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 47,
	}, filterPill)

	local pList = create("ScrollingFrame", {
		Name = "ChatPlayersList",
		Position = UDim2.fromOffset(0, 46),
		Size = UDim2.new(1, 0, 1, -46),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.coral,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
		ZIndex = 46,
	}, playersWrap)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, pList)

	local composer = create("Frame", {
		Name = "ChatComposer",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -14),
		Size = UDim2.new(1, -32, 0, 48),
		BackgroundColor3 = C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 46,
	}, drawer)
	corner(composer, 999)
	-- Borderless chat composer.
	local cStroke = nil

	local msgBox = create("TextBox", {
		Name = "ChatInput",
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -66, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Message Roblox server...",
		PlaceholderColor3 = C.textMuted,
		TextColor3 = C.white,
		TextSize = self._chatFontSize,
		Font = F.Regular,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 47,
	}, composer)
	self._chatInput = msgBox
	msgBox.Focused:Connect(function()
		-- stroke removed: tween(cStroke, T.Fast, { Color = self._chatTab == "global" and C.viole
	end)
	msgBox.FocusLost:Connect(function(enterPressed)
		-- stroke removed: tween(cStroke, T.Fast, { Color = C.border, Transparency = 0.22 })
		if enterPressed and msgBox.Text:match("%S") then
			local txt = msgBox.Text
			msgBox.Text = ""
			self:_sendChatMessage(txt)
		end
	end)

	local sendBtn = create("TextButton", {
		Name = "ChatSendBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -5, 0.5, 0),
		Size = UDim2.fromOffset(38, 38),
		BackgroundColor3 = C.coral,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 47,
	}, composer)
	corner(sendBtn, 999)
	Icons.create(sendBtn, "arrowright", 16, C.white, UDim2.fromScale(0.52, 0.5), 48)
	sendBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		if msgBox.Text:match("%S") then
			local txt = msgBox.Text
			msgBox.Text = ""
			self:_sendChatMessage(txt)
		end
	end)

	self._renderChatFeed = function()
		if self._destroyed or not feed.Parent then
			return
		end
		for _, ch in ipairs(feed:GetChildren()) do
			if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then
				ch:Destroy()
			end
		end
		local bodySz = self._chatFontSize
		local nameSz = math.max(11.5, bodySz - 1.5)
		local metaSz = math.max(9.8, bodySz - 3.8)
		local sysSz = math.max(11, bodySz - 2.5)
		msgBox.TextSize = math.min(17, bodySz)

		local shown = 0
		local target = self._chatTarget
		local me = Players.LocalPlayer
		local myUid = me and me.UserId or 0
		for i, m in ipairs(self._chatMessages) do
			local include = false
			if self._chatTab == "global" then
				include = m.Channel == "global"
			elseif self._chatTab == "dm" then
				if target then
					include = (m.Channel == "dm") and (
						m.UserId == target.UserId
						or m.TargetUserId == target.UserId
						or (m.TargetName and string.lower(m.TargetName) == string.lower(target.Name))
					)
				else
					include = m.Channel == "dm"
				end
			else
				include = m.Channel == "server"
			end
			if include then
				shown += 1
				if m.IsSystem then
					local sysRow = create("Frame", {
						LayoutOrder = i,
						Size = UDim2.new(1, 0, 0, 22),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						ZIndex = 46,
					}, feed)
					label({
						Size = UDim2.new(1, 0, 0, 20),
						AutomaticSize = Enum.AutomaticSize.Y,
						Text = "— " .. tostring(m.Text) .. " —",
						TextSize = sysSz,
						Font = F.Medium,
						TextColor3 = C.textMuted,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextWrapped = true,
						ZIndex = 47,
					}, sysRow)
				else
					local isSelf = myUid > 0 and m.UserId == myUid
					local isDm = m.Channel == "dm"
					local isGlobal = m.Channel == "global"
					local rowBg = isGlobal and (isSelf and C.cardHover:Lerp(C.violet, 0.22) or C.cardTop:Lerp(C.violet, 0.10))
						or (isDm and C.cardHover:Lerp(C.coralSoft, 0.18)
						or (isSelf and C.cardHover:Lerp(C.coral, 0.16) or C.cardTop:Lerp(C.cardHover, 0.45)))
					local rowStroke = isGlobal and C.violetSoft or (isDm and C.cream or (isSelf and C.coralSoft or C.border))

					local row = create("Frame", {
						LayoutOrder = i,
						Size = UDim2.new(1, 0, 0, 48),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundColor3 = rowBg,
						BorderSizePixel = 0,
						ZIndex = 46,
					}, feed)
					corner(row, 13)
					stroke(row, rowStroke, 1.0, 0.48)
					Util.padding(row, 9, 11, 9, 10)

					local avBox = create("Frame", {
						Position = UDim2.fromOffset(0, 1),
						Size = UDim2.fromOffset(32, 32),
						BackgroundTransparency = 1,
						ZIndex = 47,
					}, row)
					makeHeadshotAvatar(avBox, m.UserId, 32, 47, (i % 16) + 1)

					local suffix = ""
					if m.IsLocal then
						suffix = "  ·  LOCAL"
					elseif isDm then
						suffix = "  ·  DM"
					elseif isGlobal and type(m.GameName) == "string" and m.GameName ~= "" then
						suffix = "  ·  " .. m.GameName
					end
					local nameCol = isGlobal and (isSelf and C.cream or C.violetSoft)
						or (isDm and C.cream or (isSelf and C.coralSoft or C.cream))

					label({
						Position = UDim2.fromOffset(41, 0),
						Size = UDim2.new(1, -90, 0, math.ceil(nameSz + 4)),
						Text = tostring(m.Sender or "Player") .. suffix,
						TextSize = nameSz,
						Font = F.Bold,
						TextColor3 = nameCol,
						TextTruncate = Enum.TextTruncate.AtEnd,
						ZIndex = 47,
					}, row)
					label({
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.fromScale(1, 0),
						Size = UDim2.fromOffset(44, math.ceil(nameSz + 4)),
						Text = tostring(m.Time or ""),
						TextSize = metaSz,
						Font = F.Medium,
						TextColor3 = C.textMuted,
						TextXAlignment = Enum.TextXAlignment.Right,
						ZIndex = 47,
					}, row)
					label({
						Position = UDim2.fromOffset(41, math.ceil(nameSz + 6)),
						Size = UDim2.new(1, -41, 0, math.ceil(bodySz + 6)),
						AutomaticSize = Enum.AutomaticSize.Y,
						Text = tostring(m.Text or ""),
						TextSize = bodySz,
						Font = F.Regular,
						TextColor3 = C.white,
						TextWrapped = true,
						LineHeight = 1.18,
						TextYAlignment = Enum.TextYAlignment.Top,
						ZIndex = 47,
					}, row)
				end
			end
		end
		if shown == 0 then
			local empty = create("Frame", {
				Size = UDim2.new(1, 0, 0, 88),
				BackgroundTransparency = 1,
				ZIndex = 46,
			}, feed)
			local emptyText = "No messages yet. Say hello to the server!"
			if self._chatTab == "global" then
				emptyText = self._globalChat.Enabled
					and ("No global messages yet in #" .. self._globalChat.Room .. ".\nSend the first cross-server message below!")
					or "Global chat is disabled in config."
			elseif self._chatTab == "dm" then
				emptyText = target
					and ("Start whispering " .. tostring(target.DisplayName or target.Name) .. " below.")
					or "Click any player avatar on the right rail to start a DM."
			end
			label({
				Size = UDim2.fromScale(1, 1),
				Text = emptyText,
				TextSize = math.max(12.5, bodySz - 1.5),
				Font = F.Medium,
				TextColor3 = C.textMuted,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextWrapped = true,
				LineHeight = 1.25,
				ZIndex = 47,
			}, empty)
		end
		task.defer(function()
			if feed.Parent then
				feed.CanvasPosition = Vector2.new(0, 99999)
			end
		end)
	end

	self._rebuildChatPlayers = function()
		if self._destroyed or not pList.Parent then
			return
		end
		for _, ch in ipairs(pList:GetChildren()) do
			if not ch:IsA("UIListLayout") then
				ch:Destroy()
			end
		end
		local q = string.lower(tostring(self._chatFilter or ""))
		local me = Players.LocalPlayer
		local myHrp = me and me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local all = Players:GetPlayers()
		local count = 0
		for i, pl in ipairs(all) do
			local dName = tostring(pl.DisplayName or pl.Name)
			local uName = tostring(pl.Name)
			if q == "" or string.lower(dName):find(q, 1, true) or string.lower(uName):find(q, 1, true) then
				count += 1
				local isMe = pl == me
				local distStr = ""
				if not isMe and myHrp then
					local okD, d = pcall(function()
						local tHrp = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
						if tHrp then
							return math.floor((myHrp.Position - tHrp.Position).Magnitude)
						end
						return nil
					end)
					if okD and d then
						distStr = "  ·  " .. tostring(d) .. "m"
					end
				end
				local pr = create("Frame", {
					LayoutOrder = isMe and 0 or i,
					Size = UDim2.new(1, 0, 0, 58),
					BackgroundColor3 = C.cardTop:Lerp(C.cardHover, isMe and 0.65 or 0.35),
					BorderSizePixel = 0,
					ZIndex = 47,
				}, pList)
				corner(pr, 14)
				stroke(pr, isMe and C.cream or C.border, 1, isMe and 0.30 or 0.36)

				local av = create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 10, 0.5, 0),
					Size = UDim2.fromOffset(36, 36),
					BackgroundTransparency = 1,
					ZIndex = 48,
				}, pr)
				makeHeadshotAvatar(av, pl.UserId, 36, 48, (i % 16) + 1)

				label({
					Position = UDim2.fromOffset(54, 10),
					Size = UDim2.new(1, isMe and -66 or -192, 0, 18),
					Text = isMe and (dName .. " (You)") or dName,
					TextSize = 13.5,
					Font = F.Bold,
					TextColor3 = isMe and C.cream or C.white,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 48,
				}, pr)
				label({
					Position = UDim2.fromOffset(54, 30),
					Size = UDim2.new(1, isMe and -66 or -192, 0, 16),
					Text = "@" .. uName .. distStr,
					TextSize = 11.2,
					Font = F.Medium,
					TextColor3 = C.textSoft,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 48,
				}, pr)

				if not isMe then
					local function miniBtn(xR, wB, txt, bgCol, tCol, cb)
						local mb = create("TextButton", {
							AnchorPoint = Vector2.new(1, 0.5),
							Position = UDim2.new(1, -xR, 0.5, 0),
							Size = UDim2.fromOffset(wB, 28),
							BackgroundColor3 = bgCol,
							AutoButtonColor = false,
							Text = txt,
							TextSize = 10.8,
							Font = F.Bold,
							TextColor3 = tCol,
							BorderSizePixel = 0,
							ZIndex = 48,
						}, pr)
						corner(mb, 999)
						mb.MouseButton1Click:Connect(function()
							Util.playSound("click")
							cb()
						end)
					end
					miniBtn(8, 34, "TP", C.searchBg, C.coralSoft, function()
						self:_teleportToPlayer(pl)
					end)
					miniBtn(46, 44, self._spectatingPlayer == pl and "Stop" or "View", C.searchBg, C.cream, function()
						self:_spectatePlayer(pl)
						self._rebuildChatPlayers()
					end)
					miniBtn(94, 46, "Chat", C.coral, C.white, function()
						self:OpenChat(pl, "dm")
					end)
				end
			end
		end
		if count == 0 then
			label({
				Size = UDim2.new(1, 0, 0, 42),
				Text = "No matching players.",
				TextSize = 12.5,
				Font = F.Medium,
				TextColor3 = C.textMuted,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 47,
			}, pList)
		end
	end

	filterBox:GetPropertyChangedSignal("Text"):Connect(function()
		self._chatFilter = filterBox.Text
		self._rebuildChatPlayers()
	end)

	self._syncChatHeader = function()
		local mode = self._chatTab or "server"
		for id, tb in pairs(tabBtns) do
			local on = id == mode
			tween(tb, T.Fast, { BackgroundTransparency = on and 0 or 1, TextColor3 = on and C.white or C.textSoft })
		end
		local showDmBar = mode == "dm" and self._chatTarget ~= nil
		local showStatus = (mode == "server" or mode == "global")
		dmBar.Visible = showDmBar
		statusStrip.Visible = showStatus
		feed.Visible = mode ~= "players"
		composer.Visible = mode ~= "players"
		playersWrap.Visible = mode == "players"
		clrBtn.Visible = mode ~= "players"
		sizeBtn.Visible = mode ~= "players"
		syncBtn.Visible = mode == "global" or mode == "players"
		sizeBtn.Text = self._chatFontSize >= 18 and "XL" or (self._chatFontSize >= 16 and "LG" or "A+")

		if hIcon and hIcon.holder and hIcon.holder.Parent then
			hIcon.holder:Destroy()
		end
		local bIcon = mode == "global" and "globe" or (mode == "players" and "users" or "chat")
		hBadge.BackgroundColor3 = mode == "global" and C.violet or C.coral
		sendBtn.BackgroundColor3 = mode == "global" and C.violet or C.coral
		hIcon = Icons.create(hBadge, bIcon, 17, C.white, UDim2.fromScale(0.5, 0.5), 47)

		if showDmBar then
			feed.Position = UDim2.fromOffset(16, 162)
			feed.Size = UDim2.new(1, -32, 1, -232)
			for _, ch in ipairs(dmAvSlot:GetChildren()) do
				ch:Destroy()
			end
			makeHeadshotAvatar(dmAvSlot, self._chatTarget.UserId, 32, 47, 2)
			dmNameLbl.Text = tostring(self._chatTarget.DisplayName or self._chatTarget.Name)
			dmUserLbl.Text = "@" .. tostring(self._chatTarget.Name) .. (self._spectatingPlayer == self._chatTarget and "  ·  Viewing" or "  ·  Whisper (/w)")
			hTitle.Text = "DM · " .. tostring(self._chatTarget.DisplayName or self._chatTarget.Name)
			hSub.Text = self._chatTransport .. " · Private whisper"
			msgBox.PlaceholderText = "Whisper @" .. tostring(self._chatTarget.Name) .. "..."
		elseif mode == "dm" then
			feed.Position = UDim2.fromOffset(16, 106)
			feed.Size = UDim2.new(1, -32, 1, -176)
			hTitle.Text = "Direct Messages"
			hSub.Text = "Pick a player from the right rail"
			msgBox.PlaceholderText = "Select a player first..."
		elseif mode == "global" then
			feed.Position = UDim2.fromOffset(16, 140)
			feed.Size = UDim2.new(1, -32, 1, -210)
			hTitle.Text = "Global Chat"
			hSub.Text = "Cross-server public hub chat"
			msgBox.PlaceholderText = "Message all VanadoraHub users..."
			stripAction.Text = "Copy Room"
			local gs = self._globalStatus
			local gCol = gs == "Live" and C.green or (gs == "Syncing" and C.amber or (gs == "Offline" and C.red or C.violetSoft))
			liveDot.BackgroundColor3 = gCol
			statusStripStroke.Color = gCol
			statusStripLbl.TextColor3 = gCol
			local modeTag = self._globalChat.WebSocket and "WS" or (self._globalChat.Url and "API" or "RELAY")
			statusStripLbl.Text = string.upper(gs) .. " (" .. modeTag .. ") · #" .. self._globalChat.Room
		elseif mode == "players" then
			hTitle.Text = "Players (" .. tostring(#Players:GetPlayers()) .. ")"
			hSub.Text = "Chat, spectate, or teleport"
			self._rebuildChatPlayers()
		else
			feed.Position = UDim2.fromOffset(16, 140)
			feed.Size = UDim2.new(1, -32, 1, -210)
			hTitle.Text = "Server Chat"
			hSub.Text = tostring(#Players:GetPlayers()) .. " online · Live Roblox feed"
			msgBox.PlaceholderText = "Message Roblox server..."
			stripAction.Text = "Copy Link"
			local tr = self._chatTransport
			local sCol = tr == "TCS Live" and C.green or (tr == "Legacy Live" and C.amber or C.textMuted)
			liveDot.BackgroundColor3 = sCol
			statusStripStroke.Color = sCol
			statusStripLbl.TextColor3 = sCol
			statusStripLbl.Text = string.upper(tr) .. " · Real in-server chat"
		end
		if mode ~= "players" then
			self._renderChatFeed()
		end
	end
end

function Window:_detectChatTransport()
	if TextChatService then
		local okC, channels = pcall(function()
			return TextChatService:FindFirstChild("TextChannels")
		end)
		if okC and channels and (channels:FindFirstChild("RBXGeneral") or channels:FindFirstChildOfClass("TextChannel")) then
			return "TCS Live"
		end
		local okV, ver = pcall(function()
			return TextChatService.ChatVersion == Enum.ChatVersion.TextChatService
		end)
		if okV and ver then
			return "TCS Live"
		end
	end
	local okL, say = pcall(function()
		local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
		return ev and ev:FindFirstChild("SayMessageRequest")
	end)
	if okL and say then
		return "Legacy Live"
	end
	return "Local"
end

function Window:_initChatHooks()
	local function recordIncoming(senderName, userId, text, channel, targetName)
		if type(text) ~= "string" or not text:match("%S") then
			return
		end
		local cleanText = text:gsub("^%s+", ""):gsub("%s+$", "")
		local now = tick()
		local dk = tostring(userId or senderName) .. ":" .. cleanText
		local prev = self._chatDedup[dk]
		if prev and (now - prev) < 2.5 then
			return
		end
		self._chatDedup[dk] = now
		self:PushChatMessage({
			Sender = senderName,
			UserId = userId,
			Text = cleanText,
			Channel = channel or "server",
			TargetName = targetName,
		})
	end

	local function handleTcsMessage(tcm, fallbackChanName)
		if not tcm then
			return
		end
		local okSt, isFailed = pcall(function()
			return tcm.Status ~= nil and tcm.Status ~= Enum.TextChatMessageStatus.Success and tcm.Status ~= Enum.TextChatMessageStatus.Sending
		end)
		if okSt and isFailed then
			return
		end
		local src = tcm.TextSource
		local uid = src and tonumber(src.UserId) or 0
		local txt = tostring(tcm.Text or "")
		if txt == "" then
			return
		end
		local pl = uid > 0 and Players:GetPlayerByUserId(uid) or nil
		local name = pl and (pl.DisplayName or pl.Name) or (src and src.Name) or "Player"
		local chName = (tcm.TextChannel and tostring(tcm.TextChannel.Name or "")) or tostring(fallbackChanName or "")
		local isDm = chName:find("Whisper", 1, true) ~= nil
		recordIncoming(name, uid, txt, isDm and "dm" or "server")
	end

	local function hookTextChannel(ch)
		if not ch or self._tcsChannelConns[ch] then
			return
		end
		local okIs, isTc = pcall(function()
			return ch:IsA("TextChannel") and ch.MessageReceived ~= nil
		end)
		if not okIs or not isTc then
			return
		end
		local okC, conn = pcall(function()
			return ch.MessageReceived:Connect(function(tcm)
				handleTcsMessage(tcm, ch.Name)
			end)
		end)
		if okC and conn then
			self._tcsChannelConns[ch] = conn
		end
	end

	self._hookPlayerChatted = function(pl)
		if not pl or self._playerChattedConns[pl] or not pl.Chatted then
			return
		end
		local ok, conn = pcall(function()
			return pl.Chatted:Connect(function(msg)
				local clean = tostring(msg or "")
				local wTarget, wBody = clean:match("^/[wW]%s+(%S+)%s+(.+)$")
				if wTarget and wBody then
					recordIncoming(pl.DisplayName or pl.Name, pl.UserId, wBody, "dm", wTarget)
				else
					recordIncoming(pl.DisplayName or pl.Name, pl.UserId, clean, "server")
				end
			end)
		end)
		if ok and conn then
			self._playerChattedConns[pl] = conn
		end
	end

	for _, pl in ipairs(Players:GetPlayers()) do
		self._hookPlayerChatted(pl)
	end

	if TextChatService then
		if TextChatService.MessageReceived then
			pcall(function()
				self.maid:Give(TextChatService.MessageReceived:Connect(function(tcm)
					handleTcsMessage(tcm)
				end))
			end)
		end
		pcall(function()
			local channels = TextChatService:FindFirstChild("TextChannels")
			if channels then
				for _, ch in ipairs(channels:GetChildren()) do
					hookTextChannel(ch)
				end
				if channels.ChildAdded then
					self.maid:Give(channels.ChildAdded:Connect(function(ch)
						hookTextChannel(ch)
						self._chatTransport = self:_detectChatTransport()
						if self._chatOpen and self._syncChatHeader then
							self._syncChatHeader()
						end
					end))
				end
			end
		end)
	end

	pcall(function()
		local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
		local done = ev and ev:FindFirstChild("OnMessageDoneFiltering")
		if done and done.OnClientEvent then
			self.maid:Give(done.OnClientEvent:Connect(function(data)
				if type(data) ~= "table" then
					return
				end
				local speaker = tostring(data.FromSpeaker or "Player")
				local msg = tostring(data.Message or "")
				local uid = tonumber(data.SpeakerUserId) or 0
				local ch = tostring(data.OriginalChannel or "All")
				local isDm = ch:sub(1, 3) == "To " or ch:find("Whisper", 1, true) ~= nil
				local pl = uid > 0 and Players:GetPlayerByUserId(uid) or nil
				local display = pl and (pl.DisplayName or pl.Name) or speaker
				recordIncoming(display, uid, msg, isDm and "dm" or "server")
			end))
		end
	end)

	self._chatTransport = self:_detectChatTransport()
	self:PushChatMessage({
		Sender = "System",
		Text = "Connected (" .. self._chatTransport .. ") · " .. tostring(#Players:GetPlayers()) .. " online.",
		Channel = "server",
		IsSystem = true,
	})

	if self._globalChat.Enabled then
		self:_initGlobalChat()
	end
end

function Window:_ingestGlobalPayload(raw, fallbackId, fallbackTs)
	local obj = raw
	if type(raw) == "string" then
		local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
		if okD and type(dec) == "table" then
			obj = dec
		else
			local trimmed = raw:gsub("^%s+", ""):gsub("%s+$", "")
			if trimmed == "" then
				return false
			end
			obj = { id = fallbackId, name = "Global User", text = trimmed, ts = fallbackTs }
		end
	end
	if type(obj) ~= "table" then
		return false
	end
	local txt = tostring(obj.text or obj.message or obj.content or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if txt == "" then
		return false
	end
	local msgId = tostring(obj.id or fallbackId or (tostring(obj.uid or 0) .. ":" .. tostring(obj.ts or fallbackTs or 0) .. ":" .. txt))
	if self._globalSeenIds[msgId] then
		return false
	end
	self._globalSeenIds[msgId] = true
	local tsNum = tonumber(obj.ts or fallbackTs)
	local tStr = nil
	if tsNum and tsNum > 0 then
		local okF, fmt = pcall(os.date, "%H:%M", tsNum)
		if okF and fmt then
			tStr = fmt
		end
	end
	self:PushChatMessage({
		Sender = tostring(obj.name or obj.sender or obj.user or "Player"),
		UserId = tonumber(obj.uid or obj.userId) or 0,
		Text = txt:sub(1, 260),
		Channel = "global",
		GameName = type(obj.game) == "string" and obj.game ~= "" and obj.game:sub(1, 24) or nil,
		Time = tStr,
	})
	return true
end

function Window:_initGlobalChat()
	local gc = self._globalChat
	if gc.WebSocket then
		task.spawn(function()
			local ws = Util.connectWebSocket(gc.WebSocket)
			if self._destroyed then
				if ws then
					pcall(function()
						ws:Close()
					end)
				end
				return
			end
			if ws then
				self._globalSocket = ws
				self._globalStatus = "Live"
				pcall(function()
					if ws.OnMessage then
						ws.OnMessage:Connect(function(payload)
							if not self._destroyed then
								self:_ingestGlobalPayload(payload)
							end
						end)
					end
					if ws.OnClose then
						ws.OnClose:Connect(function()
							if not self._destroyed then
								self._globalSocket = nil
								self._globalStatus = "Offline"
								if self._chatOpen and self._chatTab == "global" and self._syncChatHeader then
									self._syncChatHeader()
								end
							end
						end)
					end
				end)
				if self._chatOpen and self._chatTab == "global" and self._syncChatHeader then
					self._syncChatHeader()
				end
			else
				self._globalStatus = "Offline"
			end
		end)
		return
	end

	self:AddLoop("_globalChatPoll", gc.PollInterval, function()
		if self._chatOpen and self._chatTab == "global" and self._globalChat.Enabled then
			self:RefreshGlobalChat(false)
		end
	end)
end

function Window:RefreshGlobalChat(notifyUser)
	local gc = self._globalChat
	if self._destroyed or not gc.Enabled or gc.WebSocket or self._globalPolling then
		return
	end
	self._globalPolling = true
	if self._globalStatus == "Idle" then
		self._globalStatus = "Syncing"
		if self._chatOpen and self._chatTab == "global" and self._syncChatHeader then
			self._syncChatHeader()
		end
	end

	task.spawn(function()
		local url = gc.Url or (gc.BaseUrl .. "/" .. gc.Room .. "/json?poll=1&since=" .. gc.HistoryWindow)
		local headers = gc.Headers or {
			["Accept"] = "application/x-ndjson, application/json, */*",
			["User-Agent"] = "VanadoraHub/1.4",
		}
		local ok, _, body = Util.httpRequest({
			Url = url,
			Method = "GET",
			Headers = headers,
		})
		self._globalPolling = false
		if self._destroyed then
			return
		end
		if not ok or type(body) ~= "string" then
			self._globalStatus = "Offline"
			if self._chatOpen and self._chatTab == "global" and self._syncChatHeader then
				self._syncChatHeader()
			end
			if notifyUser then
				self:Notify({ Title = "Global Chat", Content = "Could not reach relay endpoint.", Type = "warning", Duration = 2.4 })
			end
			return
		end

		local added = 0
		if gc.Url then
			local okJ, parsed = pcall(HttpService.JSONDecode, HttpService, body)
			if okJ and type(parsed) == "table" then
				local items = {}
				if #parsed > 0 then
					items = parsed
				else
					for k, v in pairs(parsed) do
						if type(v) == "table" then
							v.id = v.id or tostring(k)
							table.insert(items, v)
						end
					end
					table.sort(items, function(a, b)
						return (tonumber(a.ts) or 0) < (tonumber(b.ts) or 0)
					end)
				end
				for _, item in ipairs(items) do
					if self:_ingestGlobalPayload(item) then
						added += 1
					end
				end
			end
		else
			for line in body:gmatch("[^\r\n]+") do
				if line:match("%S") then
					local okL, envObj = pcall(HttpService.JSONDecode, HttpService, line)
					if okL and type(envObj) == "table" and envObj.event == "message" and envObj.message ~= nil then
						if self:_ingestGlobalPayload(envObj.message, envObj.id, envObj.time) then
							added += 1
						end
					end
				end
			end
		end

		self._globalStatus = "Live"
		if self._chatOpen and self._chatTab == "global" and self._syncChatHeader then
			self._syncChatHeader()
		end
		if notifyUser then
			self:Notify({
				Title = "Global Chat Synced",
				Content = added > 0 and (tostring(added) .. " new message(s) loaded.") or "Room #" .. gc.Room .. " is up to date.",
				Type = "info",
				Duration = 2.0,
			})
		end
	end)
end

function Window:SetGlobalChatRoom(room)
	local clean = tostring(room or ""):gsub("[^%w%-_]", "")
	if clean == "" then
		return self
	end
	self._globalChat.Room = clean
	table.clear(self._globalSeenIds)
	local kept = {}
	for _, m in ipairs(self._chatMessages) do
		if m.Channel ~= "global" then
			table.insert(kept, m)
		end
	end
	self._chatMessages = kept
	self._globalStatus = "Idle"
	if self._chatOpen and self._chatTab == "global" then
		self:RefreshGlobalChat(true)
	end
	return self
end

function Window:SetChatFontSize(px)
	self._chatFontSize = math.clamp(tonumber(px) or 14.5, 11, 22)
	if self._syncChatHeader then
		self._syncChatHeader()
	end
	return self
end

function Window:PushChatMessage(msg)
	if type(msg) ~= "table" or self._destroyed then
		return
	end
	local tStr = msg.Time
	if not tStr then
		local okT, fmt = pcall(os.date, "%H:%M")
		tStr = (okT and fmt) or ""
	end
	local chan = msg.Channel == "global" and "global" or (msg.Channel == "dm" and "dm" or "server")
	table.insert(self._chatMessages, {
		Sender = tostring(msg.Sender or "Player"),
		UserId = tonumber(msg.UserId) or 0,
		Text = tostring(msg.Text or ""),
		Channel = chan,
		GameName = msg.GameName,
		TargetUserId = msg.TargetUserId,
		TargetName = msg.TargetName,
		Time = tStr,
		IsSystem = msg.IsSystem == true,
		IsLocal = msg.IsLocal == true,
	})
	while #self._chatMessages > 100 do
		table.remove(self._chatMessages, 1)
	end
	if not msg.IsSystem then
		if chan == "global" and not (self._chatOpen and self._chatTab == "global") then
			self._globalUnread += 1
			if self._globalUnreadBadge and self._globalUnreadLbl then
				self._globalUnreadBadge.Visible = true
				self._globalUnreadLbl.Text = self._globalUnread > 99 and "99" or tostring(self._globalUnread)
			end
		elseif chan ~= "global" and not (self._chatOpen and (self._chatTab == chan)) then
			self._chatUnread += 1
			if self._chatUnreadBadge and self._chatUnreadLbl then
				self._chatUnreadBadge.Visible = true
				self._chatUnreadLbl.Text = self._chatUnread > 99 and "99" or tostring(self._chatUnread)
			end
		end
	end
	if self._chatOpen and self._chatTab ~= "players" and self._renderChatFeed then
		self._renderChatFeed()
	end
end

function Window:_sendGlobalMessage(text)
	local gc = self._globalChat
	if not gc.Enabled then
		self:Notify({ Title = "Global Chat", Content = "Global chat is disabled.", Type = "warning", Duration = 2.2 })
		return
	end
	local now = tick()
	if (now - self._globalLastSend) < 1.8 then
		self:Notify({ Title = "Slow Down", Content = "Wait a moment before sending again.", Type = "warning", Duration = 1.8 })
		return
	end
	self._globalLastSend = now

	local me = Players.LocalPlayer
	local myUid = me and me.UserId or 0
	local myUser = me and me.Name or self.UserName
	local myDisplay = me and (me.DisplayName or me.Name) or self.UserName
	local okGuid, guid = pcall(HttpService.GenerateGUID, HttpService, false)
	local msgId = (okGuid and type(guid) == "string" and guid) or (tostring(myUid) .. "-" .. tostring(math.floor(now * 1000)))
	local gName = self._currentGame and self._currentGame.Name or ""
	if gName == "Detecting..." or gName == "Unknown Map" then
		gName = ""
	end
	local packet = {
		v = 1,
		id = msgId,
		uid = myUid,
		user = myUser,
		name = myDisplay,
		game = gName ~= "" and gName:sub(1, 24) or nil,
		pid = tonumber(game.PlaceId) or 0,
		text = text:sub(1, 260),
		ts = os.time(),
	}
	local okEnc, encoded = pcall(HttpService.JSONEncode, HttpService, packet)
	if not okEnc or type(encoded) ~= "string" then
		return
	end

	self._globalSeenIds[msgId] = true

	task.spawn(function()
		local sent = false
		if self._globalSocket then
			sent = pcall(function()
				self._globalSocket:Send(encoded)
			end)
		else
			local postUrl = gc.Url or (gc.BaseUrl .. "/" .. gc.Room)
			local hdrs = {}
			if type(gc.Headers) == "table" then
				for k, v in pairs(gc.Headers) do
					hdrs[k] = v
				end
			end
			hdrs["Content-Type"] = gc.Url and "application/json" or "text/plain; charset=utf-8"
			hdrs["User-Agent"] = hdrs["User-Agent"] or "VanadoraHub/1.4"
			local okReq = Util.httpRequest({
				Url = postUrl,
				Method = "POST",
				Headers = hdrs,
				Body = encoded,
			})
			sent = okReq == true
		end
		if self._destroyed then
			return
		end
		self._globalStatus = sent and "Live" or "Offline"
		self:PushChatMessage({
			Sender = myDisplay,
			UserId = myUid,
			Text = packet.text,
			Channel = "global",
			GameName = packet.game,
			IsLocal = not sent,
		})
		if self._chatOpen and self._chatTab == "global" and self._syncChatHeader then
			self._syncChatHeader()
		end
		if not sent then
			self:Notify({ Title = "Global Send Failed", Content = "Executor HTTP request unavailable — shown locally.", Type = "warning", Duration = 2.6 })
		end
	end)
end

function Window:_sendChatMessage(rawText)
	local text = tostring(rawText or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if text == "" then
		return
	end
	if self._chatTab == "global" then
		if type(self._onChatSend) == "function" then
			local okCb, allow = pcall(self._onChatSend, text, nil, "global")
			if okCb and allow == false then
				return
			end
		end
		self:_sendGlobalMessage(text)
		return
	end

	local target = self._chatTab == "dm" and self._chatTarget or nil
	if self._chatTab == "dm" and not target then
		self:Notify({ Title = "Direct Message", Content = "Select a player on the right rail first.", Type = "warning", Duration = 2 })
		return
	end
	if type(self._onChatSend) == "function" then
		local okCb, allow = pcall(self._onChatSend, text, target, target and "dm" or "server")
		if okCb and allow == false then
			return
		end
	end

	local payload = target and ("/w " .. tostring(target.Name) .. " " .. text) or text
	local me = Players.LocalPlayer
	local myUid = me and me.UserId or 0
	local myName = me and (me.DisplayName or me.Name) or self.UserName
	self._chatDedup[tostring(myUid) .. ":" .. text] = tick()

	task.spawn(function()
		local sent = false
		if TextChatService then
			local okS = pcall(function()
				local channels = TextChatService:FindFirstChild("TextChannels")
				if not channels then
					return
				end
				if target then
					for _, c in ipairs(channels:GetChildren()) do
						if c:IsA("TextChannel") and tostring(c.Name):find("Whisper", 1, true) and tostring(c.Name):find(tostring(target.UserId), 1, true) then
							c:SendAsync(text)
							sent = true
							return
						end
					end
				end
				local general = channels:FindFirstChild("RBXGeneral") or channels:FindFirstChildOfClass("TextChannel")
				if general then
					general:SendAsync(payload)
					sent = true
				end
			end)
			if not okS then
				sent = false
			end
		end

		if not sent then
			pcall(function()
				local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
				local say = events and events:FindFirstChild("SayMessageRequest")
				if say then
					say:FireServer(payload, "All")
					sent = true
				end
			end)
		end

		if not sent and type(Players.Chat) == "function" then
			pcall(function()
				Players:Chat(payload)
				sent = true
			end)
		end

		if self._destroyed then
			return
		end
		self._chatTransport = self:_detectChatTransport()
		self:PushChatMessage({
			Sender = myName,
			UserId = myUid,
			Text = text,
			Channel = target and "dm" or "server",
			TargetUserId = target and target.UserId or nil,
			TargetName = target and target.Name or nil,
			IsLocal = not sent,
		})
	end)
end

function Window:OpenChat(targetPlayer, tab)
	if not self._chatDrawer or self._destroyed then
		return
	end
	if targetPlayer ~= nil then
		self._chatTarget = targetPlayer
		self._chatTab = tab or "dm"
	elseif tab then
		self._chatTab = tab
	end
	self._chatOpen = true
	if self._chatTab == "global" then
		self._globalUnread = 0
		if self._globalUnreadBadge then
			self._globalUnreadBadge.Visible = false
		end
		self:RefreshGlobalChat(false)
	else
		self._chatUnread = 0
		if self._chatUnreadBadge then
			self._chatUnreadBadge.Visible = false
		end
	end
	if self._railTip then
		self._railTip.Visible = false
	end
	if self._searchPop then
		self._searchPop.Visible = false
	end
	if self._notifPop then
		self._notifPop.Visible = false
	end
	if self._rebuildRailPlayers then
		self._rebuildRailPlayers()
	end
	self._syncChatHeader()
	self._chatDrawer.Visible = true
	local openX = self.Size.X - 92
	if self._animations then
		self._chatDrawer.Position = UDim2.fromOffset(openX + 34, 26)
		self._chatScale.Scale = 0.94
		tween(self._chatDrawer, T.Silk, { Position = UDim2.fromOffset(openX, 26) })
		tween(self._chatScale, T.Spring, { Scale = 1 })
	else
		self._chatDrawer.Position = UDim2.fromOffset(openX, 26)
		self._chatScale.Scale = 1
	end
end

function Window:CloseChat(instant)
	if not self._chatDrawer then
		self._chatOpen = false
		return
	end
	self._chatOpen = false
	if instant or not self._animations then
		self._chatDrawer.Visible = false
		return
	end
	local closeX = self.Size.X - 60
	tween(self._chatDrawer, T.Fast, { Position = UDim2.fromOffset(closeX, 26) })
	local tw = tween(self._chatScale, T.Fast, { Scale = 0.94 })
	if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
		connectOnce(tw.Completed, function()
			if not self._chatOpen and self._chatDrawer and self._chatDrawer.Parent then
				self._chatDrawer.Visible = false
			end
		end)
	else
		self._chatDrawer.Visible = false
	end
end

function Window:ToggleChat(targetPlayer)
	if self._chatOpen and (targetPlayer == nil or targetPlayer == self._chatTarget) then
		self:CloseChat()
	else
		self:OpenChat(targetPlayer)
	end
end

function Window:_buildTopBar(root, totalW)
	local C = self.Colors
	local cw = totalW - 196
	local bar = create("Frame", {
		Name = "TopBar",
		Position = UDim2.fromOffset(100, 18),
		Size = UDim2.fromOffset(cw, 42),
		BackgroundTransparency = 1,
		ZIndex = 10,
	}, root)
	self._dragBar = bar

	self._greetLbl = label({
		Name = "Greeting",
		Position = UDim2.fromOffset(2, 0),
		Size = UDim2.fromOffset(186, 42),
		RichText = true,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = string.format('<font color="#%s">%s</font><b><font color="#%s">%s</font></b>',
			Util.colorToHex(C.textMuted), self.GreetingPrefix, Util.colorToHex(C.white), self.UserName),
		TextSize = 14,
		Font = F.Regular,
		TextColor3 = C.white,
		ZIndex = 11,
	}, bar)

	-- Segmented header navigation pill: Home | Credits | Settings (side-by-side)
	local headerTabs = {
		{ id = "home", label = "Home", icon = "home", w = 74 },
		{ id = "credits", label = "Credits", icon = "users", w = 82 },
		{ id = "settings", label = "Settings", icon = "settings", w = 88 },
	}
	local pillPad = 4
	local pillGap = 2
	local pillW = pillPad * 2
	for i, ht in ipairs(headerTabs) do
		pillW += ht.w + (i < #headerTabs and pillGap or 0)
	end
	local navPill = create("Frame", {
		Name = "HeaderNavPill",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 196, 0.5, 0),
		Size = UDim2.fromOffset(pillW, 34),
		BackgroundColor3 = C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 11,
	}, bar)
	corner(navPill, 999)
	-- Borderless nav pill.

	self._headerNavPill = navPill
	self._headerNavPillW = pillW

	local activePill = create("Frame", {
		Name = "HeaderActivePill",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, pillPad, 0.5, 0),
		Size = UDim2.fromOffset(headerTabs[1].w, 26),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, navPill)
	corner(activePill, 999)
	gradient(activePill, 90, {
		ColorSequenceKeypoint.new(0, C.coral),
		ColorSequenceKeypoint.new(1, C.coralDeep),
	})
	self._headerActivePill = activePill
	self._headerNavBtns = {}
	self._headerTabOrder = { home = 1, credits = 2, settings = 3 }

	local curX = pillPad
	for _, ht in ipairs(headerTabs) do
		local xPos = curX
		local btn = create("TextButton", {
			Name = "HeaderTab_" .. ht.id,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, xPos, 0.5, 0),
			Size = UDim2.fromOffset(ht.w, 26),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 13,
		}, navPill)
		corner(btn, 999)
		local bSc = create("UIScale", { Scale = 1 }, btn)
		local ic = Icons.create(btn, ht.icon, 12.5, ht.id == "home" and C.white or C.textMuted, UDim2.new(0, 15, 0.5, 0), 14)
		local lbl = label({
			Position = UDim2.fromOffset(25, 0),
			Size = UDim2.new(1, -29, 1, 0),
			Text = ht.label,
			TextSize = 11,
			Font = F.Bold,
			TextColor3 = ht.id == "home" and C.white or C.textMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 14,
		}, btn)
		btn.MouseEnter:Connect(function()
			Util.playSound("hover")
			if not self.ActivePage or self.ActivePage.Id ~= ht.id then
				tween(lbl, T.Fast, { TextColor3 = self.Colors.textSoft })
				if ic and ic.setColor then
					ic.setColor(self.Colors.textSoft, T.Fast)
				end
			end
			tween(bSc, T.Fast, { Scale = 1.035 })
		end)
		btn.MouseLeave:Connect(function()
			local isAct = self.ActivePage and self.ActivePage.Id == ht.id
			if not isAct then
				tween(lbl, T.Fast, { TextColor3 = self.Colors.textMuted })
				if ic and ic.setColor then
					ic.setColor(self.Colors.textMuted, T.Fast)
				end
			end
			tween(bSc, T.Fast, { Scale = 1 })
		end)
		btn.MouseButton1Down:Connect(function()
			tween(bSc, T.Press, { Scale = 0.94 })
		end)
		btn.MouseButton1Up:Connect(function()
			tween(bSc, T.Fast, { Scale = 1 })
		end)
		btn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			if ht.id == "credits" then
				self:OpenCredits()
			elseif ht.id == "settings" then
				self:OpenSettings()
			else
				self:SelectPage("home")
			end
		end)
		self._headerNavBtns[ht.id] = { btn = btn, icon = ic, lbl = lbl, x = xPos, w = ht.w }
		curX += ht.w + pillGap
	end

	local searchPill = create("Frame", {
		Name = "SearchBar",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -182, 0.5, 0),
		Size = UDim2.fromOffset(180, 34),
		BackgroundColor3 = C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 11,
	}, bar)
	self._searchPill = searchPill
	self:_layoutTopBar(cw)
	corner(searchPill, 999)
	local sStroke = stroke(searchPill, C.border, 1, 0.55)
	Icons.create(searchPill, "search", 15, C.textMuted, UDim2.new(0, 17, 0.5, 0), 12)

	local sBox = create("TextBox", {
		Name = "SearchInput",
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -46, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = "Search",
		PlaceholderColor3 = C.textMuted,
		TextColor3 = C.white,
		TextSize = 11.5,
		Font = F.Regular,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 12,
	}, searchPill)
	self._searchBox = sBox
	sBox.Focused:Connect(function()
		tween(sStroke, T.Fast, { Color = C.coral, Transparency = 0.25 })
	end)
	sBox.FocusLost:Connect(function()
		tween(sStroke, T.Fast, { Color = C.border, Transparency = 0.65 })
		task.delay(0.14, function()
			if self._searchPop then
				self._searchPop.Visible = false
			end
		end)
	end)
	sBox:GetPropertyChangedSignal("Text"):Connect(function()
		self:_updateSearchPopup(sBox.Text)
	end)

	local function makeRoundBtn(name, xFromRight, iconKey, hasDot, opts, onClick)
		opts = opts or {}
		local baseBg = opts.bg or C.iconBtn
		local hoverBg = opts.hoverBg or C.cardHover
		local baseStroke = opts.stroke or C.borderSoft
		local hoverStroke = opts.hoverStroke or C.border
		local iconCol = opts.iconColor or C.white
		local iconSize = opts.iconSize or 15
		local b = create("TextButton", {
			Name = name,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -xFromRight, 0.5, 0),
			Size = UDim2.fromOffset(32, 32),
			BackgroundColor3 = baseBg,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 11,
		}, bar)
		corner(b, 999)
		local bs = stroke(b, baseStroke, 1, opts.strokeTrans or 0.45)
		local bSc = create("UIScale", { Scale = 1 }, b)
		local ic = Icons.create(b, iconKey, iconSize, iconCol, UDim2.fromScale(0.5, 0.5), 12)

		local dot = nil
		if hasDot then
			dot = create("Frame", {
				Name = "UnreadDot",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -1, 0, 1),
				Size = UDim2.fromOffset(7, 7),
				BackgroundColor3 = C.coral,
				BorderSizePixel = 0,
				ZIndex = 13,
			}, b)
			corner(dot, 999)
		end

		b.MouseEnter:Connect(function()
			Util.playSound("hover")
			tween(b, T.Fast, { BackgroundColor3 = hoverBg })
			tween(bs, T.Fast, { Color = hoverStroke, Transparency = 0.08 })
			tween(bSc, T.Fast, { Scale = 1.07 })
			if opts.hoverIconColor and ic and ic.setColor then
				ic.setColor(opts.hoverIconColor, T.Fast)
			end
		end)
		b.MouseLeave:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = baseBg })
			tween(bs, T.Fast, { Color = baseStroke, Transparency = opts.strokeTrans or 0.45 })
			tween(bSc, T.Fast, { Scale = 1 })
			if opts.hoverIconColor and ic and ic.setColor then
				ic.setColor(iconCol, T.Fast)
			end
		end)
		b.MouseButton1Down:Connect(function()
			tween(bSc, T.Press, { Scale = 0.92 })
		end)
		b.MouseButton1Up:Connect(function()
			tween(bSc, T.Fast, { Scale = 1.04 })
		end)
		b.MouseButton1Click:Connect(function()
			Util.playSound("click")
			onClick(dot)
		end)
		return b, dot
	end

	makeRoundBtn("CartBtn", 138, "cart", false, {}, function()
		if type(self._onCartClick) == "function" then
			safeCall(self._onCartClick)
		else
			self:Notify({ Title = "Script Store", Content = "All VanadoraHub modules are unlocked.", Type = "success", Duration = 2.4 })
		end
	end)
	local bellBtn, bellDot = makeRoundBtn("BellBtn", 98, "bell", true, {}, function(dot)
		self._unread = 0
		if dot then
			dot.Visible = false
		end
		if self._notifPop then
			local opening = not self._notifPop.Visible
			self._notifPop.Visible = opening
			if opening then
				self:_rebuildNotifList()
				if self._animations and self._notifPopScale then
					self._notifPopScale.Scale = 0.90
					tween(self._notifPopScale, T.Spring, { Scale = 1 })
				end
			end
		end
	end)
	self._bellBtn = bellBtn
	self._bellDot = bellDot

	create("Frame", {
		Name = "WinCtrlDivider",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -84, 0.5, 0),
		Size = UDim2.fromOffset(1, 18),
		BackgroundColor3 = C.border,
		BackgroundTransparency = 0.48,
		BorderSizePixel = 0,
		ZIndex = 11,
	}, bar)

	makeRoundBtn("MinimizeBtn", 40, "minimize", false, {
		hoverBg = Color3.fromHex("#473026"),
		hoverStroke = C.cream,
		iconSize = 14,
		hoverIconColor = C.cream,
	}, function()
		self:Minimize()
	end)

	makeRoundBtn("CloseBtn", 0, "close", false, {
		bg = Color3.fromHex("#3F191C"),
		stroke = C.coral,
		strokeTrans = 0.55,
		hoverBg = Color3.fromHex("#DC2626"),
		hoverStroke = Color3.fromHex("#FCA5A5"),
		iconColor = Color3.fromHex("#FECACA"),
		hoverIconColor = C.white,
		iconSize = 14,
	}, function()
		self:RequestClose()
	end)
end

function Window:_buildHomeDashboard()
	local C = self.Colors
	local host = create("Frame", {
		Name = "Page_home",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, self.PageHost)

	self:_addRailButton("home", "home", "Dashboard", 1)
	local homePage = setmetatable({
		Id = "home",
		Title = "Dashboard",
		Frame = host,
		Window = self,
	}, Page)
	self._pagesById["home"] = homePage
	table.insert(self._pages, homePage)

	local leftW = 544
	local rightX = 566
	local rightW = (self.Size.X - 196) - rightX

	local dotsRow = create("Frame", {
		Name = "HeroDots",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromOffset(leftW - 10, 2),
		Size = UDim2.fromOffset(66, 8),
		BackgroundTransparency = 1,
		Visible = #self._heroSlides > 1,
		ZIndex = 12,
	}, host)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, dotsRow)

	self._heroDotBtns = {}
	for i = 1, math.max(1, #self._heroSlides) do
		local d = create("TextButton", {
			LayoutOrder = i,
			Size = UDim2.fromOffset(i == 1 and 18 or 13, 3.2),
			BackgroundColor3 = i == 1 and C.coral or C.dashed,
			BackgroundTransparency = i == 1 and 0 or 0.45,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 12,
		}, dotsRow)
		corner(d, 99)
		d.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:_renderHeroSlide(i)
		end)
		table.insert(self._heroDotBtns, d)
	end

	local heroWrap = create("Frame", {
		Name = "HeroWrapper",
		Position = UDim2.fromOffset(0, 12),
		Size = UDim2.fromOffset(leftW, 198),
		BackgroundTransparency = 1,
		ZIndex = 10,
	}, host)
	local heroWrapSc = create("UIScale", { Scale = 1 }, heroWrap)
	table.insert(self._homeStaggerCards, { obj = heroWrap, scale = heroWrapSc })
	heroWrap.MouseEnter:Connect(function()
		self._heroHovered = true
	end)
	heroWrap.MouseLeave:Connect(function()
		self._heroHovered = false
	end)

	local heroBg = create("Frame", {
		Name = "HeroCard",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.white,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, heroWrap)
	corner(heroBg, R.Hero)
	gradient(heroBg, 132, {
		ColorSequenceKeypoint.new(0, C.heroTop),
		ColorSequenceKeypoint.new(0.55, C.heroMid),
		ColorSequenceKeypoint.new(1, C.heroBot),
	})

	local sheenA = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.74, 0.48),
		Size = UDim2.fromOffset(172, 172),
		BackgroundColor3 = Color3.fromHex("#FF9B8A"),
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = 11,
	}, heroBg)
	corner(sheenA, 999)
	self._heroSheen = sheenA

	self._heroArtSlot = create("Frame", {
		Name = "HeroArtBreakout",
		Position = UDim2.fromOffset(0, -40),
		Size = UDim2.new(1, -12, 1, 40),
		ClipsDescendants = true,
		BackgroundTransparency = 1,
		ZIndex = 13,
	}, heroWrap)
	self._heroContent = create("Frame", {
		Name = "HeroContent",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 16,
	}, heroWrap)
	self:_renderHeroSlide(1)
	if self._preloadImages ~= false then
		AnimeArt.PreloadDefaults()
	end

	self._brandSectionLbl = label({
		Position = UDim2.fromOffset(2, 228),
		Size = UDim2.fromOffset(220, 20),
		Text = tostring(self._brandCard.SectionTitle or "Hub Overview"),
		TextSize = 14.5,
		Font = F.Bold,
		TextColor3 = C.text,
		Visible = self._showBrandCard,
		ZIndex = 8,
	}, host)
	self._cardsArea = create("Frame", {
		Name = "BrandCardSlot",
		Position = UDim2.fromOffset(0, 256),
		Size = UDim2.fromOffset(leftW, 186),
		BackgroundTransparency = 1,
		Visible = self._showBrandCard,
		ZIndex = 8,
	}, host)
	local brandSlotSc = create("UIScale", { Scale = 1 }, self._cardsArea)
	if self._showBrandCard then
		table.insert(self._homeStaggerCards, { obj = self._cardsArea, scale = brandSlotSc })
		self:_renderBrandCard()
	end

	local lastHdrY = self._showBrandCard and 454 or 228
	local lastCardY = self._showBrandCard and 480 or 256

	self._lastHdrLbl = label({
		Position = UDim2.fromOffset(2, lastHdrY),
		Size = UDim2.fromOffset(180, 20),
		Text = "Community Pulse",
		TextSize = 14.5,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 8,
	}, host)
	local copyIdBtn = create("TextButton", {
		Name = "CopyPlaceIdBtn",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromOffset(leftW, lastHdrY + 1),
		Size = UDim2.fromOffset(66, 19),
		BackgroundColor3 = C.searchBg,
		AutoButtonColor = false,
		Text = "Copy ID",
		TextSize = 9.2,
		Font = F.Bold,
		TextColor3 = C.cream,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 8,
	}, host)
	corner(copyIdBtn, 999)
	local copyIdStroke = stroke(copyIdBtn, C.border, 1, 0.30)
	copyIdBtn.MouseEnter:Connect(function()
		Util.playSound("hover")
		tween(copyIdBtn, T.Fast, { BackgroundColor3 = C.cardHover })
		tween(copyIdStroke, T.Fast, { Color = C.coralSoft, Transparency = 0.15 })
	end)
	copyIdBtn.MouseLeave:Connect(function()
		tween(copyIdBtn, T.Fast, { BackgroundColor3 = C.searchBg })
		tween(copyIdStroke, T.Fast, { Color = C.border, Transparency = 0.35 })
	end)
	copyIdBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		local pid = tostring(self._currentGame and self._currentGame.PlaceId or game.PlaceId or 0)
		Util.copyToClipboard(pid)
		self:Notify({
			Title = "Place ID Copied",
			Content = tostring(self._lastLoaded.Title) .. "  ·  ID: " .. pid,
			Type = "success",
			Duration = 2.2,
		})
	end)

	self._copyIdBtn = copyIdBtn
	self:_buildCommunityPulseCard(host, leftW, lastCardY)

	self._quickHolder = create("Frame", {
		Name = "QuickScripts",
		Position = UDim2.fromOffset(rightX, 12),
		Size = UDim2.fromOffset(rightW, 198),
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, host)
	local qSc = create("UIScale", { Scale = 1 }, self._quickHolder)
	table.insert(self._homeStaggerCards, { obj = self._quickHolder, scale = qSc })
	self:_renderQuickScripts(rightW)

	label({
		Position = UDim2.fromOffset(rightX + 2, 228),
		Size = UDim2.fromOffset(180, 20),
		Text = "Your Statistic",
		TextSize = 14.5,
		Font = F.Bold,
		TextColor3 = C.text,
		ZIndex = 8,
	}, host)
	local statArrow = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromOffset(rightX + rightW, 228),
		Size = UDim2.fromOffset(24, 20),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 8,
	}, host)
	Icons.create(statArrow, "arrowright", 14, C.textSoft, UDim2.fromScale(0.6, 0.5), 9)
	statArrow.MouseButton1Click:Connect(function()
		Util.playSound("click")
		self:Notify({ Title = "Statistics", Content = "Total uptime: " .. tostring(self._stats.Total), Type = "info", Duration = 2.4 })
	end)

	self:_buildStatisticCard(host, rightX, 256, rightW, 306)
end

function Window:_renderHeroSlide(idx)
	local C = self.Colors
	local slides = self._heroSlides
	if #slides == 0 then
		return
	end
	self._heroIndex = ((idx - 1) % #slides) + 1
	local sl = slides[self._heroIndex]

	for i, d in ipairs(self._heroDotBtns) do
		local active = i == self._heroIndex
		tween(d, T.Fast, {
			Size = UDim2.fromOffset(active and 18 or 13, 3.2),
			BackgroundColor3 = active and C.coral or C.dashed,
			BackgroundTransparency = active and 0 or 0.45,
		})
	end

	for _, ch in ipairs(self._heroContent:GetChildren()) do
		ch:Destroy()
	end
	for _, ch in ipairs(self._heroArtSlot:GetChildren()) do
		ch:Destroy()
	end

	local popTxt = tostring(sl.Badge or "Popular")
	local popW = math.clamp(#popTxt * 6.5 + 36, 78, 126)
	local popPill = create("Frame", {
		Position = UDim2.fromOffset(22, 18),
		Size = UDim2.fromOffset(popW, 26),
		BackgroundColor3 = C.cream,
		BorderSizePixel = 0,
		ZIndex = 16,
	}, self._heroContent)
	corner(popPill, 999)
	Icons.create(popPill, "flame", 12, C.creamDark, UDim2.new(0, 15, 0.5, 0), 17)
	label({
		Position = UDim2.fromOffset(26, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Text = popTxt,
		TextSize = 10.5,
		Font = F.Bold,
		TextColor3 = C.creamDark,
		ZIndex = 17,
	}, popPill)

	local badgeIcons = sl.Icons or { "pc", "shield" }
	for bi, ik in ipairs(badgeIcons) do
		local cir = create("Frame", {
			Position = UDim2.fromOffset(22 + popW + 8 + (bi - 1) * 32, 18),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = C.iconBtn,
			BorderSizePixel = 0,
			ZIndex = 16,
		}, self._heroContent)
		corner(cir, 999)
		Icons.create(cir, ik, 12, C.white, UDim2.fromScale(0.5, 0.5), 17)
	end

	label({
		Position = UDim2.fromOffset(22, 54),
		Size = UDim2.fromOffset(252, 34),
		Text = tostring(sl.Title or self.Title),
		TextSize = 27,
		Font = F.Black,
		TextColor3 = C.white,
		ZIndex = 16,
	}, self._heroContent)

	label({
		Position = UDim2.fromOffset(22, 92),
		Size = UDim2.fromOffset(244, 48),
		Text = tostring(sl.Description or ""),
		TextSize = 9.5,
		Font = F.Regular,
		TextColor3 = Color3.fromHex("#FDE6E4"),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 16,
	}, self._heroContent)

	local avs = sl.Avatars or { 2, 3, 4 }
	for ai, avIdx in ipairs(avs) do
		local aw = create("Frame", {
			Position = UDim2.fromOffset(22 + (ai - 1) * 20, 151),
			Size = UDim2.fromOffset(27, 27),
			BackgroundTransparency = 1,
			ZIndex = 16 + ai,
		}, self._heroContent)
		corner(aw, 999)
		stroke(aw, C.heroMid, 1.8)
		AnimeArt.Avatar(aw, avIdx, 27, 16 + ai)
	end

	local revTxt = tostring(sl.Reviews or "+53 Reviews")
	local revW = math.clamp(#revTxt * 6.0 + 36, 98, 148)
	local revBtn = create("TextButton", {
		Name = "HeroActionPill",
		Position = UDim2.fromOffset(22 + #avs * 20 + 14, 150),
		Size = UDim2.fromOffset(revW, 29),
		BackgroundColor3 = C.white,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 20,
	}, self._heroContent)
	corner(revBtn, 999)
	local rSc = create("UIScale", { Scale = 1 }, revBtn)
	Icons.create(revBtn, "thumb", 12, C.creamDark, UDim2.new(0, 16, 0.5, 0), 21)
	label({
		Position = UDim2.fromOffset(27, 0),
		Size = UDim2.new(1, -34, 1, 0),
		Text = revTxt,
		TextSize = 10,
		Font = F.Bold,
		TextColor3 = C.creamDark,
		ZIndex = 21,
	}, revBtn)
	attachPressBounce(revBtn, rSc, 0.92, 1.06)
	revBtn.MouseEnter:Connect(function()
		tween(rSc, T.Spring, { Scale = 1.06 })
	end)
	revBtn.MouseLeave:Connect(function()
		tween(rSc, T.Fast, { Scale = 1 })
	end)
	revBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		if type(sl.Callback) == "function" then
			safeCall(sl.Callback, sl)
		elseif type(sl.ButtonAction) == "function" then
			safeCall(sl.ButtonAction, sl)
		elseif self._pages[2] then
			self:SelectPage(self._pages[2].Id)
		else
			self:Notify({ Title = sl.Title or self.Title, Content = "Module overview active.", Type = "success", Duration = 2.2 })
		end
	end)

	local heroChar = sl.Character
	if self._randomAnime and not sl.Image and not sl._pinnedChar then
		heroChar = "random"
	end
	if heroChar == "random" then
		heroChar = AnimeArt.RandomHero(self._heroActiveKey)
	end
	local heroCharObj, resolvedKey = AnimeArt.Hero(self._heroArtSlot, heroChar or "ellen", 13, sl.Image)
	self._heroActiveKey = resolvedKey
	if heroCharObj then
		local basePos = heroCharObj.Position
		if self._animations then
			local hSc = create("UIScale", { Scale = 0.965 }, heroCharObj)
			self._heroArtAnim = { obj = heroCharObj, base = basePos, slideX = 18, slideY = 4 }
			heroCharObj.Position = UDim2.new(basePos.X.Scale, basePos.X.Offset + 18, basePos.Y.Scale, basePos.Y.Offset + 4)
			tween(hSc, T.Silk, { Scale = 1 })
			self._heroContent.Position = UDim2.fromOffset(-12, 0)
			tween(self._heroContent, T.Glide, { Position = UDim2.fromOffset(0, 0) })
		else
			self._heroArtAnim = { obj = heroCharObj, base = basePos, slideX = 0, slideY = 0 }
		end
	end
end

function Window:_renderNewScripts()
	self:_renderBrandCard()
end

function Window:_renderBrandCard()
	local C = self.Colors
	for _, ch in ipairs(self._cardsArea:GetChildren()) do
		ch:Destroy()
	end
	local bc = self._brandCard or DEFAULT_BRAND_CARD
	if bc.ImageOnly then
		bc.Image = HUB_OVERVIEW_IMAGE_URL
		bc.ShowShuffle = false
	end
	local areaW = self._cardsArea.Size.X.Offset
	if areaW <= 0 then
		areaW = 544
	end

	-- No dashed ring: the artwork and the raised gradient already carry the
	-- card, and the ring read as a selection outline around it.

	local card = create("Frame", {
		Name = "VanadoraBrandCard",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(areaW, 190),
		BackgroundColor3 = C.white,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, self._cardsArea)
	corner(card, 18)
	gradient(card, 132, {
		ColorSequenceKeypoint.new(0, C.cardTop:Lerp(C.shellTop, 0.35)),
		ColorSequenceKeypoint.new(0.5, C.cardTop:Lerp(C.cardHover, 0.45)),
		ColorSequenceKeypoint.new(1, C.statTop:Lerp(C.violet, 0.14)),
	})
	-- The brand card is intentionally borderless: the artwork, the raised gradient
	-- and the hover scale already separate it from the shell, so an outline only
	-- competed with them.
	local cardScale = create("UIScale", { Scale = 1 }, card)

	-- The default overview is a visual banner: show the supplied image only.
	if bc.ImageOnly and bc.Image then
		local overviewImage = create("ImageLabel", {
			Name = "OverviewOnlyImage",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "",
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 12,
		}, card)
		Util.resolveImageAsync(bc.Image, function(resolved)
			if resolved and resolved ~= "" and overviewImage.Parent then
				overviewImage.Image = resolved
			end
		end)
		local overviewHover = create("TextButton", {
			Name = "OverviewImageHover",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 13,
		}, card)
		overviewHover.MouseEnter:Connect(function()
			tween(cardScale, T.Fast, { Scale = 1.006 })
		end)
		overviewHover.MouseLeave:Connect(function()
			tween(cardScale, T.Fast, { Scale = 1 })
		end)
		return
	end

	Util.addFeatheredGlow(card, "BrandCoralGlow", UDim2.fromScale(0.20, 0.55), 150, 130, C.coral, 4, 0.985, 0.80, 11)
	Util.addFeatheredGlow(card, "BrandCreamGlow", UDim2.fromScale(0.58, 0.42), 140, 96, C.cream, 4, 0.992, 0.90, 11)
	Util.addFeatheredGlow(card, "BrandVioletGlow", UDim2.fromScale(0.84, 0.62), 124, 112, C.violet, 4, 0.990, 0.86, 11)

	local topRim = create("Frame", {
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -56, 0, 2),
		BackgroundColor3 = C.white,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 15,
	}, card)
	corner(topRim, 999)
	gradient(topRim, 0, {
		ColorSequenceKeypoint.new(0, C.coral),
		ColorSequenceKeypoint.new(0.45, C.cream),
		ColorSequenceKeypoint.new(1, C.violet),
	})

	-- Keep a subtle visual stage behind the anime artwork.
	local logoPanel = create("Frame", {
		Name = "BrandLogoPanel",
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(178, 162),
		BackgroundColor3 = Color3.fromHex("#160D18"),
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		ZIndex = 11,
	}, card)
	corner(logoPanel, 22)
	gradient(logoPanel, 128, {
		ColorSequenceKeypoint.new(0, Color3.fromHex("#261429")),
		ColorSequenceKeypoint.new(0.58, Color3.fromHex("#171021")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#30131B")),
	})

	local markCaption = label({
		Position = UDim2.fromOffset(0, 139),
		Size = UDim2.new(1, 0, 0, 12),
		Text = "VANADORA MARK",
		TextSize = 7.5,
		Font = F.Bold,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 14,
	}, logoPanel)

	local charPick = bc.Character or "miyabi"
	if self._randomAnime and not bc.Image and not self._brandPinned then
		charPick = "random"
	end
	if charPick == "random" then
		charPick = AnimeArt.RandomHero(self._brandActiveKey)
	end
	local artStage, resolvedKey, artData, artImg = AnimeArt.BrandRender(card, charPick, 12, bc.Image)
	corner(artStage, 24)
	self._brandActiveKey = resolvedKey
	local artScale = create("UIScale", { Scale = 1 }, artStage)
	if artImg then
		local bBase = artImg.Position
		if self._animations then
			self._brandArtAnim = { obj = artImg, base = bBase, slideX = -14, slideY = 4 }
			artImg.Position = UDim2.new(bBase.X.Scale, bBase.X.Offset - 14, bBase.Y.Scale, bBase.Y.Offset + 4)
		else
			self._brandArtAnim = { obj = artImg, base = bBase, slideX = 0, slideY = 0 }
		end
	else
		self._brandArtAnim = nil
	end

	local rightCol = create("Frame", {
		Name = "BrandContent",
		Position = UDim2.fromOffset(210, 0),
		Size = UDim2.new(1, -226, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 16,
	}, card)

	local badgeTxt = tostring(bc.Badge or "ONLINE")
	local verTxt = tostring(bc.Version or ("v" .. VanadoraHub.Version))
	local fullBadge = verTxt ~= "" and (badgeTxt .. "  ·  " .. verTxt) or badgeTxt
	local badgeW = math.clamp(#fullBadge * 5.2 + 28, 108, 186)
	local badgePill = create("Frame", {
		Position = UDim2.fromOffset(0, 18),
		Size = UDim2.fromOffset(badgeW, 21),
		BackgroundColor3 = C.cardHover:Lerp(C.coral, 0.18),
		BorderSizePixel = 0,
		ZIndex = 17,
	}, rightCol)
	corner(badgePill, 999)
	stroke(badgePill, C.coral, 1, 0.55)
	local bDot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = C.coralSoft,
		BorderSizePixel = 0,
		ZIndex = 18,
	}, badgePill)
	corner(bDot, 999)
	label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -22, 1, 0),
		Text = fullBadge,
		TextSize = 8.2,
		Font = F.Bold,
		TextColor3 = C.cream,
		ZIndex = 18,
	}, badgePill)

	local charName = tostring((artData and artData.name) or "Anime Render")
	local charChipW = math.clamp(#charName * 5.2 + 20, 68, 118)
	local charChip = create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 18),
		Size = UDim2.fromOffset(charChipW, 21),
		BackgroundColor3 = Color3.fromHex("#180A0B"),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 17,
	}, rightCol)
	corner(charChip, 999)
	stroke(charChip, C.borderSoft, 1, 0.38)
	self._brandCharLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = charName,
		TextSize = 8.0,
		Font = F.Medium,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 18,
	}, charChip)

	local titleStr = tostring(bc.Title or self.Title or "VanadoraHub")
	local isDefaultWordmark = bc.UseWordmark ~= false and (bc.WordmarkUrl ~= nil or string.lower(titleStr) == "vanadorahub")

	local fallbackRich = string.lower(titleStr) == "vanadorahub"
		and string.format('<font color="#FFF5D6">VANADORA</font><font color="#F0685E">HUB</font>')
		or string.format('<font color="#FFF5D6">%s</font>', titleStr)

	local titleLbl = label({
		Name = "BrandTitleFallback",
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 0, 40),
		RichText = true,
		Text = fallbackRich,
		TextSize = 29,
		Font = F.Black,
		TextColor3 = C.white,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 17,
	}, rightCol)

	if isDefaultWordmark then
		local wmUrl = bc.WordmarkUrl or AnimeArt.WordmarkUrl
		local wmImg = create("ImageLabel", {
			Name = "VanadoraWordmark",
			Position = UDim2.fromOffset(-6, 38),
			Size = UDim2.fromOffset(316, 69),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "",
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 18,
		}, rightCol)
		Util.resolveImageAsync(wmUrl, function(resolved)
			if resolved and resolved ~= "" and wmImg.Parent then
				wmImg.Image = resolved
				if not string.match(resolved, "^https?://") then
					titleLbl.Visible = false
				else
					pcall(function()
						if wmImg.IsLoaded then
							titleLbl.Visible = false
						else
							connectOnce(wmImg:GetPropertyChangedSignal("IsLoaded"), function()
								if wmImg.Parent and wmImg.IsLoaded then
									titleLbl.Visible = false
								end
							end)
						end
					end)
				end
			end
		end)
	end

	label({
		Position = UDim2.fromOffset(0, 102),
		Size = UDim2.new(1, -6, 0, 28),
		Text = tostring(bc.Subtitle or DEFAULT_BRAND_CARD.Subtitle),
		TextSize = 9.5,
		Font = F.Regular,
		TextColor3 = C.textSoft,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 17,
	}, rightCol)

	local primaryBtn = create("TextButton", {
		Name = "BrandPrimaryBtn",
		Position = UDim2.fromOffset(0, 136),
		Size = UDim2.fromOffset(132, 32),
		BackgroundColor3 = C.white,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 20,
	}, rightCol)
	corner(primaryBtn, 999)
	gradient(primaryBtn, 95, {
		ColorSequenceKeypoint.new(0, C.coralSoft),
		ColorSequenceKeypoint.new(1, C.coralDeep),
	})
	stroke(primaryBtn, C.cream, 1, 0.72)
	primaryBtn.ClipsDescendants = true
	local pSc = create("UIScale", { Scale = 1 }, primaryBtn)
	attachShimmer(self, "brandPrimary", primaryBtn, 20, C.white, 3.8)
	attachPressBounce(primaryBtn, pSc, 0.92, 1.05)
	Icons.create(primaryBtn, "play", 11, C.white, UDim2.new(0, 18, 0.5, 0), 21)
	label({
		Position = UDim2.fromOffset(28, 0),
		Size = UDim2.new(1, -36, 1, 0),
		Text = tostring(bc.PrimaryLabel or "Load Script"),
		TextSize = 10.5,
		Font = F.Bold,
		TextColor3 = C.white,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 21,
	}, primaryBtn)
	primaryBtn.MouseEnter:Connect(function()
		Util.playSound("hover")
		tween(pSc, T.Spring, { Scale = 1.05 })
	end)
	primaryBtn.MouseLeave:Connect(function()
		tween(pSc, T.Fast, { Scale = 1 })
	end)
	primaryBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		if type(bc.Callback) == "function" then
			safeCall(bc.Callback, bc)
		elseif self._pages[2] then
			self:SelectPage(self._pages[2].Id)
		else
			self:LoadCurrentGame()
		end
	end)

	if bc.ShowShuffle ~= false then
		local shufBtn = create("TextButton", {
			Name = "BrandShuffleBtn",
			Position = UDim2.fromOffset(142, 136),
			Size = UDim2.fromOffset(102, 32),
			BackgroundColor3 = C.cardHover,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 20,
		}, rightCol)
		corner(shufBtn, 999)
		local shStroke = stroke(shufBtn, C.cream, 1, 0.45)
		local sSc = create("UIScale", { Scale = 1 }, shufBtn)
		attachPressBounce(shufBtn, sSc, 0.92, 1.04)
		local shufIc = Icons.create(shufBtn, "refresh", 11, C.cream, UDim2.new(0, 17, 0.5, 0), 21)
		if shufIc and shufIc.holder then
			shufBtn.MouseEnter:Connect(function()
				if self._animations then
					tween(shufIc.holder, T.Spring, { Rotation = shufIc.holder.Rotation + 180 })
				end
			end)
		end
		label({
			Position = UDim2.fromOffset(26, 0),
			Size = UDim2.new(1, -32, 1, 0),
			Text = tostring(bc.SecondaryLabel or "Shuffle"),
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = C.cream,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 21,
		}, shufBtn)
		shufBtn.MouseEnter:Connect(function()
			Util.playSound("hover")
			tween(shufBtn, T.Fast, { BackgroundColor3 = C.searchBg })
			tween(shStroke, T.Fast, { Color = C.cream, Transparency = 0.12 })
			tween(sSc, T.Spring, { Scale = 1.05 })
		end)
		shufBtn.MouseLeave:Connect(function()
			tween(shufBtn, T.Fast, { BackgroundColor3 = C.cardHover })
			tween(shStroke, T.Fast, { Color = C.cream, Transparency = 0.45 })
			tween(sSc, T.Fast, { Scale = 1 })
		end)
		shufBtn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			local nextKey = AnimeArt.RandomHero(self._brandActiveKey)
			self._brandCard.Character = nextKey
			self._brandCard.Image = self._brandCard.Image or HUB_OVERVIEW_IMAGE_URL
			self._brandPinned = true
			self:_renderBrandCard()
		end)
	end

	local hoverZone = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 9,
	}, card)
	hoverZone.MouseEnter:Connect(function()
		tween(artScale, T.Smooth, { Scale = 1.05 })
		tween(cardScale, T.Fast, { Scale = 1.006 })
	end)
	hoverZone.MouseLeave:Connect(function()
		tween(artScale, T.Smooth, { Scale = 1 })
		tween(cardScale, T.Fast, { Scale = 1 })
	end)
	if artImg then
		self._brandArtImg = artImg
	end
end

function Window:_buildCommunityPulseCard(host, width, yPos)
	local C = self.Colors
	local data = self._lastLoaded
	local strip = create("Frame", {
		Name = "CommunityPulseCard",
		Position = UDim2.fromOffset(0, yPos),
		Size = UDim2.fromOffset(width, 88),
		BackgroundColor3 = C.white,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 9,
	}, host)
	self._lastCardFrame = strip
	local stripSc = create("UIScale", { Scale = 1 }, strip)
	table.insert(self._homeStaggerCards, { obj = strip, scale = stripSc })
	corner(strip, 16)
	gradient(strip, 108, {
		ColorSequenceKeypoint.new(0, C.cardTop:Lerp(C.shellTop, 0.34)),
		ColorSequenceKeypoint.new(0.55, C.cardTop:Lerp(C.cardHover, 0.42)),
		ColorSequenceKeypoint.new(1, C.cardBot:Lerp(C.cardHover, 0.28)),
	})
	-- Borderless, matching the brand card above it.

	Util.addFeatheredGlow(strip, "LastGlowLeft", UDim2.fromScale(0.10, 0.5), 92, 68, C.coral, 4, 0.975, 0.78, 10)
	Util.addFeatheredGlow(strip, "LastGlowRight", UDim2.fromScale(0.90, 0.5), 88, 66, C.violet, 4, 0.985, 0.85, 10)

	local prog = math.clamp(tonumber(data.Progress) or 0.64, 0, 1)
	local softWash = create("Frame", {
		Name = "SoftProgressWash",
		Size = UDim2.new(math.max(0.06, prog), 0, 1, 0),
		BackgroundColor3 = C.coral,
		BackgroundTransparency = 0.78,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, strip)
	corner(softWash, 22)
	gradient(softWash, 0, nil, {
		NumberSequenceKeypoint.new(0, 0.74),
		NumberSequenceKeypoint.new(0.75, 0.88),
		NumberSequenceKeypoint.new(1, 1),
	})
	self._waveFrame = softWash

	local thumbWrap = create("Frame", {
		Name = "SessionThumbWrap",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Size = UDim2.fromOffset(54, 54),
		BackgroundColor3 = C.cardHover,
		BorderSizePixel = 0,
		ZIndex = 13,
	}, strip)
	corner(thumbWrap, 15)
	stroke(thumbWrap, C.coralSoft, 1.3, 0.25)

	local thumbCanvas = create("Frame", {
		Name = "SessionThumbCanvas",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 13,
	}, thumbWrap)
	corner(thumbCanvas, 15)
	self._lastThumbCanvas = thumbCanvas

	local function renderLastThumb()
		local cur = self._lastLoaded
		for _, ch in ipairs(thumbCanvas:GetChildren()) do
			if not ch:IsA("UICorner") then
				ch:Destroy()
			end
		end
		if cur.ShowCode then
			local box = create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Color3.fromHex("#F8F4F2"),
				BorderSizePixel = 0,
				ZIndex = 14,
			}, thumbCanvas)
			corner(box, 15)
			label({
				Position = UDim2.fromOffset(0, 9),
				Size = UDim2.new(1, 0, 0, 20),
				Text = tostring(cur.Code or "VH"),
				TextSize = 15,
				Font = F.Black,
				TextColor3 = Color3.fromHex("#181011"),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 15,
			}, box)
			label({
				Position = UDim2.fromOffset(0, 29),
				Size = UDim2.new(1, 0, 0, 14),
				Text = tostring(cur.SubCode or "HUB"),
				TextSize = 8.5,
				Font = F.Bold,
				TextColor3 = Color3.fromHex("#5A3435"),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 15,
			}, box)
		elseif type(cur.Image) == "string" and cur.Image ~= "" then
			local bg = create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = C.cardInner,
				BorderSizePixel = 0,
				ZIndex = 14,
			}, thumbCanvas)
			corner(bg, 15)
			Icons.create(bg, "gamepad", 22, C.textSoft, UDim2.fromScale(0.5, 0.5), 14)
			local iconImg = create("ImageLabel", {
				Name = "GameIconImg",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = "",
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = 15,
			}, thumbCanvas)
			corner(iconImg, 15)
			Util.applyImage(iconImg, cur.Image, false, 0)
		else
			AnimeArt.Thumb(thumbCanvas, cur.Thumb or "burnice", 14, cur.Image)
		end
	end
	self._renderLastThumb = renderLastThumb
	renderLastThumb()

	local statusDot = create("Frame", {
		Name = "SessionStatusDot",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 2, 1, 2),
		Size = UDim2.fromOffset(11, 11),
		BackgroundColor3 = C.cream,
		BorderSizePixel = 0,
		ZIndex = 16,
	}, thumbWrap)
	corner(statusDot, 999)
	stroke(statusDot, C.cardTop, 2, 0)
	self._lastStatusDot = statusDot

	self._lastTitle = label({
		Position = UDim2.fromOffset(80, 13),
		Size = UDim2.new(1, -306, 0, 19),
		Text = tostring(data.Title or "Detecting..."),
		TextSize = 13.5,
		Font = F.Bold,
		TextColor3 = C.white,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 13,
	}, strip)

	local statusPill = create("Frame", {
		Name = "SessionStatusPill",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -126, 0, 13),
		Size = UDim2.fromOffset(72, 18),
		BackgroundColor3 = C.cardInner:Lerp(C.cardHover, 0.45),
		BorderSizePixel = 0,
		ZIndex = 13,
	}, strip)
	corner(statusPill, 999)
	local statusPillStroke = stroke(statusPill, C.cream, 1, 0.28)
	local pillDot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 7, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = C.cream,
		BorderSizePixel = 0,
		ZIndex = 14,
	}, statusPill)
	corner(pillDot, 999)
	self._lastStatusLbl = label({
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -20, 1, 0),
		Text = tostring(data.Status or "Ready"),
		TextSize = 8.6,
		Font = F.Bold,
		TextColor3 = C.cream,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 14,
	}, statusPill)
	self._lastStatusPill = statusPill
	self._lastStatusPillStroke = statusPillStroke
	self._lastPillDot = pillDot

	local tagTxt = tostring(data.Tag or "Macro engine")
	local tagPill = create("Frame", {
		Position = UDim2.fromOffset(80, 35),
		Size = UDim2.fromOffset(math.clamp(#tagTxt * 5.4 + 16, 64, 122), 18),
		BackgroundColor3 = C.tagBg,
		BorderSizePixel = 0,
		ZIndex = 13,
	}, strip)
	corner(tagPill, 6)
	stroke(tagPill, C.coralSoft, 1, 0.48)
	self._lastTagPill = tagPill
	self._lastTagLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = tagTxt,
		TextSize = 8.5,
		Font = F.Bold,
		TextColor3 = C.white,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 14,
	}, tagPill)

	self._lastSizeLbl = label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -126, 0, 36),
		Size = UDim2.new(1, -286, 0, 15),
		Text = tostring(data.SizeText or "Ready") .. "  ·  " .. tostring(data.TimeText or "ID: 0"),
		TextSize = 8.8,
		Font = F.Medium,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 13,
	}, strip)
	self._lastTimeLbl = self._lastSizeLbl

	local barTrack = create("Frame", {
		Name = "SessionProgressTrack",
		Position = UDim2.fromOffset(80, 60),
		Size = UDim2.new(1, -244, 0, 7),
		BackgroundColor3 = C.cardInner,
		BorderSizePixel = 0,
		ZIndex = 13,
	}, strip)
	corner(barTrack, 999)
	stroke(barTrack, C.white, 0.9, 0.72)

	local barFill = create("Frame", {
		Name = "SessionProgressFill",
		Size = UDim2.new(prog, 0, 1, 0),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 14,
	}, barTrack)
	corner(barFill, 999)
	gradient(barFill, 0, {
		ColorSequenceKeypoint.new(0, C.coral),
		ColorSequenceKeypoint.new(0.65, C.coralSoft),
		ColorSequenceKeypoint.new(1, C.cream),
	})
	local tipBead = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(9, 9),
		BackgroundColor3 = C.cream,
		BorderSizePixel = 0,
		Visible = prog > 0.02,
		ZIndex = 15,
	}, barFill)
	corner(tipBead, 999)
	self._lastBarFill = barFill
	self._lastTipBead = tipBead

	self._lastPctLbl = label({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -126, 0, 64),
		Size = UDim2.fromOffset(34, 14),
		Text = tostring(math.floor(prog * 100 + 0.5)) .. "%",
		TextSize = 8.8,
		Font = F.Bold,
		TextColor3 = C.cream,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 13,
	}, strip)

	local function makeActionBtn(name, xFromRight, bg, hoverBg, strokeCol, iconKey, iconCol, iconSz, ox)
		local b = create("TextButton", {
			Name = name,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -xFromRight, 0.5, 0),
			Size = UDim2.fromOffset(30, 30),
			BackgroundColor3 = bg,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 15,
		}, strip)
		corner(b, 999)
		local bs = stroke(b, strokeCol, 1, 0.42)
		local sc = create("UIScale", { Scale = 1 }, b)
		local ic = Icons.create(b, iconKey, iconSz or 12, iconCol, UDim2.new(ox or 0.5, 0, 0.5, 0), 16)
		b.MouseEnter:Connect(function()
			Util.playSound("hover")
			tween(b, T.Fast, { BackgroundColor3 = hoverBg })
			tween(bs, T.Fast, { Transparency = 0.08 })
			tween(sc, T.Spring, { Scale = 1.09 })
		end)
		b.MouseLeave:Connect(function()
			tween(b, T.Fast, { BackgroundColor3 = bg })
			tween(bs, T.Fast, { Transparency = 0.42 })
			tween(sc, T.Fast, { Scale = 1 })
		end)
		return b, ic
	end

	local playBtn, pIcon = makeActionBtn("LastPlay", 82, C.coral, C.coralSoft, C.cream, self._lastPlaying and "pause" or "play", C.white, 12, self._lastPlaying and 0.5 or 0.54)
	local reloadBtn = makeActionBtn("LastReload", 47, C.searchBg, C.cardHover:Lerp(C.cream, 0.14), C.cream, "refresh", C.cream, 12, 0.5)
	local stopBtn = makeActionBtn("LastStop", 12, C.tagBg, Color3.fromHex("#DC2626"), C.coralSoft, "close", C.white, 11, 0.5)
	playBtn.Visible = false
	reloadBtn.Visible = false
	stopBtn.Visible = false
	local communityBtn = create("TextButton", {
		Name = "OpenCommunityChat",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(104, 30),
		BackgroundColor3 = C.coral,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 16,
	}, strip)
	corner(communityBtn, 999)
	gradient(communityBtn, 95, {
		ColorSequenceKeypoint.new(0, C.coralSoft),
		ColorSequenceKeypoint.new(1, C.coralDeep),
	})
	Icons.create(communityBtn, "chat", 12, C.white, UDim2.new(0, 19, 0.5, 0), 17)
	label({
		Position = UDim2.fromOffset(31, 0),
		Size = UDim2.new(1, -36, 1, 0),
		Text = "Open Chat",
		TextSize = 9.5,
		Font = F.Bold,
		TextColor3 = C.white,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 17,
	}, communityBtn)
	communityBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		self:OpenChat(nil, "server")
	end)

	local function syncLastVisuals(statusText)
		local p = math.clamp(tonumber(self._lastLoaded.Progress) or 0, 0, 1)
		local st = tostring(statusText or self._lastLoaded.Status or (self._lastPlaying and "Running" or "Ready"))
		self._lastLoaded.Status = st
		local stLow = string.lower(st)
		local col = C.cream
		if stLow == "running" or stLow == "active" or stLow == "complete" or stLow == "loaded" or stLow == "supported" then
			col = C.green
		elseif stLow == "universal" then
			col = C.violetSoft
		elseif stLow == "unknown" or stLow == "unsupported" or stLow == "error" or stLow == "failed" then
			col = C.red
		elseif stLow == "stopped" or stLow == "idle" then
			col = C.textMuted
		elseif stLow == "paused" or stLow == "loading" or stLow == "detecting" then
			col = C.amber
		end
		statusDot.BackgroundColor3 = col
		pillDot.BackgroundColor3 = col
		self._lastStatusLbl.Text = st
		self._lastStatusLbl.TextColor3 = col
		statusPillStroke.Color = col
		statusPill.Size = UDim2.fromOffset(math.clamp(#st * 5.6 + 24, 58, 102), 18)
		if self._lastSizeLbl then
			self._lastSizeLbl.TextColor3 = (stLow == "unknown" or stLow == "unsupported" or stLow == "error" or stLow == "failed") and C.coralSoft or C.textSoft
		end
		self._lastPctLbl.Text = tostring(math.floor(p * 100 + 0.5)) .. "%"
		tipBead.Visible = p > 0.02
		tween(barFill, T.Smooth, { Size = UDim2.new(p, 0, 1, 0) })
		tween(softWash, T.Smooth, { Size = UDim2.new(math.max(0.02, p), 0, 1, 0) })
		if pIcon and pIcon.holder and pIcon.holder.Parent then
			pIcon.holder:Destroy()
		end
		pIcon = Icons.create(playBtn, self._lastPlaying and "pause" or "play", 12, C.white, UDim2.new(self._lastPlaying and 0.5 or 0.54, 0, 0.5, 0), 16)
	end
	self._syncLastVisuals = syncLastVisuals
	syncLastVisuals(data.Status or (self._lastPlaying and "Running" or "Ready"))

	self:AddLoop("_lastLoadedTicker", 0.85, function()
		if not self._lastPlaying or self._gameLoading then
			return
		end
		if self._autoDetectGame and self._currentGame and not self._currentGame.Supported and not self._universalScript then
			self._lastPlaying = false
			return
		end
		local cur = tonumber(self._lastLoaded.Progress) or 0
		if cur >= 1 then
			self._lastPlaying = false
			syncLastVisuals("Loaded")
			return
		end
		local nxt = math.min(1, cur + 0.04)
		self._lastLoaded.Progress = nxt
		if nxt >= 1 then
			self._lastPlaying = false
			syncLastVisuals("Loaded")
		else
			syncLastVisuals("Running")
		end
	end)

	playBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		if self._autoDetectGame and type(self._lastLoaded.OnToggle) ~= "function" then
			self:LoadCurrentGame(false)
			return
		end
		if (tonumber(self._lastLoaded.Progress) or 0) >= 1 then
			self._lastLoaded.Progress = 0.08
		end
		self._lastPlaying = not self._lastPlaying
		syncLastVisuals(self._lastPlaying and "Running" or "Paused")
		if type(self._lastLoaded.OnToggle) == "function" then
			safeCall(self._lastLoaded.OnToggle, self._lastPlaying)
		end
	end)

	reloadBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		if type(self._lastLoaded.OnReload) == "function" then
			self._lastLoaded.Progress = 0.14
			self._lastPlaying = true
			syncLastVisuals("Running")
			safeCall(self._lastLoaded.OnReload)
		elseif self._autoDetectGame then
			self:DetectCurrentGame()
			if self._currentGame and (self._currentGame.Supported or self._universalScript) then
				self:LoadCurrentGame(true)
			else
				self:Notify({
					Title = "Unknown",
					Content = "Unsupported This Game (PlaceId: " .. tostring(game.PlaceId) .. ").",
					Type = "warning",
					Duration = 2.6,
				})
			end
		else
			self._lastLoaded.Progress = 0.14
			self._lastPlaying = true
			syncLastVisuals("Running")
			self:Notify({ Title = "Reloading", Content = tostring(self._lastLoaded.Title) .. " restarted cleanly.", Type = "info", Duration = 2 })
		end
	end)

	stopBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		self._lastPlaying = false
		self._lastLoaded.Progress = 0
		syncLastVisuals("Stopped")
		if type(self._lastLoaded.OnStop) == "function" then
			safeCall(self._lastLoaded.OnStop)
		end
	end)

	-- The strip is borderless, so there is no stroke to tween. PR #64 deleted
	-- `local sStroke = stroke(strip, ...)` but left these two handlers behind:
	-- they were tweening a nil, so every hover threw instead of easing. Lift the
	-- existing feathered glows instead -- same read, no stroke involved.
	local glowL = strip:FindFirstChild("LastGlowLeft")
	local glowR = strip:FindFirstChild("LastGlowRight")
	strip.MouseEnter:Connect(function()
		if glowL then tween(glowL, T.Fast, { BackgroundTransparency = 0.55 }) end
		if glowR then tween(glowR, T.Fast, { BackgroundTransparency = 0.55 }) end
	end)
	strip.MouseLeave:Connect(function()
		if glowL then tween(glowL, T.Fast, { BackgroundTransparency = 0.72 }) end
		if glowR then tween(glowR, T.Fast, { BackgroundTransparency = 0.72 }) end
	end)
end

function Window:_renderQuickScripts(width)
	local C = self.Colors
	for _, ch in ipairs(self._quickHolder:GetChildren()) do
		ch:Destroy()
	end
	for i, item in ipairs(self._quickScripts) do
		if i > 3 then
			break
		end
		local row = create("TextButton", {
			Name = "QuickRow_" .. i,
			Position = UDim2.fromOffset(0, (i - 1) * 69),
			Size = UDim2.fromOffset(width, 60),
			BackgroundColor3 = C.white,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 9,
		}, self._quickHolder)
		corner(row, 18)
		gradient(row, 90, {
			ColorSequenceKeypoint.new(0, C.cardTop:Lerp(C.shellTop, 0.25)),
			ColorSequenceKeypoint.new(1, C.cardBot:Lerp(C.cardHover, 0.30)),
		})
		local rStroke = stroke(row, C.border, 1, 0.18)

		local thumb = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 9, 0.5, 0),
			Size = UDim2.fromOffset(42, 42),
			BackgroundColor3 = C.cardHover,
			ClipsDescendants = true,
			BorderSizePixel = 0,
			ZIndex = 10,
		}, row)
		corner(thumb, 12)
		AnimeArt.Thumb(thumb, item.Thumb or (i == 1 and "kitsune" or (i == 2 and "slayer" or "pirate")), 10, item.Image)

		local sub = tostring(item.Subtitle or "")
		local rich = sub ~= ""
			and string.format('<b><font color="#%s">%s</font></b> <font color="#%s">%s</font>',
				Util.colorToHex(C.white), tostring(item.Title or "Script"), Util.colorToHex(C.textMuted), sub)
			or string.format('<b><font color="#%s">%s</font></b>', Util.colorToHex(C.white), tostring(item.Title or "Script"))

		label({
			Position = UDim2.fromOffset(62, 6),
			Size = UDim2.new(1, -90, 1, -12),
			RichText = true,
			Text = rich,
			TextSize = 10.5,
			Font = F.Medium,
			TextColor3 = C.white,
			TextWrapped = true,
			ZIndex = 10,
		}, row)

		-- Specular sweep: a soft band that drifts across the row on a long loop,
		-- so the list breathes instead of sitting dead. Clipped by the row and
		-- faded at both ends so it never shows an edge.
		local sheenHolder = create("Frame", {
			Name = "SheenHolder",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 10,
		}, row)
		corner(sheenHolder, 18)
		local sheen = create("Frame", {
			Name = "RowSheen",
			Position = UDim2.fromScale(-0.45, 0),
			Size = UDim2.fromScale(0.30, 1),
			BackgroundColor3 = C.white,
			BackgroundTransparency = 0.90,
			BorderSizePixel = 0,
			Rotation = 14,
			ZIndex = 11,
		}, sheenHolder)
		Util.gradient(sheen, 0, nil, {
			NumberSequenceKeypoint.new(0, 0.90),
			NumberSequenceKeypoint.new(0.5, 0.72),
			NumberSequenceKeypoint.new(1, 0.90),
		}, true)

		local baseY = (i - 1) * 69
		local rowSc = create("UIScale", { Scale = 1 }, row)
		local chevIc = Icons.create(row, "chevright", 11, C.textSoft, UDim2.new(1, -16, 0.5, 0), 10)
		attachPressBounce(row, rowSc, 0.965, 1)

		if self._animations then
			task.spawn(function()
				local phase = (i - 1) * 0.55
				local period = 5.4
				while sheen.Parent and row.Parent do
					local t = (tick() * 0.001) % period + phase
					local p = (t % period) / period
					-- ease so the band lingers mid-row and snaps through the edges
					local eased = p * p * (3 - 2 * p)
					sheen.Position = UDim2.fromScale(-0.45 + eased * 1.55, 0)
					task.wait(0.028)
				end
			end)
		end

		row.MouseEnter:Connect(function()
			Util.playSound("hover")
			tween(rStroke, T.Fast, { Color = C.coralSoft, Transparency = 0.12 })
			if self._animations then
				tween(row, T.Spring, { Position = UDim2.fromOffset(4, baseY) })
				if chevIc and chevIc.holder then
					tween(chevIc.holder, T.Spring, { Position = UDim2.new(1, -12, 0.5, 0) })
				end
			end
		end)
		row.MouseLeave:Connect(function()
			tween(rStroke, T.Fast, { Color = C.border, Transparency = 0.22 })
			if self._animations then
				tween(row, T.Fast, { Position = UDim2.fromOffset(0, baseY) })
				if chevIc and chevIc.holder then
					tween(chevIc.holder, T.Fast, { Position = UDim2.new(1, -16, 0.5, 0) })
				end
			end
		end)
		row.MouseButton1Click:Connect(function()
			Util.playSound("click")
			if item.PageId and self._pagesById[item.PageId] then
				self:SelectPage(item.PageId)
			elseif type(item.Callback) == "function" then
				safeCall(item.Callback, item)
			else
				self:Notify({ Title = item.Title, Content = "Quick script profile loaded!", Type = "success", Duration = 2.2 })
			end
		end)
	end
end

local function parseStatNum(v)
	local s = tostring(v or "0"):gsub(",", "")
	local n = tonumber(s:match("[%d%.]+"))
	return n or 0
end

function Window:_buildStatisticCard(host, xPos, yPos, width, height)
	local C = self.Colors
	local st = self._stats
	local card = create("Frame", {
		Name = "StatisticCard",
		Position = UDim2.fromOffset(xPos, yPos),
		Size = UDim2.fromOffset(width, height),
		BackgroundColor3 = C.white,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 9,
	}, host)
	local statSc = create("UIScale", { Scale = 1 }, card)
	table.insert(self._homeStaggerCards, { obj = card, scale = statSc })
	corner(card, 26)
	gradient(card, 145, {
		ColorSequenceKeypoint.new(0, C.statTop:Lerp(C.shellTop, 0.36)),
		ColorSequenceKeypoint.new(0.58, C.statBot:Lerp(C.cardHover, 0.40)),
		ColorSequenceKeypoint.new(1, C.statTop:Lerp(C.violet, 0.14)),
	})
	-- Borderless: matches the brand card and the strip above it.

	Util.addFeatheredGlow(card, "GlowViolet", UDim2.fromScale(0.32, 0.42), 144, 144, C.violet, 5, 0.98, 0.78, 10)
	Util.addFeatheredGlow(card, "GlowCoral", UDim2.fromScale(0.68, 0.36), 138, 138, C.coral, 5, 0.98, 0.78, 10)
	Util.addFeatheredGlow(card, "GlowCream", UDim2.fromScale(0.56, 0.62), 136, 118, C.cream, 5, 0.985, 0.86, 10)

	local livePill = create("Frame", {
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(58, 21),
		BackgroundColor3 = C.cardInner:Lerp(C.green, 0.16),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ZIndex = 16,
	}, card)
	corner(livePill, 999)
	stroke(livePill, C.green, 1, 0.28)
	local liveDot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = C.green,
		BorderSizePixel = 0,
		ZIndex = 17,
	}, livePill)
	corner(liveDot, 999)
	self:_registerPulseDot(liveDot)
	label({
		Position = UDim2.fromOffset(18, 0),
		Size = UDim2.new(1, -22, 1, 0),
		Text = tostring(st.Status or "Live"),
		TextSize = 8.8,
		Font = F.Bold,
		TextColor3 = C.green,
		ZIndex = 17,
	}, livePill)

	local trendTxt = tostring(st.Trend or "+14% wk")
	local trendPill = create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 14),
		Size = UDim2.fromOffset(math.clamp(#trendTxt * 5.4 + 18, 60, 90), 21),
		BackgroundColor3 = C.cardInner:Lerp(C.cream, 0.16),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ZIndex = 16,
	}, card)
	corner(trendPill, 999)
	stroke(trendPill, C.cream, 1, 0.30)
	label({
		Size = UDim2.fromScale(1, 1),
		Text = trendTxt,
		TextSize = 8.6,
		Font = F.Bold,
		TextColor3 = C.cream,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 17,
	}, trendPill)

	local ringStage = create("Frame", {
		Name = "StatRingStage",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 120),
		Size = UDim2.fromOffset(172, 172),
		BackgroundTransparency = 1,
		ZIndex = 12,
	}, card)

	local fallbackRing = create("Frame", {
		Name = "FallbackRing",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(130, 130),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 12,
	}, ringStage)
	corner(fallbackRing, 999)
	local fbStroke = stroke(fallbackRing, C.white, 12, 0.04)
	gradient(fbStroke, 135, {
		ColorSequenceKeypoint.new(0, C.coralSoft),
		ColorSequenceKeypoint.new(0.5, C.cream),
		ColorSequenceKeypoint.new(1, C.violetSoft),
	})

	local ringImg = create("ImageLabel", {
		Name = "StatRingVector",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(172, 172),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 14,
	}, ringStage)
	Util.resolveImageAsync(st.RingUrl or AnimeArt.StatRingUrl, function(resolved)
		if resolved and resolved ~= "" and ringImg.Parent then
			ringImg.Image = resolved
			if not string.match(resolved, "^https?://") then
				fallbackRing.Visible = false
			else
				pcall(function()
					if ringImg.IsLoaded then
						fallbackRing.Visible = false
					else
						connectOnce(ringImg:GetPropertyChangedSignal("IsLoaded"), function()
							if ringImg.Parent and ringImg.IsLoaded then
								fallbackRing.Visible = false
							end
						end)
					end
				end)
			end
		end
	end)

	pcall(function()
		tween(ringImg, TweenInfo.new(32, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false, 0), { Rotation = 360 })
	end)

	local dialBtn = create("TextButton", {
		Name = "RingCenterDial",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(102, 102),
		BackgroundColor3 = C.white,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 18,
	}, ringStage)
	corner(dialBtn, 999)
	gradient(dialBtn, 140, {
		ColorSequenceKeypoint.new(0, C.cardHover:Lerp(C.shellTop, 0.25)),
		ColorSequenceKeypoint.new(1, C.cardInner:Lerp(C.cardTop, 0.45)),
	})
	local dialStroke = stroke(dialBtn, C.cream, 1.4, 0.35)

	self._statSubLbl = label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.32, 0),
		Size = UDim2.new(1, -14, 0, 12),
		Text = string.upper(tostring(st.Label or "Total hours")),
		TextSize = 7.8,
		Font = F.Bold,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 19,
	}, dialBtn)
	self._statTotalLbl = label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.51, 0),
		Size = UDim2.new(1, -10, 0, 24),
		Text = tostring(st.Total or "12,340h"),
		TextSize = 17.5,
		Font = F.Black,
		TextColor3 = C.white,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 19,
	}, dialBtn)
	self._statShareLbl = label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.72, 0),
		Size = UDim2.new(1, -18, 0, 13),
		Text = "100% total",
		TextSize = 7.8,
		Font = F.Medium,
		TextColor3 = C.cream,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 19,
	}, dialBtn)

	local items = st.Items or DEFAULT_STATS.Items
	local defaultNames = { "Combat", "Farm", "Raids" }
	local tileGap = 8
	local sidePad = 14
	local tileW = math.floor((width - sidePad * 2 - tileGap * 2) / 3)
	self._statItemLbls = {}
	self._statBarFills = {}
	self._statTileStrokes = {}
	self._statTileBgs = {}
	self._statToneCols = {}

	local function computeShares()
		local sum = 0
		local nums = {}
		for i = 1, 3 do
			local n = items[i] and parseStatNum(items[i].Value) or 0
			nums[i] = n
			sum += n
		end
		if sum <= 0 then
			sum = 1
		end
		local shares = {}
		for i = 1, 3 do
			shares[i] = math.clamp(nums[i] / sum, 0.04, 1)
		end
		return shares
	end

	local function refreshStatSelection()
		local shares = computeShares()
		for i = 1, 3 do
			local fill = self._statBarFills[i]
			if fill then
				tween(fill, T.Smooth, { Size = UDim2.new(shares[i], 0, 1, 0) })
			end
			local isSel = self._selectedStat == i
			local ts = self._statTileStrokes[i]
			local tb = self._statTileBgs[i]
			local tc = self._statToneCols[i] or C.coral
			if ts then
				tween(ts, T.Fast, { Color = isSel and tc or C.border, Transparency = isSel and 0.08 or 0.24 })
			end
			if tb then
				tween(tb, T.Fast, { BackgroundTransparency = isSel and 0.02 or 0.12 })
			end
		end
		local sel = self._selectedStat
		if sel and items[sel] then
			local it = items[sel]
			local tc = self._statToneCols[sel] or C.cream
			self._statSubLbl.Text = string.upper(tostring(it.Label or defaultNames[sel] or ("Stat " .. sel)))
			self._statTotalLbl.Text = tostring(it.Value or "0h")
			self._statShareLbl.Text = tostring(math.floor(shares[sel] * 100 + 0.5)) .. "% share"
			self._statShareLbl.TextColor3 = tc
			tween(dialStroke, T.Fast, { Color = tc, Transparency = 0.14 })
		else
			self._statSubLbl.Text = string.upper(tostring(self._stats.Label or "Total hours"))
			self._statTotalLbl.Text = tostring(self._stats.Total or "12,340h")
			self._statShareLbl.Text = "100% total"
			self._statShareLbl.TextColor3 = C.cream
			tween(dialStroke, T.Fast, { Color = C.cream, Transparency = 0.35 })
		end
	end
	self._refreshStatSelection = refreshStatSelection

	dialBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		self._selectedStat = nil
		refreshStatSelection()
	end)

	local initShares = computeShares()
	for i = 1, 3 do
		local it = items[i]
		if it then
			local tone = string.lower(tostring(it.Tone or (i == 1 and "coral" or (i == 2 and "cream" or "violet"))))
			local bgCol = tone == "cream" and C.cream or (tone == "violet" and C.violet or C.coral)
			local icCol = tone == "cream" and C.creamDark or C.white
			self._statToneCols[i] = bgCol

			local tx = sidePad + (i - 1) * (tileW + tileGap)
			local tile = create("TextButton", {
				Name = "StatTile_" .. i,
				Position = UDim2.fromOffset(tx, height - 92),
				Size = UDim2.fromOffset(tileW, 78),
				BackgroundColor3 = C.cardInner:Lerp(C.cardHover, 0.55),
				BackgroundTransparency = 0.12,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 15,
			}, card)
			corner(tile, 16)
			local tStroke = nil -- Borderless stat tile.
			local tSc = create("UIScale", { Scale = 1 }, tile)
			self._statTileStrokes[i] = tStroke
			self._statTileBgs[i] = tile

			local badge = create("Frame", {
				Name = "StatCircle_" .. i,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 8),
				Size = UDim2.fromOffset(29, 29),
				BackgroundColor3 = bgCol,
				BorderSizePixel = 0,
				ZIndex = 16,
			}, tile)
			corner(badge, 999)
			Icons.create(badge, it.Icon or "star", 14, icCol, UDim2.fromScale(0.5, 0.5), 17, bgCol)

			local vl = label({
				Position = UDim2.fromOffset(4, 40),
				Size = UDim2.new(1, -8, 0, 14),
				Text = tostring(it.Value or "0h"),
				TextSize = 10.6,
				Font = F.Bold,
				TextColor3 = C.white,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 16,
			}, tile)
			self._statItemLbls[i] = vl

			label({
				Position = UDim2.fromOffset(4, 53),
				Size = UDim2.new(1, -8, 0, 11),
				Text = tostring(it.Label or defaultNames[i] or ""),
				TextSize = 8.4,
				Font = F.Medium,
				TextColor3 = C.textSoft,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 16,
			}, tile)

			local miniTrack = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -7),
				Size = UDim2.new(1, -16, 0, 4),
				BackgroundColor3 = C.cardInner,
				BorderSizePixel = 0,
				ZIndex = 16,
			}, tile)
			corner(miniTrack, 999)
			local miniFill = create("Frame", {
				Size = UDim2.new(initShares[i], 0, 1, 0),
				BackgroundColor3 = bgCol,
				BorderSizePixel = 0,
				ZIndex = 17,
			}, miniTrack)
			corner(miniFill, 999)
			self._statBarFills[i] = miniFill

			tile.MouseEnter:Connect(function()
				Util.playSound("hover")
				tween(tSc, T.Fast, { Scale = 1.04 })
				if self._selectedStat ~= i then
					tween(tStroke, T.Fast, { Color = bgCol, Transparency = 0.22 })
				end
			end)
			tile.MouseLeave:Connect(function()
				tween(tSc, T.Fast, { Scale = 1 })
				if self._selectedStat ~= i then
					tween(tStroke, T.Fast, { Color = C.border, Transparency = 0.24 })
				end
			end)
			tile.MouseButton1Click:Connect(function()
				Util.playSound("click")
				self._selectedStat = self._selectedStat == i and nil or i
				refreshStatSelection()
			end)
		end
	end
end

function Window:AddPage(cfg)
	cfg = type(cfg) == "string" and { Title = cfg } or (cfg or {})
	local C = self.Colors
	local id = tostring(cfg.Id or string.lower((cfg.Title or ("page_" .. (#self._pages + 1))):gsub("%s+", "_")))
	local order = #self._pages + 1

	self:_addRailButton(id, cfg.Icon or "gamepad", cfg.Title or id, order)

	local frame = create("Frame", {
		Name = "Page_" .. id,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 5,
	}, self.PageHost)

	label({
		Position = UDim2.fromOffset(2, 0),
		Size = UDim2.new(0.7, 0, 0, 26),
		Text = tostring(cfg.Title or id),
		TextSize = 20,
		Font = F.Black,
		TextColor3 = C.white,
		ZIndex = 6,
	}, frame)
	if cfg.Subtitle then
		label({
			Position = UDim2.fromOffset(2, 26),
			Size = UDim2.new(0.8, 0, 0, 15),
			Text = tostring(cfg.Subtitle),
			TextSize = 10.5,
			Font = F.Regular,
			TextColor3 = C.textMuted,
			ZIndex = 6,
		}, frame)
	end

	local scroller = create("ScrollingFrame", {
		Name = "Scroller",
		Position = UDim2.fromOffset(0, cfg.Subtitle and 50 or 36),
		Size = UDim2.new(1, 0, 1, -(cfg.Subtitle and 50 or 36)),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.coral,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 5,
	}, frame)

	local leftCol = create("Frame", {
		Name = "LeftColumn",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0.5, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, scroller)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, leftCol)

	local rightCol = create("Frame", {
		Name = "RightColumn",
		Position = UDim2.new(0.5, 8, 0, 0),
		Size = UDim2.new(0.5, -8, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 5,
	}, scroller)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, rightCol)

	local pageObj = setmetatable({
		Id = id,
		Title = tostring(cfg.Title or id),
		Frame = frame,
		Scroller = scroller,
		LeftCol = leftCol,
		RightCol = rightCol,
		Window = self,
		_secOrder = { 0, 0 },
		_sectionCards = {},
	}, Page)

	self._pagesById[id] = pageObj
	table.insert(self._pages, pageObj)
	self:_registerSearch("Page", pageObj.Title, "Navigation", pageObj)
	return pageObj
end

function Window:SelectPage(id)
	local target = self._pagesById[id]
	if not target then
		return
	end
	local C = self.Colors
	local prev = self.ActivePage
	self.ActivePage = target
	local tok = self:_nextSeq("page")

	for pid, pObj in pairs(self._pagesById) do
		pObj.Frame.Visible = (pid == id)
	end

	-- Sync segmented header capsule (Home | Credits | Settings)
	if self._headerNavBtns and self._headerActivePill then
		local hEntry = self._headerNavBtns[id]
		if hEntry then
			self._headerActivePill.Visible = true
			if self._animations and prev then
				tween(self._headerActivePill, T.Spring, {
					Position = UDim2.new(0, hEntry.x, 0.5, 0),
					Size = UDim2.fromOffset(hEntry.w, 26),
				})
			else
				self._headerActivePill.Position = UDim2.new(0, hEntry.x, 0.5, 0)
				self._headerActivePill.Size = UDim2.fromOffset(hEntry.w, 26)
			end
		else
			self._headerActivePill.Visible = false
		end
		for hid, hb in pairs(self._headerNavBtns) do
			local on = (hid == id)
			tween(hb.lbl, T.Fast, { TextColor3 = on and C.white or C.textMuted })
			if hb.icon and hb.icon.setColor then
				hb.icon.setColor(on and C.white or C.textMuted, T.Fast)
			end
		end
	end

	-- Choreographed directional or vertical entrance
	if self._animations and prev and prev ~= target then
		local ord = self._headerTabOrder or {}
		local po, no = ord[prev.Id], ord[id]
		if po and no then
			local dir = no > po and 1 or -1
			target.Frame.Position = UDim2.fromOffset(dir * 18, 0)
		else
			target.Frame.Position = UDim2.fromOffset(0, 10)
		end
		tween(target.Frame, T.Glide, { Position = UDim2.fromOffset(0, 0) })
		if id == "home" then
			self:_animateHomeEntrance()
		elseif id == "credits" and self._creditStaggerCards then
			self:_staggerReveal(self._creditStaggerCards, "credits_reveal", 0.026, 0.972)
		elseif id == "settings" and self._settingsStaggerCards then
			self:_staggerReveal(self._settingsStaggerCards, "settings_reveal", 0.024, 0.974)
		elseif target._sectionCards and #target._sectionCards > 0 then
			self:_staggerReveal(target._sectionCards, "page_sec_" .. id, 0.030, 0.974)
		end
	else
		target.Frame.Position = UDim2.fromOffset(0, 0)
	end

	-- Sync left rail indicator with elastic squash-and-stretch
	local railHit = false
	for pid, nb in pairs(self._navButtons) do
		local active = (pid == id)
		nb.glow.Visible = active
		nb.icon.setColor(active and C.coral or C.white, T.Fast)
		if nb.icon.setTransparency then
			nb.icon.setTransparency(active and 0 or 0.22, T.Fast)
		end
			if active and self._navIndicator and nb.btn then
				railHit = true
				self._navIndicator.Visible = true
				-- UIListLayout may not have calculated AbsolutePosition yet during
				-- the first SelectPage call. Use the stable layout order instead of
				-- a frame position that can still be zero at construction time.
				local navHolderY = self._navHolder and self._navHolder.Position.Y.Offset or 82
				local buttonH = nb.btn.Size.Y.Offset > 0 and nb.btn.Size.Y.Offset or 38
				local navGap = self._navPadding or 12
				local order = tonumber(nb.order) or 1
				local targetY = navHolderY + ((order - 1) * (buttonH + navGap)) + (buttonH * 0.5)
			if self._animations and prev and prev ~= target then
				tween(self._navIndicator, T.Snap, { Position = UDim2.fromOffset(3, targetY), Size = UDim2.fromOffset(3.5, 29) })
				local delayS = 0.13 / math.max(0.4, self._animSpeed or 1)
				task.delay(delayS, function()
					if not self._destroyed and self._seqTokens["page"] == tok and self._navIndicator and self._navIndicator.Parent then
						tween(self._navIndicator, T.Spring, { Size = UDim2.fromOffset(3.5, 22) })
					end
				end)
			else
				self._navIndicator.Position = UDim2.fromOffset(3, targetY)
				self._navIndicator.Size = UDim2.fromOffset(3.5, 22)
			end
		end
	end
	if self._navIndicator and not railHit then
		self._navIndicator.Visible = false
	end
	self.PageChanged:Fire(target, prev)
end

function Window:SetHeroSlide(index)
	self:_renderHeroSlide(tonumber(index) or 1)
end

function Window:SetGreeting(prefix, userName)
	local C = self.Colors
	if prefix ~= nil then
		self.GreetingPrefix = tostring(prefix)
	end
	if userName ~= nil then
		self.UserName = tostring(userName)
	end
	if self._greetLbl then
		self._greetLbl.Text = string.format('<font color="#%s">%s</font><b><font color="#%s">%s</font></b>',
			Util.colorToHex(C.textMuted), self.GreetingPrefix, Util.colorToHex(C.white), self.UserName)
	end
end

function Window:SetBrandCard(patch)
	if type(patch) ~= "table" then
		return
	end
	for k, v in pairs(patch) do
		self._brandCard[k] = v
	end
	if patch.Character ~= nil or patch.Image ~= nil then
		self._brandPinned = patch.Character ~= "random"
	end
	if self._brandSectionLbl and patch.SectionTitle then
		self._brandSectionLbl.Text = tostring(patch.SectionTitle)
	end
	if self._cardsArea then
		self:_renderBrandCard()
	end
end

function Window:ShuffleAnime()
	local nextBrand = AnimeArt.RandomHero(self._brandActiveKey)
	self._brandCard.Character = nextBrand
	self._brandCard.Image = self._brandCard.Image or HUB_OVERVIEW_IMAGE_URL
	self._brandPinned = true
	if self._cardsArea then
		self:_renderBrandCard()
	end

	local sl = self._heroSlides[self._heroIndex]
	if sl then
		local nextHero = AnimeArt.RandomHero(nextBrand)
		sl.Character = nextHero
		sl.Image = nil
		sl._pinnedChar = true
		self:_renderHeroSlide(self._heroIndex)
	end
end

function Window:SetLastLoaded(patch)
	if type(patch) ~= "table" then
		return
	end
	for k, v in pairs(patch) do
		self._lastLoaded[k] = v
	end
	if patch.Playing ~= nil then
		self._lastPlaying = patch.Playing == true
	end
	if not self._communityCard and self._lastTitle and patch.Title then
		self._lastTitle.Text = tostring(patch.Title)
	end
	if not self._communityCard and self._lastTagLbl and patch.Tag then
		self._lastTagLbl.Text = tostring(patch.Tag)
		self._lastTagPill.Size = UDim2.fromOffset(math.clamp(#self._lastTagLbl.Text * 5.3 + 16, 62, 118), 17)
	end
	if not self._communityCard and self._lastSizeLbl and (patch.SizeText ~= nil or patch.TimeText ~= nil) then
		local sz = tostring(self._lastLoaded.SizeText or "265KB / 1.2MB")
		local tm = tostring(self._lastLoaded.TimeText or "1h 23m")
		self._lastSizeLbl.Text = sz .. "  ·  " .. tm
	end
	if not self._communityCard and self._renderLastThumb and (patch.Thumb ~= nil or patch.Image ~= nil or patch.ShowCode ~= nil or patch.Code ~= nil or patch.SubCode ~= nil) then
		self._renderLastThumb()
	end
	if self._syncLastVisuals then
		self._syncLastVisuals(patch.Status)
	end
end

function Window:RegisterGame(placeIdOrSpec, entry)
	if type(entry) ~= "table" then
		if type(placeIdOrSpec) == "table" then
			entry = placeIdOrSpec
			placeIdOrSpec = entry.PlaceIds or entry.PlaceId
		else
			return self
		end
	end
	if type(placeIdOrSpec) == "number" and placeIdOrSpec > 0 then
		self._gamesRegistry[placeIdOrSpec] = entry
	elseif type(placeIdOrSpec) == "table" then
		for _, pid in ipairs(placeIdOrSpec) do
			if type(pid) == "number" and pid > 0 then
				self._gamesRegistry[pid] = entry
			end
		end
	end
	if type(entry.PlaceId) == "number" and entry.PlaceId > 0 then
		self._gamesRegistry[entry.PlaceId] = entry
	end
	if type(entry.PlaceIds) == "table" then
		for _, pid in ipairs(entry.PlaceIds) do
			if type(pid) == "number" and pid > 0 then
				self._gamesRegistry[pid] = entry
			end
		end
	end
	if type(entry.GameId) == "number" and entry.GameId > 0 then
		self._gamesByUniverse[entry.GameId] = entry
	end
	return self
end

function Window:GetCurrentGameInfo()
	local info = self._currentGame or {}
	return {
		PlaceId = info.PlaceId or (tonumber(game.PlaceId) or 0),
		GameId = info.GameId or (tonumber(game.GameId) or 0),
		Name = info.Name or "Unknown Game",
		Icon = info.Icon,
		Supported = info.Supported == true,
		Entry = info.Entry,
		Status = info.Status or "Unknown",
	}
end

function Window:DetectCurrentGame()
	local placeId = tonumber(game.PlaceId) or 0
	local gameId = tonumber(game.GameId) or 0
	local matched = self._gamesRegistry[placeId] or self._gamesByUniverse[gameId]
	local isSupported = matched ~= nil
	local hasUniversal = self._universalScript ~= nil

	local fallbackIcon = nil
	if matched and type(matched.Image) == "string" and matched.Image ~= "" then
		fallbackIcon = matched.Image
	elseif gameId > 0 then
		fallbackIcon = "rbxthumb://type=GameIcon&id=" .. tostring(math.floor(gameId)) .. "&w=150&h=150"
	elseif placeId > 0 then
		fallbackIcon = "rbxthumb://type=Asset&id=" .. tostring(math.floor(placeId)) .. "&w=150&h=150"
	end

	local initialName = (matched and matched.Name)
		or (placeId > 0 and ("Place #" .. tostring(placeId)))
		or "Unknown Map"

	local statusStr = isSupported and "Supported" or (hasUniversal and "Universal" or "Unknown")
	local tagStr = isSupported and tostring(matched.Tag or "Supported")
		or (hasUniversal and tostring(self._universalScript.Tag or "Universal") or "Unsupported")
	local metaLeft = isSupported and tostring(matched.Version or "Ready to Load")
		or (hasUniversal and "Universal Fallback" or "Unsupported This Game")
	local metaRight = "ID: " .. tostring(placeId)

	self._currentGame = {
		PlaceId = placeId,
		GameId = gameId,
		Name = initialName,
		Icon = fallbackIcon,
		Supported = isSupported,
		Entry = matched,
		Status = statusStr,
	}

	self:SetLastLoaded({
		Title = initialName,
		Image = fallbackIcon,
		ShowCode = false,
		Status = statusStr,
		Tag = tagStr,
		SizeText = metaLeft,
		TimeText = metaRight,
		Progress = 0,
		Playing = false,
	})

	if placeId > 0 then
		task.spawn(function()
			local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, placeId)
			if self._destroyed or not ok or type(info) ~= "table" then
				return
			end
			local realName = (type(info.Name) == "string" and info.Name ~= "") and info.Name or initialName
			local realIcon = fallbackIcon
			if not (matched and type(matched.Image) == "string" and matched.Image ~= "") then
				local iconId = tonumber(info.IconImageAssetId) or 0
				if iconId > 0 then
					realIcon = "rbxassetid://" .. tostring(math.floor(iconId))
				end
			end
			self._currentGame.Name = realName
			self._currentGame.Icon = realIcon
			self:SetLastLoaded({
				Title = (matched and matched.Title) or realName,
				Image = realIcon,
			})
		end)
	end

	if self._autoLoadGame and (isSupported or hasUniversal) then
		task.defer(function()
			if not self._destroyed then
				self:LoadCurrentGame(false)
			end
		end)
	end

	return self:GetCurrentGameInfo()
end

function Window:LoadCurrentGame(force)
	if self._destroyed then
		return false
	end
	if self._gameLoading and not force then
		return false
	end
	local info = self._currentGame
	local entry = (info and info.Entry) or self._universalScript
	local isUniversal = (info == nil or info.Entry == nil) and (self._universalScript ~= nil)

	if not entry then
		self._lastPlaying = false
		self:SetLastLoaded({
			Status = "Unknown",
			Tag = "Unsupported",
			SizeText = "Unsupported This Game",
			TimeText = "ID: " .. tostring(game.PlaceId or 0),
			Progress = 0,
			Playing = false,
		})
		self:Notify({
			Title = "Unknown",
			Content = "Unsupported This Game — no loader found for PlaceId " .. tostring(game.PlaceId or 0) .. ".",
			Type = "warning",
			Duration = 3,
		})
		return false
	end

	self._gameLoading = true
	self._lastPlaying = true
	self:SetLastLoaded({
		Status = "Loading",
		Tag = isUniversal and "Universal" or tostring(entry.Tag or "Loader"),
		SizeText = "Executing script...",
		TimeText = "ID: " .. tostring(info.PlaceId or game.PlaceId or 0),
		Progress = 0.28,
		Playing = true,
	})

	task.spawn(function()
		local okExec, errMsg = true, nil
		if type(entry.Callback) == "function" then
			self:SetLastLoaded({ Progress = 0.65, Status = "Loading" })
			okExec, errMsg = pcall(entry.Callback, self, self:GetCurrentGameInfo())
		elseif type(entry.Url) == "string" and entry.Url ~= "" then
			self:SetLastLoaded({ Progress = 0.45, Status = "Loading", SizeText = "Fetching script..." })
			local okGet, src = pcall(function()
				return game:HttpGet(entry.Url)
			end)
			if not okGet or type(src) ~= "string" or src == "" then
				okExec = false
				errMsg = "HTTP fetch failed"
			else
				self:SetLastLoaded({ Progress = 0.78, Status = "Loading", SizeText = "Running chunk..." })
				local ls = loadstring
				if type(ls) ~= "function" then
					okExec = false
					errMsg = "loadstring unavailable"
				else
					local fn, compErr = ls(src)
					if type(fn) ~= "function" then
						okExec = false
						errMsg = tostring(compErr or "compile error")
					else
						okExec, errMsg = pcall(fn)
					end
				end
			end
		else
			self:SetLastLoaded({ Progress = 0.72, Status = "Loading" })
		end

		self._gameLoading = false
		if self._destroyed then
			return
		end
		if okExec then
			self._lastPlaying = false
			self:SetLastLoaded({
				Status = "Loaded",
				Tag = isUniversal and "Universal" or tostring(entry.Tag or "Supported"),
				SizeText = isUniversal and "Universal Loaded" or tostring(entry.Version or "Script Loaded"),
				TimeText = "ID: " .. tostring(info.PlaceId or game.PlaceId or 0),
				Progress = 1,
				Playing = false,
			})
			self:Notify({
				Title = isUniversal and "Universal Loader" or "Script Loaded",
				Content = tostring(info.Name or self._lastLoaded.Title) .. " loaded successfully.",
				Type = "success",
				Duration = 2.6,
			})
		else
			self._lastPlaying = false
			self:SetLastLoaded({
				Status = "Error",
				SizeText = "Load Failed",
				Progress = 0,
				Playing = false,
			})
			self:Notify({
				Title = "Loader Error",
				Content = tostring(errMsg or "Execution failed"),
				Type = "error",
				Duration = 3.2,
			})
		end
	end)
	return true
end

function Window:SetStatistic(total, labelText, itemValues)
	if total ~= nil then
		self._stats.Total = tostring(total)
	end
	if labelText ~= nil then
		self._stats.Label = tostring(labelText)
	end
	if type(itemValues) == "table" and self._statItemLbls then
		local items = self._stats.Items
		for i = 1, 3 do
			if itemValues[i] ~= nil then
				if items and items[i] then
					items[i].Value = tostring(itemValues[i])
				end
				if self._statItemLbls[i] then
					self._statItemLbls[i].Text = tostring(itemValues[i])
				end
			end
		end
	end
	if self._refreshStatSelection then
		self._refreshStatSelection()
	elseif self._statTotalLbl and self._statSubLbl then
		self._statTotalLbl.Text = tostring(self._stats.Total or "")
		self._statSubLbl.Text = string.upper(tostring(self._stats.Label or ""))
	end
end

function Window:_registerSearch(kind, name, subtitle, pageObj)
	table.insert(self._searchItems, { kind = kind, name = tostring(name), subtitle = tostring(subtitle or ""), page = pageObj })
end

function Window:_buildPopovers(root)
	local C = self.Colors
	local sp = create("Frame", {
		Name = "SearchPopup",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -286, 0, 58),
		Size = UDim2.fromOffset(236, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.railTop,
		Visible = false,
		BorderSizePixel = 0,
		ZIndex = 40,
	}, root)
	corner(sp, 16)
	stroke(sp, C.border, 1, 0.2)
	Util.padding(sp, 6, 6, 6, 6)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, sp)
	self._searchPop = sp
	self._searchPopScale = create("UIScale", { Scale = 1 }, sp)

	local np = create("Frame", {
		Name = "NotifPopup",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -104, 0, 58),
		Size = UDim2.fromOffset(262, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.white,
		Visible = false,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 40,
	}, root)
	corner(np, 14)
	gradient(np, 160, {
		ColorSequenceKeypoint.new(0, C.railTop:Lerp(C.cardInner, 0.25)),
		ColorSequenceKeypoint.new(1, C.railBot:Lerp(C.cardInner, 0.35)),
	})
	stroke(np, C.border, 1, 0.35)
	Util.padding(np, 9, 9, 9, 9)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, np)
	self._notifPop = np
	self._notifPopScale = create("UIScale", { Scale = 1 }, np)
end

function Window:_updateSearchPopup(query)
	local C = self.Colors
	local pop = self._searchPop
	if not pop then
		return
	end
	for _, ch in ipairs(pop:GetChildren()) do
		if ch:IsA("TextButton") or ch:IsA("TextLabel") then
			ch:Destroy()
		end
	end
	local q = string.lower(tostring(query or "")):gsub("^%s+", ""):gsub("%s+$", "")
	if q == "" then
		pop.Visible = false
		return
	end
	local hits = 0
	for _, item in ipairs(self._searchItems) do
		if string.find(string.lower(item.name), q, 1, true) or string.find(string.lower(item.subtitle), q, 1, true) then
			hits += 1
			if hits <= 6 then
				local row = create("TextButton", {
					LayoutOrder = hits,
					Size = UDim2.new(1, 0, 0, 30),
					BackgroundColor3 = C.searchBg,
					AutoButtonColor = false,
					Text = "",
					BorderSizePixel = 0,
					ZIndex = 41,
				}, pop)
				corner(row, 9)
				label({
					Position = UDim2.fromOffset(10, 0),
					Size = UDim2.new(1, -68, 1, 0),
					Text = item.name,
					TextSize = 10.5,
					Font = F.Bold,
					TextColor3 = C.white,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 42,
				}, row)
				label({
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					Size = UDim2.fromOffset(56, 16),
					Text = item.subtitle,
					TextSize = 8.5,
					Font = F.Medium,
					TextColor3 = C.textMuted,
					TextXAlignment = Enum.TextXAlignment.Right,
					ZIndex = 42,
				}, row)
				row.MouseButton1Click:Connect(function()
					Util.playSound("click")
					pop.Visible = false
					self._searchBox.Text = ""
					if item.page then
						self:SelectPage(item.page.Id)
					end
				end)
			end
		end
	end
	if hits == 0 then
		label({
			Size = UDim2.new(1, 0, 0, 24),
			Text = "No matching scripts or controls.",
			TextSize = 10,
			TextColor3 = C.textMuted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 41,
		}, pop)
	end
	local wasOpen = pop.Visible
	pop.Visible = true
	if not wasOpen and self._animations and self._searchPopScale then
		self._searchPopScale.Scale = 0.92
		tween(self._searchPopScale, T.Spring, { Scale = 1 })
	end
end

function Window:_rebuildNotifList()
	local C = self.Colors
	local pop = self._notifPop
	if not pop then
		return
	end
	for _, ch in ipairs(pop:GetChildren()) do
		if ch:IsA("GuiObject") then
			ch:Destroy()
		end
	end

	local hdr = create("Frame", {
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 41,
	}, pop)
	label({
		Position = UDim2.fromOffset(2, 0),
		Size = UDim2.fromOffset(92, 22),
		Text = "Notifications",
		TextSize = 11.8,
		Font = F.Bold,
		TextColor3 = C.white,
		ZIndex = 42,
	}, hdr)

	local cntPill = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 88, 0.5, 0),
		Size = UDim2.fromOffset(20, 15),
		BackgroundColor3 = C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 42,
	}, hdr)
	corner(cntPill, 999)
	label({
		Size = UDim2.fromScale(1, 1),
		Text = tostring(#self._notifHistory),
		TextSize = 8.8,
		Font = F.Bold,
		TextColor3 = C.cream,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 43,
	}, cntPill)

	if #self._notifHistory > 0 then
		local clr = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -2, 0.5, 0),
			Size = UDim2.fromOffset(42, 18),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "Clear",
			TextSize = 9.8,
			Font = F.Medium,
			TextColor3 = C.coralSoft,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 42,
		}, hdr)
		clr.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:ClearNotifications()
		end)
	end

	if #self._notifHistory == 0 then
		label({
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 28),
			Text = "No recent notifications.",
			TextSize = 10,
			Font = F.Medium,
			TextColor3 = C.textMuted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 42,
		}, pop)
		return
	end

	local listH = math.min(204, #self._notifHistory * 44)
	local scroll = create("ScrollingFrame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, listH),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.coral,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
		ZIndex = 41,
	}, pop)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, scroll)

	for i, n in ipairs(self._notifHistory) do
		local tCol = n.kind == "success" and C.green
			or (n.kind == "warning" and C.amber)
			or (n.kind == "error" and C.red)
			or (n.kind == "chat" and C.violetSoft)
			or C.coralSoft
		local icKey = n.icon or (n.kind == "success" and "check"
			or (n.kind == "warning" and "warn")
			or (n.kind == "error" and "close")
			or (n.kind == "chat" and "chat")
			or "info")
		local card = create("Frame", {
			LayoutOrder = i,
			Size = UDim2.new(1, -2, 0, 38),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = C.cardInner:Lerp(C.cardTop, 0.4),
			BorderSizePixel = 0,
			ZIndex = 42,
		}, scroll)
		corner(card, 9)
		-- Borderless notification rows.

		Util.padding(card, 6, 8, 6, 8)

		local icWrap = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(20, 20),
			BackgroundColor3 = C.cardInner:Lerp(tCol, 0.24),
			BorderSizePixel = 0,
			ZIndex = 43,
		}, card)
		corner(icWrap, 999)
		Icons.create(icWrap, icKey, 9.5, tCol, UDim2.fromScale(0.5, 0.5), 44)

		label({
			Position = UDim2.fromOffset(27, 0),
			Size = UDim2.new(1, -60, 0, 13),
			Text = n.title,
			TextSize = 10.6,
			Font = F.Bold,
			TextColor3 = C.white,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 43,
		}, card)
		label({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(32, 12),
			Text = tostring(n.time or ""),
			TextSize = 8.4,
			Font = F.Medium,
			TextColor3 = C.textMuted,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 43,
		}, card)
		label({
			Position = UDim2.fromOffset(27, 13),
			Size = UDim2.new(1, -27, 0, 13),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = n.content,
			TextSize = 9.5,
			Font = F.Regular,
			TextColor3 = C.textSoft,
			TextWrapped = true,
			ZIndex = 43,
		}, card)
	end
end

function Window:_buildFloatingDock()
	local C = self.Colors
	local dockW = math.clamp(#self.Title * 7 + 184, 246, 336)
	local anchor, initPos = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -22)
	local dp = self._dockPosition
	if typeof(dp) == "UDim2" then
		anchor = Vector2.new(0.5, 0.5)
		initPos = dp
	elseif dp == "top" then
		anchor = Vector2.new(0.5, 0)
		initPos = UDim2.new(0.5, 0, 0, 56)
	elseif dp == "bottom-left" then
		anchor = Vector2.new(0, 1)
		initPos = UDim2.new(0, 22, 1, -22)
	elseif dp == "bottom-right" then
		anchor = Vector2.new(1, 1)
		initPos = UDim2.new(1, -22, 1, -22)
	end

	local dock = create("Frame", {
		Name = "FloatingDock",
		AnchorPoint = anchor,
		Position = initPos,
		Size = UDim2.fromOffset(dockW, 44),
		BackgroundColor3 = C.white,
		Visible = false,
		BorderSizePixel = 0,
		ZIndex = 50,
	}, self.Gui)
	corner(dock, 999)
	gradient(dock, 95, {
		ColorSequenceKeypoint.new(0, C.railTop),
		ColorSequenceKeypoint.new(1, C.railBot),
	})
	local dStroke = stroke(dock, C.coral, 1.25, 0.42)
	local dSc = create("UIScale", { Scale = 1 }, dock)

	local sh = create("Frame", {
		Name = "DockShadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 4),
		Size = UDim2.new(1, 12, 1, 12),
		BackgroundColor3 = Color3.fromHex("#0D0404"),
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 49,
	}, dock)
	corner(sh, 999)

	local coin = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 51,
	}, dock)
	mountBrandLogo(coin, 30, 52, self.LogoUrl, self.Logo or "vanadora", 16, C.cream)

	self._dockStatusDot = create("Frame", {
		Name = "DockActiveDot",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 1, 1, 1),
		Size = UDim2.fromOffset(9, 9),
		BackgroundColor3 = C.green,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 53,
	}, coin)
	corner(self._dockStatusDot, 999)
	stroke(self._dockStatusDot, C.railTop, 1.5, 0)

	label({
		Position = UDim2.fromOffset(45, 0),
		Size = UDim2.new(1, -162, 1, 0),
		Text = self.Title,
		TextSize = 11.5,
		Font = F.Bold,
		TextColor3 = C.white,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 51,
	}, dock)

	local pill = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -72, 0.5, 0),
		Size = UDim2.fromOffset(46, 20),
		BackgroundColor3 = C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 51,
	}, dock)
	corner(pill, 999)
	stroke(pill, C.borderSoft, 1, 0.45)
	self._dockBadge = label({
		Size = UDim2.fromScale(1, 1),
		Text = "IDLE",
		TextSize = 8.5,
		Font = F.Bold,
		TextColor3 = C.cream,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 52,
	}, pill)

	local dragZone = create("TextButton", {
		Name = "DockDragZone",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, -70, 1, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 54,
	}, dock)

	local expBtn = create("TextButton", {
		Name = "DockOpenBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -39, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = C.searchBg,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 55,
	}, dock)
	corner(expBtn, 999)
	local expStroke = stroke(expBtn, C.borderSoft, 1, 0.45)
	Icons.create(expBtn, "expand", 12, C.cream, UDim2.fromScale(0.5, 0.5), 56)
	expBtn.MouseEnter:Connect(function()
		Util.playSound("hover")
		tween(expBtn, T.Fast, { BackgroundColor3 = C.cardHover })
		tween(expStroke, T.Fast, { Color = C.cream, Transparency = 0.15 })
	end)
	expBtn.MouseLeave:Connect(function()
		tween(expBtn, T.Fast, { BackgroundColor3 = C.searchBg })
		tween(expStroke, T.Fast, { Color = C.borderSoft, Transparency = 0.45 })
	end)
	expBtn.MouseButton1Click:Connect(function()
		Util.playSound("open")
		self:Restore()
	end)

	local clsBtn = create("TextButton", {
		Name = "DockCloseBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -7, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = Color3.fromHex("#3F191C"),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 55,
	}, dock)
	corner(clsBtn, 999)
	local clsStroke = stroke(clsBtn, C.coral, 1, 0.5)
	Icons.create(clsBtn, "close", 11, Color3.fromHex("#FECACA"), UDim2.fromScale(0.5, 0.5), 56)
	clsBtn.MouseEnter:Connect(function()
		Util.playSound("hover")
		tween(clsBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#DC2626") })
		tween(clsStroke, T.Fast, { Color = Color3.fromHex("#FCA5A5"), Transparency = 0.1 })
	end)
	clsBtn.MouseLeave:Connect(function()
		tween(clsBtn, T.Fast, { BackgroundColor3 = Color3.fromHex("#3F191C") })
		tween(clsStroke, T.Fast, { Color = C.coral, Transparency = 0.5 })
	end)
	clsBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		if self._confirmOnClose then
			self:Restore()
			self:RequestClose()
		else
			self:Close(true)
		end
	end)

	local function clampDock(px, py)
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local halfW = dockW * 0.5 + 10
		local halfH = 30
		local cx = math.clamp(px, halfW, math.max(halfW, vp.X - halfW))
		local cy = math.clamp(py, halfH, math.max(halfH, vp.Y - halfH))
		return cx, cy
	end

	local drag, moved, sPt, sCenter = false, false, Vector2.zero, Vector2.zero
	dragZone.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			drag = true
			moved = false
			sPt = Vector2.new(inp.Position.X, inp.Position.Y)
			local ap = dock.AbsolutePosition
			local as = dock.AbsoluteSize
			sCenter = Vector2.new(ap.X + as.X * 0.5, ap.Y + as.Y * 0.5)
			tween(dSc, T.Press, { Scale = 0.96 })
		end
	end)
	self.maid:Give(UserInputService.InputChanged:Connect(function(inp)
		if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = Vector2.new(inp.Position.X, inp.Position.Y) - sPt
			if d.Magnitude >= 7 then
				moved = true
			end
			if moved then
				local cx, cy = clampDock(sCenter.X + d.X, sCenter.Y + d.Y)
				dock.AnchorPoint = Vector2.new(0.5, 0.5)
				local targetPos = UDim2.fromOffset(cx, cy)
				if self._animations then
					self._dockDragTarget = targetPos
				else
					self._dockDragTarget = nil
					dock.Position = targetPos
				end
			end
		end
	end))
	self.maid:Give(UserInputService.InputEnded:Connect(function(inp)
		if drag and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
			drag = false
			tween(dSc, T.Spring, { Scale = 1 })
			if not moved then
				Util.playSound("open")
				self:Restore()
			end
		end
	end))
	dragZone.MouseEnter:Connect(function()
		tween(dStroke, T.Fast, { Transparency = 0.12 })
		tween(dSc, T.Fast, { Scale = 1.03 })
	end)
	dragZone.MouseLeave:Connect(function()
		tween(dStroke, T.Fast, { Transparency = 0.42 })
		tween(dSc, T.Fast, { Scale = 1 })
	end)

	self.FloatingDock = dock
	self._dockScale = dSc
end

function Window:_buildCloseModal(root)
	local C = self.Colors
	local scrim = create("TextButton", {
		Name = "CloseModalScrim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#0C0405"),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		BorderSizePixel = 0,
		ZIndex = 70,
	}, root)
	corner(scrim, R.Shell)
	scrim.MouseButton1Click:Connect(function()
		self:DismissCloseModal()
	end)

	local modal = create("Frame", {
		Name = "CloseModalCard",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(356, 178),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 72,
	}, scrim)
	corner(modal, 22)
	gradient(modal, 145, {
		ColorSequenceKeypoint.new(0, C.cardTop),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#1A0A0B")),
	})
	stroke(modal, C.coral, 1.2, 0.45)
	local mSc = create("UIScale", { Scale = 0.9 }, modal)

	local blocker = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 72,
	}, modal)
	blocker.MouseButton1Click:Connect(function() end)

	local topBar = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(116, 3),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 74,
	}, modal)
	corner(topBar, 999)
	gradient(topBar, 0, {
		ColorSequenceKeypoint.new(0, C.cream),
		ColorSequenceKeypoint.new(0.5, C.coral),
		ColorSequenceKeypoint.new(1, C.violet),
	})

	local badge = create("Frame", {
		Position = UDim2.fromOffset(22, 22),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = Color3.fromHex("#3D1619"),
		BorderSizePixel = 0,
		ZIndex = 74,
	}, modal)
	corner(badge, 14)
	stroke(badge, C.coral, 1, 0.45)
	Icons.create(badge, "power", 18, C.coralSoft, UDim2.fromScale(0.5, 0.5), 75)

	label({
		Position = UDim2.fromOffset(74, 22),
		Size = UDim2.new(1, -96, 0, 22),
		Text = "Close " .. self.Title .. "?",
		TextSize = 15,
		Font = F.Bold,
		TextColor3 = C.white,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 74,
	}, modal)

	label({
		Position = UDim2.fromOffset(74, 44),
		Size = UDim2.new(1, -96, 0, 16),
		Text = "Choose whether to hide or unload.",
		TextSize = 10.5,
		Font = F.Medium,
		TextColor3 = C.textMuted,
		ZIndex = 74,
	}, modal)

	local infoBox = create("Frame", {
		Position = UDim2.fromOffset(22, 74),
		Size = UDim2.new(1, -44, 0, 38),
		BackgroundColor3 = Color3.fromHex("#190A0B"),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 74,
	}, modal)
	corner(infoBox, 12)
	stroke(infoBox, C.borderSoft, 1, 0.55)
	label({
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -24, 1, 0),
		Text = "Minimize keeps active scripts running in the bottom dock. Unload stops every loop and removes the UI.",
		TextSize = 9.5,
		Font = F.Regular,
		TextColor3 = C.textSoft,
		TextWrapped = true,
		ZIndex = 75,
	}, infoBox)

	local function makeModalBtn(name, xPos, w, text, iconKey, bg, hoverBg, textCol, strokeCol, onClick)
		local btn = create("TextButton", {
			Name = name,
			Position = UDim2.new(0, xPos, 1, -50),
			Size = UDim2.fromOffset(w, 34),
			BackgroundColor3 = bg,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 75,
		}, modal)
		corner(btn, 999)
		local bs = stroke(btn, strokeCol, 1, 0.35)
		local sc = create("UIScale", { Scale = 1 }, btn)
		if iconKey then
			Icons.create(btn, iconKey, 12, textCol, UDim2.new(0, 18, 0.5, 0), 76)
			label({
				Position = UDim2.fromOffset(28, 0),
				Size = UDim2.new(1, -34, 1, 0),
				Text = text,
				TextSize = 10.5,
				Font = F.Bold,
				TextColor3 = textCol,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 76,
			}, btn)
		else
			label({
				Size = UDim2.fromScale(1, 1),
				Text = text,
				TextSize = 10.5,
				Font = F.Bold,
				TextColor3 = textCol,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 76,
			}, btn)
		end
		btn.MouseEnter:Connect(function()
			Util.playSound("hover")
			tween(btn, T.Fast, { BackgroundColor3 = hoverBg })
			tween(bs, T.Fast, { Transparency = 0.08 })
			tween(sc, T.Fast, { Scale = 1.03 })
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, T.Fast, { BackgroundColor3 = bg })
			tween(bs, T.Fast, { Transparency = 0.35 })
			tween(sc, T.Fast, { Scale = 1 })
		end)
		btn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			onClick()
		end)
		return btn
	end

	makeModalBtn("ModalCancelBtn", 22, 86, "Cancel", nil, C.searchBg, C.cardHover, C.textSoft, C.borderSoft, function()
		self:DismissCloseModal()
	end)
	makeModalBtn("ModalMinimizeBtn", 116, 108, "Minimize", "minimize", Color3.fromHex("#36261E"), Color3.fromHex("#4C3527"), C.cream, C.cream, function()
		self:DismissCloseModal(true)
		self:Minimize()
	end)
	makeModalBtn("ModalUnloadBtn", 232, 102, "Unload", "power", Color3.fromHex("#C83434"), Color3.fromHex("#EF4444"), C.white, Color3.fromHex("#FCA5A5"), function()
		self:Close(true)
	end)

	self._closeScrim = scrim
	self._closeModalScale = mSc
end

function Window:_buildNotifications()
	local stack = create("Frame", {
		Name = "Notifications",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(260, 260),
		BackgroundTransparency = 1,
		ZIndex = 60,
	}, self.Gui)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, stack)
	self._notifStack = stack
	self._notifOrder = 0
end

function Window:ClearNotifications()
	table.clear(self._notifHistory)
	if self._bellDot then
		self._bellDot.Visible = false
	end
	for _, entry in ipairs(table.clone(self._activeToasts)) do
		if type(entry.dismiss) == "function" then
			entry.dismiss(true)
		end
	end
	table.clear(self._activeToasts)
	if self._notifPop and self._notifPop.Visible then
		self:_rebuildNotifList()
	end
end

function Window:Notify(cfg)
	if self._destroyed or not self._notifStack then
		return nil
	end
	cfg = type(cfg) == "string" and { Title = self.Title, Content = cfg } or (cfg or {})
	local C = self.Colors
	local tKey = string.lower(tostring(cfg.Type or "info"))
	local barCol = tKey == "success" and C.green
		or (tKey == "warning" and C.amber)
		or (tKey == "error" and C.red)
		or (tKey == "chat" and C.violetSoft)
		or C.coralSoft
	local iconKey = cfg.Icon or (tKey == "success" and "check"
		or (tKey == "warning" and "warn")
		or (tKey == "error" and "close")
		or (tKey == "chat" and "chat")
		or "info")
	local titleStr = tostring(cfg.Title or self.Title)
	local bodyStr = tostring(cfg.Content or cfg.Description or "")
	local dur = cfg.Duration ~= nil and tonumber(cfg.Duration) or 3.2
	local okT, timeStr = pcall(os.date, "%H:%M")
	timeStr = (okT and timeStr) or ""

	table.insert(self._notifHistory, 1, {
		title = titleStr,
		content = bodyStr,
		kind = tKey,
		icon = iconKey,
		time = timeStr,
	})
	if #self._notifHistory > 20 then
		table.remove(self._notifHistory)
	end
	if self._bellDot and not (self._notifPop and self._notifPop.Visible) then
		self._bellDot.Visible = true
	end
	if self._animations and self._bellBtn and self._bellBtn.Parent then
		self._bellSwingT = 0
	end
	if self._notifPop and self._notifPop.Visible then
		self:_rebuildNotifList()
	end

	while #self._activeToasts >= 4 do
		local oldest = table.remove(self._activeToasts, 1)
		if oldest and oldest.dismiss then
			oldest.dismiss(true)
		end
	end

	if cfg.Silent ~= true then
		Util.playSound("notify")
	end
	self._notifOrder += 1

	local wrap = create("Frame", {
		Name = "ToastWrap_" .. tostring(self._notifOrder),
		LayoutOrder = self._notifOrder,
		Size = UDim2.fromOffset(252, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 61,
	}, self._notifStack)

	local toast = create("Frame", {
		Name = "ToastCard",
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, 0, 0, 42),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.railTop:Lerp(C.cardInner, 0.38),
		BackgroundTransparency = 0.04,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 62,
	}, wrap)
	corner(toast, 12)
	local tStroke = stroke(toast, C.border, 1, 0.42)

	local bodyPad = create("Frame", {
		Size = UDim2.new(1, 0, 0, 40),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 63,
	}, toast)
	Util.padding(bodyPad, 8, 9, 10, 10)

	local badge = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = C.cardInner:Lerp(barCol, 0.24),
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 64,
	}, bodyPad)
	corner(badge, 999)
	stroke(badge, barCol, 0.9, 0.52)
	if type(cfg.Image) == "string" and cfg.Image ~= "" then
		local tImg = create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Image = "",
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 65,
		}, badge)
		corner(tImg, 999)
		Util.applyImage(tImg, cfg.Image, false, 0)
	else
		Icons.create(badge, iconKey, 11.5, barCol:Lerp(C.white, 0.2), UDim2.fromScale(0.5, 0.5), 65)
	end

	local closeBtn = create("TextButton", {
		Name = "ToastClose",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 1),
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = C.searchBg,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 67,
	}, bodyPad)
	corner(closeBtn, 999)
	local closeIc = Icons.create(closeBtn, "close", 8, C.textMuted, UDim2.fromScale(0.5, 0.5), 68)

	local textCol = create("Frame", {
		Position = UDim2.fromOffset(33, 0),
		Size = UDim2.new(1, -52, 0, 22),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 64,
	}, bodyPad)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 1),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, textCol)

	label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 14),
		Text = titleStr,
		TextSize = 11.4,
		Font = F.Bold,
		TextColor3 = C.white,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 65,
	}, textCol)

	if bodyStr ~= "" then
		label({
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 12),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = bodyStr,
			TextSize = 10.1,
			Font = F.Regular,
			TextColor3 = C.textSoft,
			TextWrapped = true,
			LineHeight = 1.12,
			ZIndex = 65,
		}, textCol)
	end

	local dismissed = false
	local hovered = false
	local entryRef
	local function dismiss(instant)
		if dismissed then
			return
		end
		dismissed = true
		for i, e in ipairs(self._activeToasts) do
			if e == entryRef then
				table.remove(self._activeToasts, i)
				break
			end
		end
		if not wrap.Parent then
			return
		end
		if instant then
			wrap:Destroy()
			return
		end
		local tw = tween(toast, T.Fast, { Position = UDim2.fromOffset(32, 0), BackgroundTransparency = 1 })
		if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
			connectOnce(tw.Completed, function()
				if wrap.Parent then
					wrap:Destroy()
				end
			end)
		else
			wrap:Destroy()
		end
	end
	entryRef = { wrap = wrap, dismiss = dismiss }
	table.insert(self._activeToasts, entryRef)

	if type(cfg.Actions) == "table" and #cfg.Actions > 0 then
		local actRow = create("Frame", {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			ZIndex = 66,
		}, textCol)
		Util.padding(actRow, 4, 0, 0, 0)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, actRow)
		for idx, act in ipairs(cfg.Actions) do
			local aLbl = tostring(act.Label or "Open")
			local isPri = act.Primary == true or idx == 1
			local ab = create("TextButton", {
				LayoutOrder = idx,
				Size = UDim2.fromOffset(math.clamp(#aLbl * 6.0 + 16, 44, 100), 18),
				BackgroundColor3 = isPri and barCol or C.searchBg,
				AutoButtonColor = false,
				Text = aLbl,
				TextSize = 9.2,
				Font = F.Bold,
				TextColor3 = isPri and C.white or C.cream,
				BorderSizePixel = 0,
				ZIndex = 67,
			}, actRow)
			corner(ab, 999)
			ab.MouseButton1Click:Connect(function()
				Util.playSound("click")
				if type(act.Callback) == "function" then
					safeCall(act.Callback)
				end
				if act.KeepOpen ~= true then
					dismiss(false)
				end
			end)
		end
	end

	local progTrack = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, -2),
		Size = UDim2.new(1, -20, 0, 2),
		BackgroundColor3 = C.border,
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 65,
	}, toast)
	corner(progTrack, 999)
	local progFill = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = barCol,
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		ZIndex = 66,
	}, progTrack)
	corner(progFill, 999)

	closeBtn.MouseEnter:Connect(function()
		tween(closeBtn, T.Fast, { BackgroundTransparency = 0.2 })
		if closeIc and closeIc.setColor then
			closeIc.setColor(C.white, T.Fast)
		end
	end)
	closeBtn.MouseLeave:Connect(function()
		tween(closeBtn, T.Fast, { BackgroundTransparency = 1 })
		if closeIc and closeIc.setColor then
			closeIc.setColor(C.textMuted, T.Fast)
		end
	end)
	closeBtn.MouseButton1Click:Connect(function()
		Util.playSound("click")
		dismiss(false)
	end)

	toast.MouseEnter:Connect(function()
		hovered = true
		tween(tStroke, T.Fast, { Color = barCol, Transparency = 0.25 })
	end)
	toast.MouseLeave:Connect(function()
		hovered = false
		tween(tStroke, T.Fast, { Color = C.border, Transparency = 0.42 })
	end)

	if not (type(cfg.Actions) == "table" and #cfg.Actions > 0) then
		local hit = create("TextButton", {
			Size = UDim2.new(1, -26, 1, 0),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 65,
		}, toast)
		hit.MouseButton1Click:Connect(function()
			Util.playSound("click")
			if type(cfg.OnClick) == "function" then
				safeCall(cfg.OnClick)
			end
			dismiss(false)
		end)
	end

	local sc = create("UIScale", { Scale = 0.965 }, toast)
	tween(sc, T.Glide, { Scale = 1 })
	tween(toast, T.Glide, { Position = UDim2.fromOffset(0, 0) })

	if dur > 0 then
		local elapsed = 0
		local step = 0.04
		local progTi = TweenInfo.new(step, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
		task.spawn(function()
			while not dismissed and not self._destroyed and wrap.Parent do
				local dt = task.wait(step)
				if not hovered then
					elapsed += math.max(step, tonumber(dt) or step)
					local rem = math.clamp(1 - (elapsed / dur), 0, 1)
					if self._animations then
						tween(progFill, progTi, { Size = UDim2.new(rem, 0, 1, 0) })
					else
						progFill.Size = UDim2.new(rem, 0, 1, 0)
					end
					if elapsed >= dur then
						dismiss(false)
						break
					end
				end
			end
		end)
	else
		progTrack.Visible = false
	end

	return { Instance = toast, Dismiss = dismiss }
end

function Window:GetActiveToggleCount()
	local n = 0
	for _, obj in pairs(self.Flags) do
		if (obj.Type == "Toggle" or obj.Type == "Checkbox") and obj:GetValue() == true then
			n += 1
		end
	end
	return n
end

function Window:_emitFlag(flag, val)
	if self._dockBadge then
		local n = self:GetActiveToggleCount()
		self._dockBadge.Text = n > 0 and (tostring(n) .. " ON") or "OPEN"
	end
	local list = self._flagListeners[flag]
	if list then
		for _, fn in ipairs(list) do
			safeCall(fn, val, flag)
		end
	end
end

function Window:GetFlag(flag)
	local o = self.Flags[flag]
	if o and o.GetValue then
		return o:GetValue()
	end
	return nil
end

function Window:SetFlag(flag, val, silent)
	local o = self.Flags[flag]
	if o and o.SetValue then
		o:SetValue(val, silent)
	end
end

function Window:OnFlagChanged(flag, fn)
	self._flagListeners[flag] = self._flagListeners[flag] or {}
	table.insert(self._flagListeners[flag], fn)
end

function Window:SaveConfig(includeUI)
	local out = {}
	for k, o in pairs(self.Flags) do
		if o.GetValue then
			local v = o:GetValue()
			if typeof(v) == "EnumItem" and v.EnumType == Enum.KeyCode then
				out[k] = { __enum = "KeyCode", name = v.Name }
			else
				out[k] = v
			end
		end
	end
	local saveUi = includeUI ~= nil and includeUI == true or (includeUI == nil and self._includeUIInConfig ~= false)
	if saveUi then
		out.__vh_ui = {
			theme = self.ThemeName,
			accent = self._customAccent and ("#" .. Util.colorToHex(self._customAccent)) or nil,
			themeSyncAnime = self._themeSyncAnime == true,
			font = self._fontPresetKey,
			customFont = self._customFontSpec ~= "" and self._customFontSpec or nil,
			fontWeight = self._fontWeight,
			fontSizeOffset = self._fontSizeOffset,
			scale = self._userScale,
			width = self.Size.X,
			height = self.Size.Y,
			cornerScale = self._cornerScale,
			transparency = self._glassAlpha,
			dockPosition = type(self._dockPosition) == "string" and self._dockPosition or "bottom",
			showBrandCard = self._showBrandCard == true,
			heroAutoPlay = self._heroAutoPlay == true,
			animations = self._animations == true,
			animSpeed = self._animSpeed,
			sounds = Util.isSoundEnabled(),
			confirmOnClose = self._confirmOnClose == true,
			toggleKey = (typeof(self.ToggleKey) == "EnumItem" and self.ToggleKey.Name) or nil,
		}
	end
	return HttpService:JSONEncode(out)
end

function Window:LoadConfig(json, silent)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, tostring(json or "{}"))
	if not ok or type(data) ~= "table" then
		return false
	end
	for k, v in pairs(data) do
		if k ~= "__vh_ui" then
			if type(v) == "table" and v.__enum == "KeyCode" and v.name then
				local okK, kc = pcall(function() return Enum.KeyCode[v.name] end)
				if okK and kc then
					self:SetFlag(k, kc, silent)
				end
			else
				self:SetFlag(k, v, silent)
			end
		end
	end
	local ui = data.__vh_ui
	if type(ui) == "table" and self._includeUIInConfig ~= false then
		if ui.themeSyncAnime ~= nil then
			self._themeSyncAnime = ui.themeSyncAnime == true
		end
		if type(ui.theme) == "string" and Theme.Presets[string.lower(ui.theme)] then
			self:SetTheme(ui.theme, { silent = true, accent = ui.accent, syncAnime = self._themeSyncAnime })
		elseif type(ui.accent) == "string" then
			self:SetAccent(ui.accent, true)
		end
		if type(ui.fontWeight) == "string" then
			self._fontWeight = ui.fontWeight
		end
		if ui.fontSizeOffset ~= nil then
			self._fontSizeOffset = math.clamp(tonumber(ui.fontSizeOffset) or 0, -2, 4)
		end
		if type(ui.customFont) == "string" and ui.customFont ~= "" then
			self:SetCustomFont(ui.customFont, self._fontWeight, true)
		elseif type(ui.font) == "string" then
			self:SetFont(ui.font, self._fontWeight, true)
		end
		if ui.scale ~= nil then
			self:SetScale(ui.scale)
		end
		if ui.width and ui.height then
			self:SetWindowSize(ui.width, ui.height, true)
		end
		if ui.cornerScale ~= nil then
			self:SetCornerScale(ui.cornerScale, true)
		end
		if ui.transparency ~= nil then
			self:SetTransparency(ui.transparency, true)
		end
		if type(ui.dockPosition) == "string" then
			self:SetDockPosition(ui.dockPosition)
		end
		if ui.showBrandCard ~= nil then
			self:SetShowBrandCard(ui.showBrandCard)
		end
		if ui.heroAutoPlay ~= nil then
			self._heroAutoPlay = ui.heroAutoPlay == true
		end
		if ui.animations ~= nil then
			self:SetAnimations(ui.animations)
		end
		if ui.animSpeed ~= nil then
			self:SetAnimationSpeed(ui.animSpeed)
		end
		if ui.sounds ~= nil then
			Util.setSoundEnabled(ui.sounds == true)
		end
		if ui.confirmOnClose ~= nil then
			self._confirmOnClose = ui.confirmOnClose == true
		end
		if type(ui.toggleKey) == "string" then
			local okK, kc = pcall(function() return Enum.KeyCode[ui.toggleKey] end)
			if okK and kc then
				self:SetToggleKey(kc)
			end
		end
		if self._settingsTab and self._renderSettingsTab then
			self:_renderSettingsTab(self._settingsTab, true)
		end
	end
	return true
end

function Window:ResetConfig(silent)
	for _, o in pairs(self.Flags) do
		if o.Reset then
			o:Reset(silent)
		end
	end
end

function Window:AddLoop(name, interval, cb)
	local key = tostring(name)
	if self._loops[key] then
		self._loops[key].active = false
	end
	local state = { active = true }
	self._loops[key] = state
	local dt = math.max(0.03, tonumber(interval) or 0.25)
	local function step()
		if self._destroyed or not state.active then
			return
		end
		safeCall(cb)
		task.delay(dt, step)
	end
	task.delay(dt, step)
	return function()
		state.active = false
	end
end

function Window:BindToggleLoop(toggleOrFlag, interval, cb)
	local flag = type(toggleOrFlag) == "string" and toggleOrFlag or (toggleOrFlag and toggleOrFlag._flag)
	local stopFn = nil
	local function sync(on)
		if on then
			if not stopFn then
				stopFn = self:AddLoop("toggle_" .. tostring(flag), interval, cb)
			end
		elseif stopFn then
			stopFn()
			stopFn = nil
		end
	end
	if type(toggleOrFlag) == "table" and toggleOrFlag.OnChanged then
		toggleOrFlag:OnChanged(sync)
		sync(toggleOrFlag:GetValue())
	elseif flag then
		self:OnFlagChanged(flag, sync)
		sync(self:GetFlag(flag))
	end
end

function Window:SetToggleKey(kc)
	self.ToggleKey = kc
end

function Window:IsVisible()
	return self._visible == true
end

function Window:SetVisible(visible, instant)
	if self._destroyed then
		return
	end
	visible = visible == true
	self._visible = visible
	self._visToken = (self._visToken or 0) + 1
	local token = self._visToken
	if self._visTween then
		pcall(function()
			self._visTween:Cancel()
		end)
		self._visTween = nil
	end
	if self._searchPop then
		self._searchPop.Visible = false
	end
	if self._notifPop then
		self._notifPop.Visible = false
	end
	if not visible and self._closeModalOpen then
		self:DismissCloseModal(true)
	end
	if not visible and self._chatOpen then
		self:CloseChat(true)
	end
	if visible then
		self._dragTargetPos = nil
		self._dockDragTarget = nil
		self.Container.Visible = true
		self.FloatingDock.Visible = false
		if instant or not self._animations then
			self.UIScale.Scale = self._baseScale
			self.Container.Position = self._savedPos
		else
			self.Container.Position = UDim2.new(self._savedPos.X.Scale, self._savedPos.X.Offset, self._savedPos.Y.Scale, self._savedPos.Y.Offset + 10)
			self.UIScale.Scale = self._baseScale * 0.945
			self._visTween = tween(self.UIScale, T.Pop, { Scale = self._baseScale })
			tween(self.Container, T.Silk, { Position = self._savedPos })
		end
	else
		self._dragTargetPos = nil
		local activeCount = self:GetActiveToggleCount()
		self._dockBadge.Text = activeCount > 0 and (tostring(activeCount) .. " ON") or "IDLE"
		if self._dockStatusDot then
			self._dockStatusDot.Visible = activeCount > 0
		end
		self.FloatingDock.Visible = true
		if instant or not self._animations then
			self.Container.Visible = false
		else
			self._dockScale.Scale = 0.88
			tween(self._dockScale, T.Pop, { Scale = 1 })
			local tw = tween(self.UIScale, T.Fast, { Scale = self._baseScale * 0.945 })
			self._visTween = tw
			if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
				connectOnce(tw.Completed, function()
					if self._visToken == token and not self._visible and self.Container and self.Container.Parent then
						self.Container.Visible = false
					end
				end)
			else
				self.Container.Visible = false
			end
		end
	end
	self.VisibilityChanged:Fire(visible)
end

function Window:Minimize(instant)
	self:SetVisible(false, instant)
	if not self._shownMinHint and not instant then
		self._shownMinHint = true
		local keyName = self.ToggleKey and self.ToggleKey.Name or "RightShift"
		self:Notify({
			Title = self.Title .. " Minimized",
			Content = "Click the bottom dock or press " .. keyName .. " to restore.",
			Type = "info",
			Duration = 2.6,
		})
	end
end

function Window:Restore(instant)
	self:SetVisible(true, instant)
end

function Window:RequestClose()
	if self._destroyed then
		return
	end
	if not self._confirmOnClose or not self._closeScrim then
		self:Close(true)
		return
	end
	if not self._visible then
		self:SetVisible(true, true)
	end
	if self._searchPop then
		self._searchPop.Visible = false
	end
	if self._notifPop then
		self._notifPop.Visible = false
	end
	self._closeModalOpen = true
	self._closeScrim.Visible = true
	self._closeScrim.BackgroundTransparency = 1
	self._closeModalScale.Scale = 0.88
	tween(self._closeScrim, T.Fast, { BackgroundTransparency = 0.36 })
	tween(self._closeModalScale, T.Spring, { Scale = 1 })
end

function Window:DismissCloseModal(instant)
	if not self._closeScrim then
		self._closeModalOpen = false
		return
	end
	self._closeModalOpen = false
	if instant then
		self._closeScrim.Visible = false
		self._closeScrim.BackgroundTransparency = 1
		return
	end
	tween(self._closeModalScale, T.Fast, { Scale = 0.90 })
	local tw = tween(self._closeScrim, T.Fast, { BackgroundTransparency = 1 })
	if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
		connectOnce(tw.Completed, function()
			if not self._closeModalOpen and self._closeScrim and self._closeScrim.Parent then
				self._closeScrim.Visible = false
			end
		end)
	else
		self._closeScrim.Visible = false
	end
end

function Window:Close(force)
	if self._destroyed then
		return
	end
	if force ~= true and self._confirmOnClose then
		self:RequestClose()
		return
	end
	if type(self._onClose) == "function" then
		safeCall(self._onClose, self)
	end
	if self.Container and self.Container.Visible and self.UIScale and force == true then
		self._closing = true
		if self.FloatingDock then
			self.FloatingDock.Visible = false
		end
		local tw = tween(self.UIScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = self._baseScale * 0.86 })
		if tw and tw.PlaybackState ~= Enum.PlaybackState.Completed then
			connectOnce(tw.Completed, function()
				self:Destroy()
			end)
			task.delay(0.22, function()
				if not self._destroyed then
					self:Destroy()
				end
			end)
			return
		end
	end
	self:Destroy()
end

function Window:Toggle()
	if self._visible then
		self:Minimize()
	else
		self:Restore()
	end
end

function Window:Unload()
	if type(self._onClose) == "function" and not self._closing then
		safeCall(self._onClose, self)
	end
	self:Destroy()
end

function Window:Destroy()
	if self._destroyed then
		return
	end
	self:_stopSpectate()
	for pl, conn in pairs(self._playerChattedConns) do
		pcall(function()
			conn:Disconnect()
		end)
		self._playerChattedConns[pl] = nil
	end
	for ch, conn in pairs(self._tcsChannelConns) do
		pcall(function()
			conn:Disconnect()
		end)
		self._tcsChannelConns[ch] = nil
	end
	if self._globalSocket then
		pcall(function()
			self._globalSocket:Close()
		end)
		self._globalSocket = nil
	end
	self._destroyed = true
	for _, st in pairs(self._loops) do
		st.active = false
	end
	table.clear(self._loops)
	local reg = getRegistry()
	if reg[self._uniqueId] == self then
		reg[self._uniqueId] = nil
	end
	if VanadoraHub.ActiveWindows[self._uniqueId] == self then
		VanadoraHub.ActiveWindows[self._uniqueId] = nil
	end
	self.maid:Destroy()
	self.VisibilityChanged:Destroy()
	self.PageChanged:Destroy()
	if self.Gui and self.Gui.Parent then
		self.Gui:Destroy()
	end
end

-- ============================================================================
-- VanadoraHub v1.6.0 — Header Nav, Choreography, Live Themes/Fonts/Size/Config,
-- Built-in Credits & Settings Views (Zero offscreen dimming containers)
-- ============================================================================

local DEFAULT_CREDITS = {
	BannerTitle = "VanadoraHub Team",
	BannerSubtitle = "Built with precision UI craft, smooth Luau animation choreography, and reliable automation.",
	Members = {
		{
			Name = "z-7z",
			Handle = "@z-7z",
			Role = "Lead Developer",
			Category = "developer",
			Badge = "FOUNDER",
			Status = "online",
			Avatar = 1,
			Bio = "Core architecture, animation engine, theme remapper, config manager, and release engineering.",
			CopyValue = "https://github.com/z-7z/VanadoraHub",
		},
		{
			Name = "Sora",
			Handle = "@sora.ui",
			Role = "UI / UX Designer",
			Category = "designer",
			Badge = "DESIGN LEAD",
			Status = "online",
			Avatar = 4,
			Bio = "Bento grid composition, 14 anime-paired color palettes, glass depth hierarchy, and icon curation.",
			CopyValue = "@sora.ui",
		},
		{
			Name = "Ren",
			Handle = "@ren.motion",
			Role = "Motion & Art Director",
			Category = "designer",
			Badge = "ART & MOTION",
			Status = "idle",
			Avatar = 7,
			Bio = "Easing curves, entrance cascade choreography, V-crest emblem & Cinzel wordmark styling.",
			CopyValue = "@ren.motion",
		},
		{
			Name = "Kaito",
			Handle = "@kaito.lua",
			Role = "Systems Engineer",
			Category = "developer",
			Badge = "CORE DEV",
			Status = "online",
			Avatar = 10,
			Bio = "Cross-server global chat relay, auto game detector, asset caching, and executor compatibility.",
			CopyValue = "@kaito.lua",
		},
	},
	Socials = {
		{ Platform = "Discord", Handle = "discord.gg/vanadorahub", Url = "https://discord.gg/vanadorahub", Icon = "chat", Color = "#5865F2" },
		{ Platform = "GitHub", Handle = "github.com/z-7z/VanadoraHub", Url = "https://github.com/z-7z/VanadoraHub", Icon = "code", Color = "#E4E4E7" },
		{ Platform = "YouTube", Handle = "@VanadoraHub", Url = "https://youtube.com/@VanadoraHub", Icon = "play", Color = "#EF4444" },
		{ Platform = "TikTok", Handle = "@vanadorahub", Url = "https://tiktok.com/@vanadorahub", Icon = "sparkles", Color = "#22D3EE" },
		{ Platform = "X / Twitter", Handle = "@VanadoraHub", Url = "https://x.com/VanadoraHub", Icon = "globe", Color = "#38BDF8" },
		{ Platform = "Telegram", Handle = "t.me/vanadorahub", Url = "https://t.me/vanadorahub", Icon = "rocket", Color = "#0EA5E9" },
	},
}

local QUICK_ACCENTS = {
	{ label = "Crimson", hex = "#F43F5E" },
	{ label = "Ruby", hex = "#EF4444" },
	{ label = "Coral", hex = "#E25A53" },
	{ label = "Sakura", hex = "#F472B6" },
	{ label = "Amethyst", hex = "#A855F7" },
	{ label = "Violet", hex = "#8B5CF6" },
	{ label = "Sapphire", hex = "#3B82F6" },
	{ label = "Cyan", hex = "#22D3EE" },
	{ label = "Emerald", hex = "#34D399" },
	{ label = "Sunset", hex = "#FB923C" },
	{ label = "Gold", hex = "#F5C451" },
	{ label = "Silver", hex = "#E4E4E7" },
}

function Window:_layoutTopBar(cw)
	cw = tonumber(cw) or (self.Size.X - 196)
	local rightReserve = 180
	local pillW = self._headerNavPillW or 256
	local gap = 12
	local searchMin = 108
	local searchMax = 210
	local greetMin = 112
	local greetMax = 216

	local usable = math.max(360, cw - rightReserve - pillW - gap * 2)
	local greetW = math.clamp(math.floor(usable * 0.48), greetMin, greetMax)
	local searchW = math.clamp(usable - greetW, searchMin, searchMax)
	if greetW + pillW + searchW + gap * 2 > cw - rightReserve then
		local overflow = (greetW + pillW + searchW + gap * 2) - (cw - rightReserve)
		local trimG = math.min(math.max(0, greetW - 86), math.ceil(overflow * 0.55))
		greetW -= trimG
		overflow -= trimG
		searchW = math.max(78, searchW - overflow)
	end

	if self._greetLbl then
		self._greetLbl.Position = UDim2.fromOffset(2, 0)
		self._greetLbl.Size = UDim2.fromOffset(greetW, 42)
	end
	if self._headerNavPill then
		self._headerNavPill.Position = UDim2.new(0, greetW + gap, 0.5, 0)
		self._headerNavPill.Size = UDim2.fromOffset(pillW, 34)
	end
	if self._searchPill then
		self._searchPill.Position = UDim2.new(1, -rightReserve, 0.5, 0)
		self._searchPill.Size = UDim2.fromOffset(searchW, 34)
	end
end

function Window:_nextSeq(channel)
	self._seqTokens = self._seqTokens or {}
	local n = (self._seqTokens[channel] or 0) + 1
	self._seqTokens[channel] = n
	return n
end

function Window:_staggerReveal(items, channel, stepSec, startScale)
	if not self._animations or self._destroyed or type(items) ~= "table" then
		return
	end
	local tok = self:_nextSeq(channel or "stagger")
	local gap = (stepSec or 0.028) / math.max(0.4, self._animSpeed or 1)
	local sc0 = startScale or 0.972
	for i, entry in ipairs(items) do
		local obj = entry and entry.obj
		local sc = entry and entry.scale
		if obj and obj.Parent and sc and sc.Parent then
			sc.Scale = sc0
			task.delay((i - 1) * gap, function()
				if not self._destroyed and self._seqTokens[channel or "stagger"] == tok and sc and sc.Parent then
					tween(sc, T.Cascade, { Scale = 1 })
				end
			end)
		end
	end
end

function Window:_playLaunchSequence()
	if self._destroyed or not self.Container or not self.UIScale then
		return
	end
	local tok = self:_nextSeq("launch")
	local spd = math.max(0.4, self._animSpeed or 1)
	local root = self.Container

	-- Stage 1: Shell rise & expand
	root.Position = UDim2.new(self._savedPos.X.Scale, self._savedPos.X.Offset, self._savedPos.Y.Scale, self._savedPos.Y.Offset + 16)
	self.UIScale.Scale = self._baseScale * 0.935
	tween(self.UIScale, T.Pop, { Scale = self._baseScale })
	tween(root, T.Silk, { Position = self._savedPos })

	-- Stage 2: Header elements subtle pop
	if self._headerNavPill and self._headerNavPill.Parent then
		local hSc = self._headerNavPill:FindFirstChild("_vhLaunchSc") or create("UIScale", { Name = "_vhLaunchSc", Scale = 1 }, self._headerNavPill)
		hSc.Scale = 0.94
		task.delay(0.045 / spd, function()
			if not self._destroyed and self._seqTokens["launch"] == tok and hSc.Parent then
				tween(hSc, T.Spring, { Scale = 1 })
			end
		end)
	end

	-- Stage 3: Left rail nav vertical cascade
	local railItems = {}
	for _, nb in pairs(self._navButtons) do
		if nb.btn and nb.btn.Parent then
			table.insert(railItems, nb.btn)
		end
	end
	table.sort(railItems, function(a, b)
		return a.Position.Y.Offset < b.Position.Y.Offset
	end)
	for i, btn in ipairs(railItems) do
		local bSc = btn:FindFirstChild("_vhRailSc") or create("UIScale", { Name = "_vhRailSc", Scale = 1 }, btn)
		bSc.Scale = 0.88
		task.delay((0.055 + (i - 1) * 0.022) / spd, function()
			if not self._destroyed and self._seqTokens["launch"] == tok and bSc.Parent then
				tween(bSc, T.Spring, { Scale = 1 })
			end
		end)
	end

	-- Stage 4: Active page cards cascade
	task.delay(0.08 / spd, function()
		if self._destroyed or self._seqTokens["launch"] ~= tok then
			return
		end
		local activeId = self.ActivePage and self.ActivePage.Id or "home"
		if activeId == "home" then
			self:_animateHomeEntrance()
		elseif activeId == "credits" and self._creditStaggerCards then
			self:_staggerReveal(self._creditStaggerCards, "credits_reveal", 0.026, 0.972)
		elseif activeId == "settings" and self._settingsStaggerCards then
			self:_staggerReveal(self._settingsStaggerCards, "settings_reveal", 0.024, 0.974)
		elseif self.ActivePage and self.ActivePage._sectionCards then
			self:_staggerReveal(self.ActivePage._sectionCards, "page_sec_" .. activeId, 0.028, 0.974)
		end
	end)
end

function Window:ReplayEntrance()
	local prevAnim = self._animations
	self._animations = true
	self:_playLaunchSequence()
	self._animations = prevAnim
	return self
end

function Window:SetAnimationSpeed(mult)
	self._animSpeed = Util.setTweenSpeed(math.clamp(tonumber(mult) or 1.0, 0.5, 2.5))
	return self
end

-- O(1) hex-memoized palette key lookup for instant live theme switching
local function _buildPaletteLookup(palette)
	local hexMap = {}
	local memo = {}
	for _, k in ipairs(Theme.ColorKeys) do
		local ref = palette[k]
		if typeof(ref) == "Color3" then
			local hx = Util.colorToHex(ref)
			if not hexMap[hx] then
				hexMap[hx] = k
			end
		end
	end
	return function(col)
		if typeof(col) ~= "Color3" then
			return nil
		end
		local hx = Util.colorToHex(col)
		local exact = hexMap[hx]
		if exact ~= nil then
			return exact
		end
		local cached = memo[hx]
		if cached ~= nil then
			return cached ~= false and cached or nil
		end
		local bestKey, bestDist = nil, 0.0022
		for _, k in ipairs(Theme.ColorKeys) do
			local ref = palette[k]
			if typeof(ref) == "Color3" then
				local d = Util.colorDist(col, ref)
				if d < bestDist then
					bestDist = d
					bestKey = k
				end
			end
		end
		memo[hx] = bestKey or false
		return bestKey
	end
end

function Window:_markThemeSkip(inst)
	if not self._themeSkip then
		self._themeSkip = setmetatable({}, { __mode = "k" })
	end
	if inst then
		self._themeSkip[inst] = true
	end
end

function Window:_isThemeSkipped(inst)
	if not self._themeSkip then
		return false
	end
	local cur = inst
	while cur and cur ~= self.Gui do
		if self._themeSkip[cur] then
			return true
		end
		local okP, par = pcall(function() return cur.Parent end)
		cur = okP and par or nil
	end
	return false
end

function Window:_captureThemeBindings(refPalette)
	if not self.Gui then
		return
	end
	local pal = refPalette or self.Colors
	local lookup = _buildPaletteLookup(pal)
	for _, inst in ipairs(self.Gui:GetDescendants()) do
		if self._themeBind[inst] == nil then
			if self:_isThemeSkipped(inst) then
				self._themeBind[inst] = false
			else
				local rec = nil
				local function put(prop, val)
					if not rec then rec = {} end
					rec[prop] = val
				end
				if inst:IsA("GuiObject") then
					if inst.BackgroundTransparency < 1 then
						local k = lookup(inst.BackgroundColor3)
						if k then put("BackgroundColor3", k) end
					end
					if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
						local k = lookup(inst.TextColor3)
						if k then put("TextColor3", k) end
						if inst:IsA("TextBox") then
							local pk = lookup(inst.PlaceholderColor3)
							if pk then put("PlaceholderColor3", pk) end
						end
					elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
						local ic = inst.ImageColor3
						if ic.R < 0.999 or ic.G < 0.999 or ic.B < 0.999 then
							local k = lookup(ic)
							if k then put("ImageColor3", k) end
						end
					elseif inst:IsA("ScrollingFrame") then
						local k = lookup(inst.ScrollBarImageColor3)
						if k then put("ScrollBarImageColor3", k) end
					end
				elseif inst:IsA("UIStroke") then
					local k = lookup(inst.Color)
					if k then put("Color", k) end
				elseif inst:IsA("UIGradient") then
					local kps = inst.Color and inst.Color.Keypoints
					if type(kps) == "table" then
						local mapped = {}
						local anyKp = false
						for i, kp in ipairs(kps) do
							local k = lookup(kp.Value)
							if k then
								mapped[i] = { t = kp.Time, key = k }
								anyKp = true
							else
								mapped[i] = { t = kp.Time, col = kp.Value }
							end
						end
						if anyKp then put("Gradient", mapped) end
					end
				end
				self._themeBind[inst] = rec or false
			end
		end
	end
end

function Window:_applyPaletteToTree(newPal, animate)
	if not self.Gui then
		return
	end
	local useTween = animate and self._animations
	local twInfo = useTween and T.ThemeShift or nil
	for _, inst in ipairs(self.Gui:GetDescendants()) do
		local rec = self._themeBind[inst]
		if type(rec) == "table" then
			if rec.Gradient and inst:IsA("UIGradient") then
				local kps = {}
				for i, entry in ipairs(rec.Gradient) do
					local c = entry.key and newPal[entry.key] or entry.col or newPal.white
					kps[i] = ColorSequenceKeypoint.new(entry.t, c)
				end
				pcall(function()
					inst.Color = ColorSequence.new(kps)
				end)
			else
				local goal = nil
				for prop, key in pairs(rec) do
					if prop ~= "Gradient" and newPal[key] ~= nil then
						if not goal then goal = {} end
						goal[prop] = newPal[key]
					end
				end
				if goal then
					if twInfo then
						tween(inst, twInfo, goal)
					else
						for p, v in pairs(goal) do
							pcall(function() inst[p] = v end)
						end
					end
				end
			end
		end
	end
	-- Re-sync rich-text greeting
	self:SetGreeting(self.GreetingPrefix, self.UserName)
	-- The theme-switch border shimmer is gone with the border itself.
end

function Window:GetThemes()
	return Theme.List()
end

function Window:SetTheme(nameOrTable, opts)
	opts = type(opts) == "table" and opts or {}
	local oldPal = self.Colors
	self:_captureThemeBindings(oldPal)

	local nextKey = self.ThemeName
	if type(nameOrTable) == "string" then
		local low = string.lower(nameOrTable)
		if Theme.Presets[low] then
			nextKey = low
		end
	end
	self.ThemeName = nextKey
	if opts.accent ~= nil then
		self._customAccent = Util.parseHexColor(opts.accent)
	elseif opts.keepAccent ~= true then
		self._customAccent = nil
	end

	local nextPal = Theme.Resolve(type(nameOrTable) == "table" and nameOrTable or nextKey, self._customAccent)
	self.Colors = nextPal
	self:_applyPaletteToTree(nextPal, opts.instant ~= true)

	local doSync = opts.syncAnime ~= nil and opts.syncAnime == true or (opts.syncAnime == nil and self._themeSyncAnime == true)
	if doSync and type(nameOrTable) == "string" then
		local tc = AnimeArt.ForTheme(nextKey)
		if tc then
			if tc.brand and self._brandCard then
				self._brandCard.Character = tc.brand
				self._brandCard.Image = self._brandCard.Image or HUB_OVERVIEW_IMAGE_URL
				self._brandPinned = true
				if self._cardsArea and self._showBrandCard then
					self:_renderBrandCard()
				end
			end
			if type(tc.heroes) == "table" and #tc.heroes > 0 and type(self._heroSlides) == "table" then
				for i, sl in ipairs(self._heroSlides) do
					sl.Character = tc.heroes[((i - 1) % #tc.heroes) + 1]
					sl.Image = nil
					sl._pinnedChar = true
				end
				if self._heroContent and self._heroArtSlot then
					self:_renderHeroSlide(self._heroIndex or 1)
				end
			end
		end
	end

	if self._creditsBody and self._renderCreditsContent then
		self:_renderCreditsContent(true)
	end
	if self._settingsBody and self._renderSettingsTab then
		self:_renderSettingsTab(self._settingsTab or "themes", true)
	end
	if self.ActivePage then
		-- Re-tint active header pill & rail icons without full page shift
		for hid, hb in pairs(self._headerNavBtns or {}) do
			local on = (hid == self.ActivePage.Id)
			hb.lbl.TextColor3 = on and nextPal.white or nextPal.textMuted
			if hb.icon and hb.icon.setColor then
				hb.icon.setColor(on and nextPal.white or nextPal.textMuted)
			end
		end
		for pid, nb in pairs(self._navButtons or {}) do
			local on = (pid == self.ActivePage.Id)
			if nb.icon and nb.icon.setColor then
				nb.icon.setColor(on and nextPal.coral or nextPal.white)
			end
		end
	end
	if not opts.silent then
		local meta = Theme.GetMeta(nextKey)
		self:Notify({
			Title = "Theme: " .. meta.name,
			Content = doSync and (meta.palette .. " · " .. meta.characterName) or meta.palette,
			Type = "success",
			Duration = 2.2,
		})
	end
	return self
end

function Window:SetAccent(colorOrHex, silent)
	local oldPal = self.Colors
	self:_captureThemeBindings(oldPal)
	if colorOrHex == nil or colorOrHex == "" then
		self._customAccent = nil
	else
		local parsed = Util.parseHexColor(colorOrHex)
		if not parsed then
			if not silent then
				self:Notify({ Title = "Invalid Hex", Content = "Use a valid hex color like #F43F5E.", Type = "warn", Duration = 2.4 })
			end
			return false
		end
		self._customAccent = parsed
	end
	local nextPal = Theme.Resolve(self.ThemeName, self._customAccent)
	self.Colors = nextPal
	self:_applyPaletteToTree(nextPal, true)
	if self._settingsBody and self._settingsTab == "themes" then
		self:_renderSettingsTab("themes", true)
	end
	if not silent then
		self:Notify({
			Title = self._customAccent and "Accent Updated" or "Accent Reset",
			Content = self._customAccent and ("#" .. string.upper(Util.colorToHex(self._customAccent))) or ("Restored " .. Theme.GetMeta(self.ThemeName).name .. " accent."),
			Type = "info",
			Duration = 2.0,
		})
	end
	return true
end

function Window:SetThemeSyncAnime(enabled)
	self._themeSyncAnime = enabled == true
	return self
end

-- Dynamic style application helpers (Font, Size offset, Corner radius, Glass transparency)
function Window:_applyFontToObj(inst)
	if not inst or not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then
		return
	end
	if self._fontSkip and self._fontSkip[inst] then
		return
	end
	if self._baseTextSizes[inst] == nil then
		self._baseTextSizes[inst] = inst.TextSize
	end
	local baseSz = self._baseTextSizes[inst]
	if baseSz and self._fontSizeOffset ~= 0 then
		pcall(function()
			inst.TextSize = math.clamp(baseSz + self._fontSizeOffset, 7, 42)
		end)
	elseif baseSz then
		pcall(function()
			inst.TextSize = baseSz
		end)
	end
	if self._activeFontFace ~= nil then
		local ok = pcall(function()
			inst.FontFace = self._activeFontFace
		end)
		if not ok and self._activeFontEnum ~= nil then
			pcall(function() inst.Font = self._activeFontEnum end)
		end
	elseif self._activeFontEnum ~= nil then
		pcall(function()
			inst.Font = self._activeFontEnum
		end)
	end
end

function Window:_applyCornerToObj(inst)
	if not inst or not inst:IsA("UICorner") then
		return
	end
	if self._baseCornerRad[inst] == nil then
		self._baseCornerRad[inst] = inst.CornerRadius.Offset
	end
	local base = self._baseCornerRad[inst]
	if base and base > 0 and base < 80 then
		pcall(function()
			inst.CornerRadius = UDim.new(0, math.max(0, math.floor(base * self._cornerScale + 0.5)))
		end)
	end
end

function Window:_applyGlassToObj(inst)
	if not inst or not inst:IsA("Frame") then
		return
	end
	local nm = inst.Name
	if nm == "Shell" or nm == "LeftRail" or nm == "FriendsRail" or nm == "CommunityRail" or nm:sub(1, 8) == "Section_" or nm == "LastLoadedCard" or nm == "VanadoraBrandCard" then
		if self._baseBgTrans[inst] == nil then
			self._baseBgTrans[inst] = inst.BackgroundTransparency
		end
		local base = self._baseBgTrans[inst]
		local mult = nm == "Shell" and 1.0 or 0.72
		pcall(function()
			inst.BackgroundTransparency = math.clamp(base + self._glassAlpha * mult, 0, 0.55)
		end)
	end
end

function Window:_initDynamicStyleBinder()
	if not self.Gui then
		return
	end
	self.maid:Give(self.Gui.DescendantAdded:Connect(function(inst)
		if self._destroyed or not inst then
			return
		end
		if self._activeFontFace ~= nil or self._activeFontEnum ~= nil or self._fontSizeOffset ~= 0 then
			self:_applyFontToObj(inst)
		end
		if math.abs((self._cornerScale or 1) - 1) > 0.005 then
			self:_applyCornerToObj(inst)
		end
		if (self._glassAlpha or 0) > 0.005 then
			self:_applyGlassToObj(inst)
		end
	end))
end

function Window:_refreshAllFonts()
	if not self.Gui then
		return
	end
	for _, inst in ipairs(self.Gui:GetDescendants()) do
		self:_applyFontToObj(inst)
	end
end

function Window:SetFont(presetKey, weight, silent)
	local k = string.lower(tostring(presetKey or "gotham"))
	local picked = nil
	for _, fp in ipairs(Theme.FontPresets) do
		if fp.key == k or string.lower(fp.name) == k then
			picked = fp
			break
		end
	end
	if not picked then
		picked = Theme.FontPresets[1]
	end
	self._fontPresetKey = picked.key
	self._customFontSpec = ""
	if type(weight) == "string" and weight ~= "" then
		self._fontWeight = weight
	end
	self._activeFontFace = Util.makeFontFace(picked.family, self._fontWeight)
	self._activeFontEnum = picked.enum
	self:_refreshAllFonts()
	if self._settingsBody and self._settingsTab == "font" then
		self:_renderSettingsTab("font", true)
	end
	if not silent then
		self:Notify({ Title = "Font Updated", Content = picked.name .. " (" .. self._fontWeight .. ")", Type = "success", Duration = 2.0 })
	end
	return true
end

function Window:SetCustomFont(spec, weight, silent)
	local raw = tostring(spec or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if raw == "" then
		return self:SetFont("gotham", weight or "Regular", silent)
	end
	if type(weight) == "string" and weight ~= "" then
		self._fontWeight = weight
	end
	local res, err = Util.resolveCustomFont(raw, self._fontWeight)
	if not res then
		if not silent then
			self:Notify({ Title = "Custom Font Error", Content = tostring(err or "Unsupported font format"), Type = "error", Duration = 3.0 })
		end
		return false, err
	end
	self._customFontSpec = raw
	self._fontPresetKey = "custom"
	if res.kind == "face" then
		self._activeFontFace = res.face
		self._activeFontEnum = nil
	else
		self._activeFontFace = nil
		self._activeFontEnum = res.enum
	end
	self:_refreshAllFonts()
	if self._settingsBody and self._settingsTab == "font" then
		self:_renderSettingsTab("font", true)
	end
	if not silent then
		self:Notify({ Title = "Custom Font Applied", Content = tostring(res.label or raw), Type = "success", Duration = 2.4 })
	end
	return true
end

function Window:SetFontWeight(weight, silent)
	self._fontWeight = tostring(weight or "Regular")
	if self._customFontSpec ~= "" then
		return self:SetCustomFont(self._customFontSpec, self._fontWeight, silent)
	end
	return self:SetFont(self._fontPresetKey or "gotham", self._fontWeight, silent)
end

function Window:SetFontSizeOffset(px)
	self._fontSizeOffset = math.clamp(math.floor((tonumber(px) or 0) + 0.5), -2, 4)
	self:_refreshAllFonts()
	return self
end

function Window:SetScale(scale)
	self._userScale = math.clamp(tonumber(scale) or 1, 0.70, 1.35)
	if self._updateScale then
		self._updateScale()
	end
	return self
end

function Window:SetWindowSize(w, h, instant)
	local nw = math.clamp(math.floor(tonumber(w) or self.Size.X), 860, 1360)
	local nh = math.clamp(math.floor(tonumber(h) or self.Size.Y), 540, 820)
	self.Size = Vector2.new(nw, nh)
	local cw = nw - 196
	local ch = nh - 86
	local rx = nw - 18 - 64
	local topH = math.floor((nh - 52) * 0.655)
	local botY = 18 + topH + 14
	local botH = nh - botY - 18

	local anim = (instant ~= true) and self._animations
	local function setProp(obj, goal)
		if not obj or not obj.Parent then return end
		if anim then
			tween(obj, T.Smooth, goal)
		else
			for k, v in pairs(goal) do obj[k] = v end
		end
	end

	setProp(self.Container, { Size = UDim2.fromOffset(nw, nh) })
	setProp(self._leftRail, { Size = UDim2.fromOffset(64, nh - 36) })
	setProp(self._friendsRail, { Position = UDim2.fromOffset(rx, 18), Size = UDim2.fromOffset(64, topH) })
	setProp(self._communityRail, { Position = UDim2.fromOffset(rx, botY), Size = UDim2.fromOffset(64, botH) })
	setProp(self._dragBar, { Size = UDim2.fromOffset(cw, 42) })
	setProp(self.PageHost, { Size = UDim2.fromOffset(cw, ch) })
	self:_layoutTopBar(cw)
	if self._updateScale then
		self._updateScale()
	end
	return self
end

function Window:SetCornerScale(mult, silent)
	self._cornerScale = math.clamp(tonumber(mult) or 1.0, 0.4, 1.45)
	if self.Gui then
		for _, inst in ipairs(self.Gui:GetDescendants()) do
			self:_applyCornerToObj(inst)
		end
	end
	if not silent then
		self:Notify({ Title = "Corner Roundness", Content = string.format("%.2fx radius", self._cornerScale), Type = "info", Duration = 1.6 })
	end
	return self
end

function Window:SetTransparency(alpha, silent)
	self._glassAlpha = math.clamp(tonumber(alpha) or 0, 0, 0.35)
	if self.Gui then
		for _, inst in ipairs(self.Gui:GetDescendants()) do
			self:_applyGlassToObj(inst)
		end
	end
	if not silent then
		self:Notify({ Title = "Glass Transparency", Content = string.format("%d%%", math.floor(self._glassAlpha * 100 + 0.5)), Type = "info", Duration = 1.6 })
	end
	return self
end

function Window:SetDockPosition(pos)
	self._dockPosition = pos or "bottom"
	if not self.FloatingDock or not self.FloatingDock.Parent then
		return self
	end
	local anchor, tgt = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -22)
	if typeof(pos) == "UDim2" then
		anchor, tgt = Vector2.new(0.5, 0.5), pos
	elseif pos == "top" then
		anchor, tgt = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 56)
	elseif pos == "bottom-left" then
		anchor, tgt = Vector2.new(0, 1), UDim2.new(0, 22, 1, -22)
	elseif pos == "bottom-right" then
		anchor, tgt = Vector2.new(1, 1), UDim2.new(1, -22, 1, -22)
	end
	self.FloatingDock.AnchorPoint = anchor
	self.FloatingDock.Position = tgt
	return self
end

function Window:SetShowBrandCard(show)
	local on = show == true
	self._showBrandCard = on
	if self._brandSectionLbl then self._brandSectionLbl.Visible = on end
	if self._shuffleHdrBtn then self._shuffleHdrBtn.Visible = on end
	if self._cardsArea then
		self._cardsArea.Visible = on
		if on and #self._cardsArea:GetChildren() == 0 then
			self:_renderBrandCard()
		end
	end
	local hdrY = on and 454 or 228
	local cardY = on and 480 or 256
	if self._lastHdrLbl then
		tween(self._lastHdrLbl, self._animations and T.Smooth or nil, { Position = UDim2.fromOffset(2, hdrY) })
	end
	if self._copyIdBtn then
		tween(self._copyIdBtn, self._animations and T.Smooth or nil, { Position = UDim2.fromOffset(544, hdrY + 1) })
	end
	if self._lastCardFrame then
		tween(self._lastCardFrame, self._animations and T.Smooth or nil, { Position = UDim2.fromOffset(0, cardY) })
	end
	return self
end

function Window:SetIconPack(packName)
	self._iconPack = tostring(packName or "solar")
	Icons.SetPack(self._iconPack)
	return self
end

-- Named Config Profiles (Executor FS with automatic session-memory fallback)
function Window:_cfgPath(name)
	local clean = Util.sanitizeFileName(name)
	if clean == "" then
		return nil, ""
	end
	local dir = tostring(self._configFolder or "VanadoraHub/configs"):gsub("/+$", "")
	return dir .. "/" .. clean .. ".json", clean
end

function Window:ListConfigs()
	return Util.fsList(self._configFolder or "VanadoraHub/configs", ".json")
end

function Window:SaveNamedConfig(name, silent)
	local path, clean = self:_cfgPath(name)
	if not path then
		if not silent then
			self:Notify({ Title = "Config", Content = "Enter a valid profile name.", Type = "warn", Duration = 2.0 })
		end
		return false
	end
	local payload = self:SaveConfig(self._includeUIInConfig)
	local ok, mode = Util.fsWrite(path, payload)
	if ok and self._settingsBody and self._settingsTab == "config" then
		self:_renderSettingsTab("config", true)
	end
	if not silent then
		self:Notify({
			Title = "Config Saved",
			Content = clean .. (mode == "memory" and " (session memory)" or ".json"),
			Type = "success",
			Duration = 2.2,
		})
	end
	return ok, clean
end

function Window:LoadNamedConfig(name, silent)
	local path, clean = self:_cfgPath(name)
	if not path then
		return false
	end
	local raw = Util.fsRead(path)
	if not raw or raw == "" then
		if not silent then
			self:Notify({ Title = "Config Missing", Content = "Could not find profile: " .. clean, Type = "error", Duration = 2.2 })
		end
		return false
	end
	local ok = self:LoadConfig(raw, silent)
	if ok and not silent then
		self:Notify({ Title = "Config Loaded", Content = "Applied profile: " .. clean, Type = "success", Duration = 2.2 })
	end
	return ok
end

function Window:DeleteNamedConfig(name, silent)
	local path, clean = self:_cfgPath(name)
	if not path then
		return false
	end
	local ok = Util.fsDelete(path)
	if self:GetAutoLoadConfig() == clean then
		self:SetAutoLoadConfig("")
	end
	if self._settingsBody and self._settingsTab == "config" then
		self:_renderSettingsTab("config", true)
	end
	if not silent then
		self:Notify({ Title = "Config Deleted", Content = clean, Type = "info", Duration = 2.0 })
	end
	return ok
end

function Window:SetAutoLoadConfig(name)
	local dir = tostring(self._configFolder or "VanadoraHub/configs"):gsub("/+$", "")
	local p = dir .. "/_autoload.txt"
	local clean = Util.sanitizeFileName(name)
	if clean == "" then
		Util.fsDelete(p)
	else
		Util.fsWrite(p, clean)
	end
	if self._settingsBody and self._settingsTab == "config" then
		self:_renderSettingsTab("config", true)
	end
	return clean
end

function Window:GetAutoLoadConfig()
	local dir = tostring(self._configFolder or "VanadoraHub/configs"):gsub("/+$", "")
	local raw = Util.fsRead(dir .. "/_autoload.txt")
	if type(raw) ~= "string" then
		return nil
	end
	local clean = raw:gsub("^%s+", ""):gsub("%s+$", "")
	return clean ~= "" and clean or nil
end

-- ============================================================================
-- Header View: Credits (Team Designers & Developers + Social / Contact Grid)
-- ============================================================================

function Window:_getCreditsData()
	local src = type(self._creditsConfig) == "table" and self._creditsConfig or {}
	return {
		BannerTitle = tostring(src.BannerTitle or DEFAULT_CREDITS.BannerTitle),
		BannerSubtitle = tostring(src.BannerSubtitle or DEFAULT_CREDITS.BannerSubtitle),
		Members = type(src.Members) == "table" and #src.Members > 0 and src.Members or DEFAULT_CREDITS.Members,
		Socials = type(src.Socials) == "table" and #src.Socials > 0 and src.Socials or DEFAULT_CREDITS.Socials,
	}
end

function Window:_buildCreditsPage()
	local C = self.Colors
	local frame = create("Frame", {
		Name = "Page_credits",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 5,
	}, self.PageHost)

	local scroller = create("ScrollingFrame", {
		Name = "CreditsScroller",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.coral,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 5,
	}, frame)
	Util.padding(scroller, 2, 6, 4, 14)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, scroller)

	self._creditsFrame = frame
	self._creditsBody = scroller
	self._creditStaggerCards = {}

	local pageObj = setmetatable({
		Id = "credits",
		Title = "Credits",
		Frame = frame,
		Scroller = scroller,
		Window = self,
	}, Page)
	self._pagesById["credits"] = pageObj
	self:_registerSearch("Header", "Credits", "Developers, Designers & Socials", pageObj)
	self:_renderCreditsContent(true)
end

function Window:_renderCreditsContent(skipAnim)
	if not self._creditsBody then
		return
	end
	local C = self.Colors
	for _, ch in ipairs(self._creditsBody:GetChildren()) do
		if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then
			ch:Destroy()
		end
	end
	self._creditStaggerCards = {}

	local data = self:_getCreditsData()
	local devCount, desCount = 0, 0
	for _, m in ipairs(data.Members) do
		local cat = string.lower(tostring(m.Category or m.Role or ""))
		if cat:find("design") or cat:find("art") or cat:find("ui") then
			desCount += 1
		else
			devCount += 1
		end
	end

	-- Hero Team Banner
	local hero = create("Frame", {
		Name = "CreditsHeroBanner",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 108),
		BackgroundColor3 = C.white,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, self._creditsBody)
	corner(hero, 22)
	gradient(hero, 125, {
		ColorSequenceKeypoint.new(0, C.cardTop:Lerp(C.coral, 0.20)),
		ColorSequenceKeypoint.new(0.55, C.cardTop),
		ColorSequenceKeypoint.new(1, C.statBot:Lerp(C.violet, 0.16)),
	})
	-- Borderless credits hero.

	local heroSc = create("UIScale", { Scale = 1 }, hero)
	table.insert(self._creditStaggerCards, { obj = hero, scale = heroSc })

	Util.addFeatheredGlow(hero, "CredGlowA", UDim2.fromScale(0.14, 0.5), 140, 120, C.coral, 4, 0.97, 0.78, 6)
	Util.addFeatheredGlow(hero, "CredGlowB", UDim2.fromScale(0.86, 0.45), 130, 110, C.violet, 4, 0.97, 0.80, 6)

	local crestWrap = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 20, 0.5, 0),
		Size = UDim2.fromOffset(58, 58),
		BackgroundColor3 = C.cardInner,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, hero)
	corner(crestWrap, 18)
	stroke(crestWrap, C.coral, 1, 0.45)
	mountBrandLogo(crestWrap, 42, 8, self.LogoUrl, self.Logo or "vanadora", 24, C.cream)

	label({
		Position = UDim2.fromOffset(92, 20),
		Size = UDim2.new(0.58, -92, 0, 24),
		Text = data.BannerTitle,
		TextSize = 19,
		Font = F.Black,
		TextColor3 = C.white,
		ZIndex = 8,
	}, hero)
	label({
		Position = UDim2.fromOffset(92, 46),
		Size = UDim2.new(0.58, -92, 0, 38),
		Text = data.BannerSubtitle,
		TextSize = 11,
		Font = F.Regular,
		TextColor3 = C.textSoft,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 8,
	}, hero)

	local statPills = {
		{ val = tostring(devCount), lbl = "Developers", col = C.coral },
		{ val = tostring(desCount), lbl = "Designers", col = C.violet },
		{ val = tostring(#data.Socials), lbl = "Socials", col = C.cream },
	}
	local statRow = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -18, 0.5, 0),
		Size = UDim2.fromOffset(252, 58),
		BackgroundTransparency = 1,
		ZIndex = 8,
	}, hero)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, statRow)
	for i, sp in ipairs(statPills) do
		local box = create("Frame", {
			LayoutOrder = i,
			Size = UDim2.fromOffset(78, 56),
			BackgroundColor3 = C.cardInner,
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, statRow)
		corner(box, 14)
		-- Borderless credit subtitle box.

		label({
			Position = UDim2.fromOffset(0, 8),
			Size = UDim2.new(1, 0, 0, 22),
			Text = sp.val,
			TextSize = 17,
			Font = F.Black,
			TextColor3 = sp.col,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 9,
		}, box)
		label({
			Position = UDim2.fromOffset(0, 32),
			Size = UDim2.new(1, 0, 0, 14),
			Text = sp.lbl,
			TextSize = 9.5,
			Font = F.Medium,
			TextColor3 = C.textMuted,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 9,
		}, box)
	end

	-- Filter Bar Header
	local fBar = create("Frame", {
		Name = "CreditsFilterBar",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, self._creditsBody)
	label({
		Position = UDim2.fromOffset(2, 0),
		Size = UDim2.fromOffset(240, 32),
		Text = "Core Team & Contributors",
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.white,
		ZIndex = 7,
	}, fBar)

	local fHolder = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(254, 30),
		BackgroundColor3 = C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, fBar)
	corner(fHolder, 999)
	stroke(fHolder, C.borderSoft, 1, 0.45)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, fHolder)
	for i, flt in ipairs({
		{ id = "all", label = "All (" .. #data.Members .. ")", w = 64 },
		{ id = "developer", label = "Developers", w = 92 },
		{ id = "designer", label = "Designers", w = 86 },
	}) do
		local active = (self._creditsFilter == flt.id)
		local fb = create("TextButton", {
			Name = "CreditFilter_" .. flt.id,
			LayoutOrder = i,
			Size = UDim2.fromOffset(flt.w, 24),
			BackgroundColor3 = active and C.coral or C.cardInner,
			BackgroundTransparency = active and 0 or 1,
			AutoButtonColor = false,
			Text = flt.label,
			TextSize = 10.5,
			Font = F.Bold,
			TextColor3 = active and C.white or C.textMuted,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, fHolder)
		corner(fb, 999)
		fb.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self._creditsFilter = flt.id
			self:_renderCreditsContent(false)
		end)
	end

	-- 2-Column Team Bento Cards
	local gridWrap = create("Frame", {
		Name = "CreditsTeamGrid",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, self._creditsBody)
	create("UIGridLayout", {
		CellSize = UDim2.new(0.5, -6, 0, 118),
		CellPadding = UDim2.fromOffset(12, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, gridWrap)

	local shownIdx = 0
	for i, m in ipairs(data.Members) do
		local catStr = string.lower(tostring(m.Category or m.Role or ""))
		local isDes = catStr:find("design") or catStr:find("art") or catStr:find("ui")
		local match = (self._creditsFilter == "all")
			or (self._creditsFilter == "designer" and isDes)
			or (self._creditsFilter == "developer" and not isDes)
		if match then
			shownIdx += 1
			local tone = isDes and C.violet or C.coral
			local card = create("Frame", {
				Name = "CreditMember_" .. tostring(i),
				LayoutOrder = shownIdx,
				BackgroundColor3 = C.white,
				BorderSizePixel = 0,
				ZIndex = 6,
			}, gridWrap)
			corner(card, 18)
			gradient(card, 125, {
				ColorSequenceKeypoint.new(0, C.cardTop),
				ColorSequenceKeypoint.new(1, C.cardBot),
			})
			-- Borderless credit member card.
			local cStroke = nil
			local cSc = create("UIScale", { Scale = 1 }, card)
			table.insert(self._creditStaggerCards, { obj = card, scale = cSc })

			local avFrame = create("Frame", {
				Position = UDim2.fromOffset(14, 16),
				Size = UDim2.fromOffset(48, 48),
				BackgroundColor3 = C.cardInner,
				BorderSizePixel = 0,
				ZIndex = 7,
			}, card)
			corner(avFrame, 999)
			stroke(avFrame, tone, 1.5, 0.25)
			if m.UserId and tonumber(m.UserId) then
				makeHeadshotAvatar(avFrame, tonumber(m.UserId), 46, 8, i, m.AvatarUrl)
			elseif type(m.AvatarUrl) == "string" and m.AvatarUrl ~= "" then
				AnimeArt.Avatar(avFrame, i, 46, 8, m.AvatarUrl)
			else
				AnimeArt.Avatar(avFrame, tonumber(m.Avatar) or i, 46, 8)
			end
			local statusCol = (m.Status == "idle" and C.amber) or (m.Status == "offline" and C.textDim) or C.green
			local sDot = create("Frame", {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, 1, 1, 1),
				Size = UDim2.fromOffset(11, 11),
				BackgroundColor3 = statusCol,
				BorderSizePixel = 0,
				ZIndex = 10,
			}, avFrame)
			corner(sDot, 999)
			stroke(sDot, C.cardBot, 2, 0)

			label({
				Position = UDim2.fromOffset(74, 14),
				Size = UDim2.new(1, -162, 0, 20),
				Text = tostring(m.Name or "Member"),
				TextSize = 14,
				Font = F.Bold,
				TextColor3 = C.white,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 7,
			}, card)
			label({
				Position = UDim2.fromOffset(74, 33),
				Size = UDim2.new(1, -162, 0, 14),
				Text = tostring(m.Role or "Contributor") .. (m.Handle and ("  ·  " .. tostring(m.Handle)) or ""),
				TextSize = 10.2,
				Font = F.Medium,
				TextColor3 = C.textMuted,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 7,
			}, card)

			local badgeTxt = tostring(m.Badge or (isDes and "DESIGNER" or "DEVELOPER"))
			local bw = math.clamp(#badgeTxt * 5.8 + 18, 58, 94)
			local badge = create("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -12, 0, 15),
				Size = UDim2.fromOffset(bw, 20),
				BackgroundColor3 = tone:Lerp(C.cardInner, 0.72),
				BorderSizePixel = 0,
				ZIndex = 7,
			}, card)
			corner(badge, 999)
			stroke(badge, tone, 1, 0.48)
			label({
				Size = UDim2.fromScale(1, 1),
				Text = badgeTxt,
				TextSize = 8.6,
				Font = F.Bold,
				TextColor3 = tone:Lerp(C.white, 0.35),
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 8,
			}, badge)

			label({
				Position = UDim2.fromOffset(14, 72),
				Size = UDim2.new(1, -92, 0, 34),
				Text = tostring(m.Bio or ""),
				TextSize = 10.2,
				Font = F.Regular,
				TextColor3 = C.textSoft,
				TextWrapped = true,
				TextYAlignment = Enum.TextYAlignment.Top,
				ZIndex = 7,
			}, card)

			local copyBtn = create("TextButton", {
				Name = "CopyBtn",
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -12, 1, -12),
				Size = UDim2.fromOffset(66, 26),
				BackgroundColor3 = C.searchBg,
				AutoButtonColor = false,
				Text = "Copy",
				TextSize = 10,
				Font = F.Bold,
				TextColor3 = C.cream,
				BorderSizePixel = 0,
				ZIndex = 8,
			}, card)
			corner(copyBtn, 999)
			local cpSt = stroke(copyBtn, C.border, 1, 0.45)
			copyBtn.MouseEnter:Connect(function()
				Util.playSound("hover")
				tween(copyBtn, T.Fast, { BackgroundColor3 = C.cardHover })
				tween(cpSt, T.Fast, { Color = tone, Transparency = 0.15 })
				-- stroke removed: tween(cStroke, T.Fast, { Color = tone, Transparency = 0.25 })
			end)
			copyBtn.MouseLeave:Connect(function()
				tween(copyBtn, T.Fast, { BackgroundColor3 = C.searchBg })
				tween(cpSt, T.Fast, { Color = C.border, Transparency = 0.45 })
				-- stroke removed: tween(cStroke, T.Fast, { Color = C.borderSoft, Transparency = 0.30 })
			end)
			copyBtn.MouseButton1Click:Connect(function()
				Util.playSound("click")
				local val = tostring(m.CopyValue or m.Handle or m.Name or "")
				Util.copyToClipboard(val)
				self:Notify({ Title = "Copied", Content = tostring(m.Name) .. ": " .. val, Type = "success", Duration = 2.0 })
			end)
		end
	end

	-- Social & Contact Section
	label({
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 24),
		Text = "Social & Contact Accounts",
		TextSize = 14,
		Font = F.Bold,
		TextColor3 = C.white,
		ZIndex = 7,
	}, self._creditsBody)

	local socGrid = create("Frame", {
		Name = "CreditsSocialGrid",
		LayoutOrder = 5,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, self._creditsBody)
	create("UIGridLayout", {
		CellSize = UDim2.new(0.3333, -8, 0, 62),
		CellPadding = UDim2.fromOffset(12, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, socGrid)

	for i, s in ipairs(data.Socials) do
		local brandCol = Util.parseHexColor(s.Color) or C.coral
		local sBtn = create("TextButton", {
			Name = "SocialCard_" .. tostring(i),
			LayoutOrder = i,
			BackgroundColor3 = C.cardTop,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 6,
			}, socGrid)
			corner(sBtn, 16)
			local sSc = create("UIScale", { Scale = 1 }, sBtn)
		table.insert(self._creditStaggerCards, { obj = sBtn, scale = sSc })

		local icBox = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(36, 36),
			BackgroundColor3 = brandCol:Lerp(C.cardInner, 0.72),
			BorderSizePixel = 0,
			ZIndex = 7,
		}, sBtn)
		self:_markThemeSkip(icBox)
		corner(icBox, 12)
		stroke(icBox, brandCol, 1, 0.45)
		Icons.create(icBox, s.Icon or "globe", 16, brandCol, UDim2.fromScale(0.5, 0.5), 8)

		label({
			Position = UDim2.fromOffset(58, 12),
			Size = UDim2.new(1, -86, 0, 18),
			Text = tostring(s.Platform or "Link"),
			TextSize = 12,
			Font = F.Bold,
			TextColor3 = C.white,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
		}, sBtn)
		label({
			Position = UDim2.fromOffset(58, 31),
			Size = UDim2.new(1, -86, 0, 15),
			Text = tostring(s.Handle or s.Url or ""),
			TextSize = 9.8,
			Font = F.Regular,
			TextColor3 = C.textMuted,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
		}, sBtn)
		Icons.create(sBtn, "copy", 12, C.textDim, UDim2.new(1, -18, 0.5, 0), 7)

		sBtn.MouseEnter:Connect(function()
			Util.playSound("hover")
			tween(sBtn, T.Fast, { BackgroundColor3 = C.cardHover })
			tween(sSt, T.Fast, { Color = brandCol, Transparency = 0.22 })
			tween(sSc, T.Fast, { Scale = 1.02 })
		end)
		sBtn.MouseLeave:Connect(function()
			tween(sBtn, T.Fast, { BackgroundColor3 = C.cardTop })
			tween(sSt, T.Fast, { Color = C.borderSoft, Transparency = 0.35 })
			tween(sSc, T.Fast, { Scale = 1 })
		end)
		sBtn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			local copyTxt = tostring(s.Url or s.Handle or "")
			Util.copyToClipboard(copyTxt)
			self:Notify({ Title = tostring(s.Platform) .. " Copied", Content = copyTxt, Type = "success", Duration = 2.0 })
		end)
	end

	if not skipAnim and self._animations then
		self:_staggerReveal(self._creditStaggerCards, "credits_reveal", 0.022, 0.972)
	end
end

function Window:OpenCredits()
	self:SelectPage("credits")
	return self
end

function Window:SetCredits(cfg)
	if type(cfg) == "table" then
		self._creditsConfig = cfg
		self:_renderCreditsContent(true)
	end
	return self
end

-- ============================================================================
-- Header View: Settings (5 Animated Sub-Tabs: Themes, Config, Font, Size, General)
-- ============================================================================

local SETTINGS_TABS = {
	{ id = "themes", label = "Themes", icon = "palette", w = 96 },
	{ id = "config", label = "Config", icon = "save", w = 92 },
	{ id = "font", label = "Font", icon = "code", w = 84 },
	{ id = "size", label = "Size", icon = "window", w = 82 },
	{ id = "general", label = "General", icon = "sliders", w = 96 },
}

function Window:_buildSettingsPage()
	local C = self.Colors
	local frame = create("Frame", {
		Name = "Page_settings",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 5,
	}, self.PageHost)

	local header = create("Frame", {
		Name = "SettingsHeader",
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, frame)
	label({
		Position = UDim2.fromOffset(2, 0),
		Size = UDim2.fromOffset(220, 24),
		Text = "Hub Settings",
		TextSize = 19,
		Font = F.Black,
		TextColor3 = C.white,
		ZIndex = 7,
	}, header)
	label({
		Position = UDim2.fromOffset(2, 24),
		Size = UDim2.fromOffset(280, 14),
		Text = "Themes, configs, custom fonts, size & animation choreography",
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.textMuted,
		ZIndex = 7,
	}, header)

	local pad = 4
	local gap = 3
	local barW = pad * 2
	for i, st in ipairs(SETTINGS_TABS) do
		barW += st.w + (i < #SETTINGS_TABS and gap or 0)
	end
	local tabBar = create("Frame", {
		Name = "SettingsTabBar",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.fromOffset(barW, 34),
		BackgroundColor3 = C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, header)
	corner(tabBar, 999)
	stroke(tabBar, C.borderSoft, 1, 0.45)

	local tabPill = create("Frame", {
		Name = "SettingsTabActivePill",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, pad, 0.5, 0),
		Size = UDim2.fromOffset(SETTINGS_TABS[1].w, 26),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, tabBar)
	corner(tabPill, 999)
	gradient(tabPill, 90, {
		ColorSequenceKeypoint.new(0, C.coral),
		ColorSequenceKeypoint.new(1, C.coralDeep),
	})
	self._settingsTabPill = tabPill
	self._settingsTabBtns = {}

	local cx = pad
	for _, st in ipairs(SETTINGS_TABS) do
		local xPos = cx
		local tb = create("TextButton", {
			Name = "SettingsTab_" .. st.id,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, xPos, 0.5, 0),
			Size = UDim2.fromOffset(st.w, 26),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 9,
		}, tabBar)
		corner(tb, 999)
		local ic = Icons.create(tb, st.icon, 12, st.id == "themes" and C.white or C.textMuted, UDim2.new(0, 15, 0.5, 0), 10)
		local tl = label({
			Position = UDim2.fromOffset(25, 0),
			Size = UDim2.new(1, -28, 1, 0),
			Text = st.label,
			TextSize = 10.6,
			Font = F.Bold,
			TextColor3 = st.id == "themes" and C.white or C.textMuted,
			ZIndex = 10,
		}, tb)
		tb.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:_renderSettingsTab(st.id, false)
		end)
		self._settingsTabBtns[st.id] = { btn = tb, icon = ic, lbl = tl, x = xPos, w = st.w }
		cx += st.w + gap
	end

	local body = create("ScrollingFrame", {
		Name = "SettingsBody",
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 1, -52),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.coral,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 5,
	}, frame)
	Util.padding(body, 2, 6, 4, 16)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 12),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, body)

	self._settingsFrame = frame
	self._settingsBody = body
	self._settingsStaggerCards = {}

	local pageObj = setmetatable({
		Id = "settings",
		Title = "Settings",
		Frame = frame,
		Scroller = body,
		Window = self,
	}, Page)
	self._pagesById["settings"] = pageObj
	self:_registerSearch("Header", "Settings", "Themes, Config, Custom Font, Size & General", pageObj)
	self:_renderSettingsTab("themes", true)
end

function Window:_makeSettingPanel(parent, order, title, subtitle)
	local C = self.Colors
	local panel = create("Frame", {
		Name = "SettingPanel_" .. tostring(order),
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 44),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, parent)
	corner(panel, 18)
	gradient(panel, 120, {
		ColorSequenceKeypoint.new(0, C.cardTop),
		ColorSequenceKeypoint.new(1, C.cardBot),
	})
	-- Borderless setting panel.

	Util.padding(panel, 14, 14, 12, 14)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 9),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, panel)
	local pSc = create("UIScale", { Scale = 1 }, panel)
	table.insert(self._settingsStaggerCards, { obj = panel, scale = pSc })

	if title then
		local hdr = create("Frame", {
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, subtitle and 31 or 18),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, panel)
		label({
			Size = UDim2.new(1, 0, 0, 17),
			Text = tostring(title),
			TextSize = 13,
			Font = F.Bold,
			TextColor3 = C.white,
			ZIndex = 7,
		}, hdr)
		if subtitle then
			label({
				Position = UDim2.fromOffset(0, 17),
				Size = UDim2.new(1, 0, 0, 13),
				Text = tostring(subtitle),
				TextSize = 9.8,
				Font = F.Regular,
				TextColor3 = C.textMuted,
				ZIndex = 7,
			}, hdr)
		end
	end
	return panel
end

function Window:_makeToggleRow(parent, order, title, desc, initial, onToggle)
	local C = self.Colors
	local state = initial == true
	local row = create("Frame", {
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = C.cardInner,
		BorderSizePixel = 0,
		ZIndex = 7,
		}, parent)
		corner(row, 12)

		label({
		Position = UDim2.fromOffset(12, desc and 6 or 11),
		Size = UDim2.new(1, -76, 0, 16),
		Text = title,
		TextSize = 11.5,
		Font = F.Bold,
		TextColor3 = C.white,
		ZIndex = 8,
	}, row)
	if desc then
		label({
			Position = UDim2.fromOffset(12, 22),
			Size = UDim2.new(1, -76, 0, 13),
			Text = desc,
			TextSize = 9.5,
			Font = F.Regular,
			TextColor3 = C.textMuted,
			ZIndex = 8,
		}, row)
	end

	local sw = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(42, 22),
		BackgroundColor3 = state and C.coral or C.searchBg,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 8,
	}, row)
	corner(sw, 999)
	stroke(sw, state and C.coralSoft or C.border, 1, 0.45)
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, state and 22 or 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 9,
	}, sw)
	corner(knob, 999)

	sw.MouseButton1Click:Connect(function()
		Util.playSound("click")
		state = not state
		tween(sw, T.Fast, { BackgroundColor3 = state and self.Colors.coral or self.Colors.searchBg })
		tween(knob, T.Spring, { Position = UDim2.new(0, state and 22 or 3, 0.5, 0) })
		if onToggle then
			onToggle(state)
		end
	end)
	return row
end

function Window:_renderSettingsTab(tabId, skipAnim)
	if not self._settingsBody then
		return
	end
	local valid = false
	local key = string.lower(tostring(tabId or "themes"))
	for _, st in ipairs(SETTINGS_TABS) do
		if st.id == key then
			valid = true
			break
		end
	end
	if not valid then
		key = "themes"
	end
	self._settingsTab = key
	local C = self.Colors

	-- Sync sub-tab pill indicator
	local activeEntry = self._settingsTabBtns and self._settingsTabBtns[key]
	if activeEntry and self._settingsTabPill then
		if self._animations and not skipAnim then
			tween(self._settingsTabPill, T.Spring, {
				Position = UDim2.new(0, activeEntry.x, 0.5, 0),
				Size = UDim2.fromOffset(activeEntry.w, 26),
			})
		else
			self._settingsTabPill.Position = UDim2.new(0, activeEntry.x, 0.5, 0)
			self._settingsTabPill.Size = UDim2.fromOffset(activeEntry.w, 26)
		end
	end
	for id, tb in pairs(self._settingsTabBtns or {}) do
		local on = (id == key)
		tb.lbl.TextColor3 = on and C.white or C.textMuted
		if tb.icon and tb.icon.setColor then
			tb.icon.setColor(on and C.white or C.textMuted)
		end
	end

	for _, ch in ipairs(self._settingsBody:GetChildren()) do
		if not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then
			ch:Destroy()
		end
	end
	self._settingsStaggerCards = {}

	-- TAB 1: THEMES (14 anime-paired themes + accent overrides)
	if key == "themes" then
		local topP = self:_makeSettingPanel(self._settingsBody, 1, "Anime-Matched Color Themes (" .. #Theme.Order .. ")", "Each theme pairs a full color palette with a matching female anime character.")
		self:_makeToggleRow(topP, 1, "Auto-Sync Matching Anime Character", "Automatically swaps Brand & Hero artwork when switching themes.", self._themeSyncAnime, function(on)
			self:SetThemeSyncAnime(on)
		end)

		local accBar = create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, topP)
		local swRow = create("Frame", {
			Position = UDim2.fromOffset(0, 4),
			Size = UDim2.new(1, -264, 0, 26),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, accBar)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, swRow)
		for i, ac in ipairs(QUICK_ACCENTS) do
			local acCol = Util.parseHexColor(ac.hex)
			local dot = create("TextButton", {
				Name = "AccentDot_" .. ac.label,
				LayoutOrder = i,
				Size = UDim2.fromOffset(20, 20),
				BackgroundColor3 = acCol,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 8,
			}, swRow)
			self:_markThemeSkip(dot)
			corner(dot, 999)
			stroke(dot, Color3.new(1, 1, 1), 1, 0.55)
			dot.MouseButton1Click:Connect(function()
				Util.playSound("click")
				self:SetAccent(ac.hex)
			end)
		end

		local hexBox = create("TextBox", {
			Name = "CustomAccentInput",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -138, 0.5, 0),
			Size = UDim2.fromOffset(112, 28),
			BackgroundColor3 = C.cardInner,
			Text = self._customAccent and ("#" .. string.upper(Util.colorToHex(self._customAccent))) or "",
			PlaceholderText = "#RRGGBB",
			PlaceholderColor3 = C.textDim,
			TextColor3 = C.white,
			TextSize = 10.5,
			Font = F.Mono,
			ClearTextOnFocus = false,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, accBar)
		corner(hexBox, 9)
		stroke(hexBox, C.borderSoft, 1, 0.45)

		local applyHex = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -72, 0.5, 0),
			Size = UDim2.fromOffset(60, 28),
			BackgroundColor3 = C.coral,
			AutoButtonColor = false,
			Text = "Apply",
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = C.white,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, accBar)
		corner(applyHex, 9)
		applyHex.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:SetAccent(hexBox.Text)
		end)

		local resetHex = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(66, 28),
			BackgroundColor3 = C.searchBg,
			AutoButtonColor = false,
			Text = "Shuffle",
			TextSize = 10,
			Font = F.Bold,
			TextColor3 = C.cream,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, accBar)
		corner(resetHex, 9)
		stroke(resetHex, C.border, 1, 0.45)
		resetHex.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:ShuffleAnime()
		end)

		local grid = create("Frame", {
			Name = "ThemeCardsGrid",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 6,
		}, self._settingsBody)
		create("UIGridLayout", {
			CellSize = UDim2.new(0.5, -6, 0, 74),
			CellPadding = UDim2.fromOffset(12, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, grid)

		for i, tKey in ipairs(Theme.Order) do
			local p = Theme.Presets[tKey]
			if p then
				local active = (self.ThemeName == tKey)
				local card = create("TextButton", {
					Name = "ThemeCard_" .. tKey,
					LayoutOrder = i,
					BackgroundColor3 = Color3.new(1, 1, 1),
					AutoButtonColor = false,
					Text = "",
					BorderSizePixel = 0,
					ZIndex = 6,
				}, grid)
				self:_markThemeSkip(card)
				corner(card, 16)
				gradient(card, 128, {
					ColorSequenceKeypoint.new(0, p.shellTop),
					ColorSequenceKeypoint.new(0.6, p.cardTop),
					ColorSequenceKeypoint.new(1, p.cardBot),
				})
				-- Borderless theme card: the gradient and colour strip carry the state.
				local cSt = nil
				local cSc = create("UIScale", { Scale = 1 }, card)
				table.insert(self._settingsStaggerCards, { obj = card, scale = cSc })

				-- Color preview strip
				local strip = create("Frame", {
					Position = UDim2.fromOffset(12, 13),
					Size = UDim2.fromOffset(4, 48),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
					ZIndex = 7,
				}, card)
				corner(strip, 999)
				gradient(strip, 90, {
					ColorSequenceKeypoint.new(0, p.coralSoft),
					ColorSequenceKeypoint.new(0.5, p.coral),
					ColorSequenceKeypoint.new(1, p.violet),
				})

				label({
					Position = UDim2.fromOffset(26, 12),
					Size = UDim2.new(1, -112, 0, 18),
					Text = tostring(p.name),
					TextSize = 12.5,
					Font = F.Bold,
					TextColor3 = Color3.new(1, 1, 1),
					ZIndex = 7,
				}, card)
				label({
					Position = UDim2.fromOffset(26, 30),
					Size = UDim2.new(1, -112, 0, 14),
					Text = tostring(p.palette or ""),
					TextSize = 9.8,
					Font = F.Regular,
					TextColor3 = p.textMuted,
					ZIndex = 7,
				}, card)

				local charBadge = create("Frame", {
					Position = UDim2.fromOffset(26, 47),
					Size = UDim2.fromOffset(math.clamp(#tostring(p.characterName) * 5.4 + 18, 72, 148), 16),
					BackgroundColor3 = p.tagBg,
					BorderSizePixel = 0,
					ZIndex = 7,
				}, card)
				corner(charBadge, 999)
				label({
					Size = UDim2.fromScale(1, 1),
					Text = tostring(p.characterName or p.character),
					TextSize = 8.6,
					Font = F.Bold,
					TextColor3 = p.cream,
					TextXAlignment = Enum.TextXAlignment.Center,
					ZIndex = 8,
				}, charBadge)

				-- Palette dots + Active pill
				local dots = create("Frame", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -12, 0, 14),
					Size = UDim2.fromOffset(64, 14),
					BackgroundTransparency = 1,
					ZIndex = 7,
				}, card)
				create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					Padding = UDim.new(0, 4),
				}, dots)
				for _, dc in ipairs({ p.shellTop, p.coral, p.violet, p.cream }) do
					local d = create("Frame", {
						Size = UDim2.fromOffset(12, 12),
						BackgroundColor3 = dc,
						BorderSizePixel = 0,
						ZIndex = 8,
					}, dots)
					corner(d, 999)
					stroke(d, Color3.new(1, 1, 1), 0.8, 0.65)
				end

				if active then
					local act = create("Frame", {
						AnchorPoint = Vector2.new(1, 1),
						Position = UDim2.new(1, -12, 1, -11),
						Size = UDim2.fromOffset(56, 18),
						BackgroundColor3 = p.coral,
						BorderSizePixel = 0,
						ZIndex = 8,
					}, card)
					corner(act, 999)
					label({
						Size = UDim2.fromScale(1, 1),
						Text = "ACTIVE",
						TextSize = 8.2,
						Font = F.Black,
						TextColor3 = Color3.new(1, 1, 1),
						TextXAlignment = Enum.TextXAlignment.Center,
						ZIndex = 9,
					}, act)
				end

				card.MouseEnter:Connect(function()
					Util.playSound("hover")
					tween(cSc, T.Fast, { Scale = 1.018 })
					-- stroke removed: tween(cSt, T.Fast, { Color = p.coralSoft, Transparency = 0.08 })
				end)
				card.MouseLeave:Connect(function()
					tween(cSc, T.Fast, { Scale = 1 })
					-- stroke removed: tween(cSt, T.Fast, { Color = active and p.coral or p.shellStroke, Tran
				end)
				card.MouseButton1Click:Connect(function()
					Util.playSound("click")
					self:SetTheme(tKey)
				end)
			end
		end

	-- TAB 2: CONFIG (Named FS + memory fallback, Auto-Load, JSON export/import)
	elseif key == "config" then
		local fsMode = Util.hasFileSystem() and ("Executor FS (" .. self._configFolder .. ")") or "Session Memory Fallback"
		local p1 = self:_makeSettingPanel(self._settingsBody, 1, "Config Profiles", "Storage backend: " .. fsMode)
		self:_makeToggleRow(p1, 1, "Include UI Preferences", "Saves theme, accent, custom font, size, speed & keybind inside configs.", self._includeUIInConfig, function(on)
			self._includeUIInConfig = on
		end)

		local createRow = create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, p1)
		local nameBox = create("TextBox", {
			Name = "ConfigNameInput",
			Size = UDim2.new(1, -172, 1, 0),
			BackgroundColor3 = C.cardInner,
			Text = "",
			PlaceholderText = "Profile name (e.g. main, pvp, farm)",
			PlaceholderColor3 = C.textDim,
			TextColor3 = C.white,
			TextSize = 11,
			Font = F.Regular,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, createRow)
		corner(nameBox, 10)
		stroke(nameBox, C.borderSoft, 1, 0.45)
		Util.padding(nameBox, 10, 10, 0, 0)

		local saveBtn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -82, 0, 0),
			Size = UDim2.fromOffset(78, 34),
			BackgroundColor3 = C.coral,
			AutoButtonColor = false,
			Text = "Save",
			TextSize = 11,
			Font = F.Bold,
			TextColor3 = C.white,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, createRow)
		corner(saveBtn, 10)
		saveBtn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:SaveNamedConfig(nameBox.Text ~= "" and nameBox.Text or "default")
		end)

		local refBtn = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.fromOffset(74, 34),
			BackgroundColor3 = C.searchBg,
			AutoButtonColor = false,
			Text = "Refresh",
			TextSize = 10.5,
			Font = F.Bold,
			TextColor3 = C.textSoft,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, createRow)
		corner(refBtn, 10)
		stroke(refBtn, C.border, 1, 0.45)
		refBtn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:_renderSettingsTab("config", false)
		end)

		local listP = self:_makeSettingPanel(self._settingsBody, 2, "Saved Profiles", "Pin a profile with Auto to load it automatically on startup.")
		local profiles = self:ListConfigs()
		local autoCfg = self:GetAutoLoadConfig()
		if #profiles == 0 then
			label({
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 26),
				Text = "No saved profiles yet. Type a name above and click Save.",
				TextSize = 10.5,
				Font = F.Regular,
				TextColor3 = C.textMuted,
				ZIndex = 7,
			}, listP)
		else
			for i, pname in ipairs(profiles) do
				local isAuto = (autoCfg == pname)
				local row = create("Frame", {
					Name = "ConfigRow_" .. pname,
					LayoutOrder = i,
					Size = UDim2.new(1, 0, 0, 38),
					BackgroundColor3 = C.cardInner,
					BorderSizePixel = 0,
					ZIndex = 7,
				}, listP)
				corner(row, 11)
				stroke(row, isAuto and C.coral or C.borderSoft, 1, isAuto and 0.25 or 0.48)

				label({
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(1, -214, 1, 0),
					Text = pname .. (isAuto and "  [AUTO]" or ""),
					TextSize = 11.2,
					Font = F.Bold,
					TextColor3 = isAuto and C.cream or C.white,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 8,
				}, row)

				local function cfgActBtn(xR, wB, txt, bg, tc, cb)
					local b = create("TextButton", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -xR, 0.5, 0),
						Size = UDim2.fromOffset(wB, 24),
						BackgroundColor3 = bg,
						AutoButtonColor = false,
						Text = txt,
						TextSize = 9.6,
						Font = F.Bold,
						TextColor3 = tc,
						BorderSizePixel = 0,
						ZIndex = 8,
					}, row)
					corner(b, 8)
					b.MouseButton1Click:Connect(function()
						Util.playSound("click")
						cb()
					end)
				end
				cfgActBtn(136, 56, "Load", C.coral, C.white, function()
					self:LoadNamedConfig(pname)
				end)
				cfgActBtn(72, 58, isAuto and "Unpin" or "Auto", isAuto and C.tagBg or C.searchBg, C.cream, function()
					self:SetAutoLoadConfig(isAuto and "" or pname)
					self:Notify({ Title = "Auto-Load", Content = isAuto and "Cleared auto-load." or ("Pinned: " .. pname), Type = "info", Duration = 2.0 })
				end)
				cfgActBtn(10, 56, "Delete", Color3.fromRGB(68, 22, 26), Color3.fromRGB(254, 202, 202), function()
					self:DeleteNamedConfig(pname)
				end)
			end
		end

		local ioP = self:_makeSettingPanel(self._settingsBody, 3, "JSON Export / Import", "Share configs quickly via clipboard or paste raw JSON.")
		local jsonBox = create("TextBox", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundColor3 = C.cardInner,
			Text = "",
			PlaceholderText = "Paste exported JSON config here...",
			PlaceholderColor3 = C.textDim,
			TextColor3 = C.white,
			TextSize = 10,
			Font = F.Mono,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, ioP)
		corner(jsonBox, 10)
		stroke(jsonBox, C.borderSoft, 1, 0.45)
		Util.padding(jsonBox, 10, 10, 0, 0)

		local btnRow = create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, ioP)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 8),
		}, btnRow)
		local function mkIoBtn(txt, bg, tc, cb)
			local b = create("TextButton", {
				Size = UDim2.fromOffset(128, 30),
				BackgroundColor3 = bg,
				AutoButtonColor = false,
				Text = txt,
				TextSize = 10.4,
				Font = F.Bold,
				TextColor3 = tc,
				BorderSizePixel = 0,
				ZIndex = 8,
			}, btnRow)
			corner(b, 9)
			b.MouseButton1Click:Connect(function()
				Util.playSound("click")
				cb()
			end)
		end
		mkIoBtn("Copy JSON", C.coral, C.white, function()
			local j = self:SaveConfig(self._includeUIInConfig)
			jsonBox.Text = j
			Util.copyToClipboard(j)
			self:Notify({ Title = "Exported", Content = "Config JSON copied to clipboard.", Type = "success", Duration = 2.0 })
		end)
		mkIoBtn("Import JSON", C.searchBg, C.cream, function()
			if self:LoadConfig(jsonBox.Text) then
				self:Notify({ Title = "Imported", Content = "Applied JSON configuration.", Type = "success", Duration = 2.0 })
			else
				self:Notify({ Title = "Invalid JSON", Content = "Could not parse config JSON.", Type = "error", Duration = 2.4 })
			end
		end)
		mkIoBtn("Reset Flags", Color3.fromRGB(68, 22, 26), Color3.fromRGB(254, 202, 202), function()
			self:ResetConfig()
			self:Notify({ Title = "Reset", Content = "All feature flags restored to defaults.", Type = "info", Duration = 2.0 })
		end)

	-- TAB 3: FONT & CUSTOM FONT
	elseif key == "font" then
		local cfP = self:_makeSettingPanel(self._settingsBody, 1, "Custom Font Loader", "Supports rbxassetid://<id>, rbxasset://fonts/families/*.json, Enum.Font names, or HTTPS .ttf/.otf URLs.")
		local cfRow = create("Frame", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, cfP)
		local cfBox = create("TextBox", {
			Name = "CustomFontInput",
			Size = UDim2.new(1, -158, 1, 0),
			BackgroundColor3 = C.cardInner,
			Text = self._customFontSpec or "",
			PlaceholderText = "e.g. rbxassetid://12187365364 or https://.../font.ttf or Ubuntu",
			PlaceholderColor3 = C.textDim,
			TextColor3 = C.white,
			TextSize = 10.5,
			Font = F.Mono,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, cfRow)
		corner(cfBox, 10)
		stroke(cfBox, C.borderSoft, 1, 0.45)
		Util.padding(cfBox, 10, 10, 0, 0)

		local applyF = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -76, 0, 0),
			Size = UDim2.fromOffset(72, 34),
			BackgroundColor3 = C.coral,
			AutoButtonColor = false,
			Text = "Apply",
			TextSize = 10.5,
			Font = F.Bold,
			TextColor3 = C.white,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, cfRow)
		corner(applyF, 10)
		applyF.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:SetCustomFont(cfBox.Text, self._fontWeight)
		end)
		local resetF = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.fromOffset(68, 34),
			BackgroundColor3 = C.searchBg,
			AutoButtonColor = false,
			Text = "Reset",
			TextSize = 10.5,
			Font = F.Bold,
			TextColor3 = C.cream,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, cfRow)
		corner(resetF, 10)
		stroke(resetF, C.border, 1, 0.45)
		resetF.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:SetFontSizeOffset(0)
			self:SetFont("gotham", "Regular")
		end)

		-- Weight & Size Offset bar
		local wRow = create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, cfP)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
		}, wRow)
		label({
			Size = UDim2.fromOffset(50, 26),
			Text = "Weight:",
			TextSize = 10.2,
			Font = F.Bold,
			TextColor3 = C.textMuted,
			ZIndex = 7,
		}, wRow)
		for _, fw in ipairs(Theme.FontWeights) do
			local on = (self._fontWeight == fw.key)
			local wb = create("TextButton", {
				Size = UDim2.fromOffset(72, 26),
				BackgroundColor3 = on and C.coral or C.cardInner,
				AutoButtonColor = false,
				Text = fw.label,
				TextSize = 9.8,
				Font = F.Bold,
				TextColor3 = on and C.white or C.textSoft,
				BorderSizePixel = 0,
				ZIndex = 8,
			}, wRow)
			corner(wb, 999)
			wb.MouseButton1Click:Connect(function()
				Util.playSound("click")
				self:SetFontWeight(fw.key)
			end)
		end

		local szRow = create("Frame", {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, cfP)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
		}, szRow)
		label({
			Size = UDim2.fromOffset(76, 24),
			Text = "Size Offset:",
			TextSize = 10.2,
			Font = F.Bold,
			TextColor3 = C.textMuted,
			ZIndex = 7,
		}, szRow)
		for _, off in ipairs({ -2, -1, 0, 1, 2, 3, 4 }) do
			local on = (self._fontSizeOffset == off)
			local ob = create("TextButton", {
				Size = UDim2.fromOffset(42, 24),
				BackgroundColor3 = on and C.coral or C.cardInner,
				AutoButtonColor = false,
				Text = (off > 0 and ("+" .. off) or tostring(off)) .. "px",
				TextSize = 9.5,
				Font = F.Bold,
				TextColor3 = on and C.white or C.textSoft,
				BorderSizePixel = 0,
				ZIndex = 8,
			}, szRow)
			corner(ob, 999)
			ob.MouseButton1Click:Connect(function()
				Util.playSound("click")
				self:SetFontSizeOffset(off)
				self:_renderSettingsTab("font", true)
			end)
		end

		local fGrid = create("Frame", {
			Name = "FontPresetGrid",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 6,
		}, self._settingsBody)
		create("UIGridLayout", {
			CellSize = UDim2.new(0.5, -6, 0, 62),
			CellPadding = UDim2.fromOffset(12, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}, fGrid)

		for i, fp in ipairs(Theme.FontPresets) do
			local on = (self._fontPresetKey == fp.key and self._customFontSpec == "")
			local fc = create("TextButton", {
				Name = "FontCard_" .. fp.key,
				LayoutOrder = i,
				BackgroundColor3 = on and C.cardHover or C.cardTop,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 6,
			}, fGrid)
			corner(fc, 15)
			stroke(fc, on and C.coral or C.borderSoft, on and 1.5 or 1, on and 0.1 or 0.38)
			local fSc = create("UIScale", { Scale = 1 }, fc)
			table.insert(self._settingsStaggerCards, { obj = fc, scale = fSc })

			local sample = label({
				Position = UDim2.fromOffset(14, 10),
				Size = UDim2.new(0.58, 0, 0, 24),
				Text = "Aa Bb 123",
				TextSize = 16,
				Font = fp.enum,
				TextColor3 = on and C.cream or C.white,
				ZIndex = 7,
			}, fc)
			self._fontSkip[sample] = true
			local ff = Util.makeFontFace(fp.family, "Bold")
			if ff then
				pcall(function() sample.FontFace = ff end)
			end
			label({
				Position = UDim2.fromOffset(14, 36),
				Size = UDim2.new(0.7, 0, 0, 15),
				Text = fp.name .. "  ·  " .. fp.tag,
				TextSize = 9.8,
				Font = F.Medium,
				TextColor3 = C.textMuted,
				ZIndex = 7,
			}, fc)
			if on then
				local tag = create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -12, 0.5, 0),
					Size = UDim2.fromOffset(52, 18),
					BackgroundColor3 = C.coral,
					BorderSizePixel = 0,
					ZIndex = 7,
				}, fc)
				corner(tag, 999)
				label({
					Size = UDim2.fromScale(1, 1),
					Text = "ACTIVE",
					TextSize = 8,
					Font = F.Black,
					TextColor3 = C.white,
					TextXAlignment = Enum.TextXAlignment.Center,
					ZIndex = 8,
				}, tag)
			end
			fc.MouseButton1Click:Connect(function()
				Util.playSound("click")
				self:SetFont(fp.key, self._fontWeight)
			end)
		end

	-- TAB 4: SIZE, ROUNDNESS, GLASS & LAYOUT
	elseif key == "size" then
		local scP = self:_makeSettingPanel(self._settingsBody, 1, "UI Scale & Window Dimensions", string.format("Current: %dx%d · Scale %d%%", self.Size.X, self.Size.Y, math.floor(self._userScale * 100 + 0.5)))

		local scaleRow = create("Frame", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, scP)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
		}, scaleRow)
		for _, scVal in ipairs({ 0.75, 0.85, 0.95, 1.0, 1.1, 1.2, 1.3 }) do
			local on = math.abs(self._userScale - scVal) < 0.02
			local sb = create("TextButton", {
				Size = UDim2.fromOffset(58, 28),
				BackgroundColor3 = on and C.coral or C.cardInner,
				AutoButtonColor = false,
				Text = tostring(math.floor(scVal * 100 + 0.5)) .. "%",
				TextSize = 10.2,
				Font = F.Bold,
				TextColor3 = on and C.white or C.textSoft,
				BorderSizePixel = 0,
				ZIndex = 8,
			}, scaleRow)
			corner(sb, 999)
			sb.MouseButton1Click:Connect(function()
				Util.playSound("click")
				self:SetScale(scVal)
				self:_renderSettingsTab("size", true)
			end)
		end

		local dimGrid = create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 54),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, scP)
		create("UIGridLayout", {
			CellSize = UDim2.new(0.25, -6, 0, 50),
			CellPadding = UDim2.fromOffset(8, 8),
		}, dimGrid)
		for _, ws in ipairs(Theme.WindowSizes) do
			local on = (self.Size.X == ws.w and self.Size.Y == ws.h)
			local db = create("TextButton", {
				Name = "SizePreset_" .. ws.key,
				BackgroundColor3 = on and C.cardHover or C.cardInner,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 8,
			}, dimGrid)
			corner(db, 12)
			stroke(db, on and C.coral or C.borderSoft, on and 1.4 or 1, on and 0.1 or 0.45)
			label({
				Position = UDim2.fromOffset(0, 8),
				Size = UDim2.new(1, 0, 0, 16),
				Text = ws.label,
				TextSize = 11.2,
				Font = F.Bold,
				TextColor3 = on and C.cream or C.white,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 9,
			}, db)
			label({
				Position = UDim2.fromOffset(0, 26),
				Size = UDim2.new(1, 0, 0, 14),
				Text = ws.w .. " × " .. ws.h,
				TextSize = 9.5,
				Font = F.Mono,
				TextColor3 = C.textMuted,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 9,
			}, db)
			db.MouseButton1Click:Connect(function()
				Util.playSound("click")
				self:SetWindowSize(ws.w, ws.h)
				self:_renderSettingsTab("size", true)
			end)
		end

		local custRow = create("Frame", {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, scP)
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
		}, custRow)
		local wBox = create("TextBox", {
			Size = UDim2.fromOffset(96, 30),
			BackgroundColor3 = C.cardInner,
			Text = tostring(self.Size.X),
			PlaceholderText = "Width",
			TextColor3 = C.white,
			TextSize = 10.5,
			Font = F.Mono,
			ClearTextOnFocus = false,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, custRow)
		corner(wBox, 9)
		stroke(wBox, C.borderSoft, 1, 0.45)
		local hBox = create("TextBox", {
			Size = UDim2.fromOffset(96, 30),
			BackgroundColor3 = C.cardInner,
			Text = tostring(self.Size.Y),
			PlaceholderText = "Height",
			TextColor3 = C.white,
			TextSize = 10.5,
			Font = F.Mono,
			ClearTextOnFocus = false,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, custRow)
		corner(hBox, 9)
		stroke(hBox, C.borderSoft, 1, 0.45)
		local applySz = create("TextButton", {
			Size = UDim2.fromOffset(92, 30),
			BackgroundColor3 = C.coral,
			AutoButtonColor = false,
			Text = "Apply Size",
			TextSize = 10.2,
			Font = F.Bold,
			TextColor3 = C.white,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, custRow)
		corner(applySz, 9)
		applySz.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self:SetWindowSize(tonumber(wBox.Text) or self.Size.X, tonumber(hBox.Text) or self.Size.Y)
			self:_renderSettingsTab("size", true)
		end)

		local stP = self:_makeSettingPanel(self._settingsBody, 2, "Corners, Glass Transparency & Dock", "Bright Frame-based transparency without dark offscreen blending.")
		local rRow = create("Frame", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, stP)
		create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6) }, rRow)
		label({ Size = UDim2.fromOffset(78, 24), Text = "Roundness:", TextSize = 10.2, Font = F.Bold, TextColor3 = C.textMuted, ZIndex = 7 }, rRow)
		for _, cr in ipairs({ { "Sharp", 0.5 }, { "Crisp", 0.75 }, { "Default", 1.0 }, { "Soft", 1.15 }, { "Plush", 1.3 } }) do
			local on = math.abs(self._cornerScale - cr[2]) < 0.04
			local b = create("TextButton", {
				Size = UDim2.fromOffset(66, 26),
				BackgroundColor3 = on and C.coral or C.cardInner,
				AutoButtonColor = false,
				Text = cr[1],
				TextSize = 9.8,
				Font = F.Bold,
				TextColor3 = on and C.white or C.textSoft,
				BorderSizePixel = 0,
				ZIndex = 8,
			}, rRow)
			corner(b, 999)
			b.MouseButton1Click:Connect(function()
				Util.playSound("click")
				self:SetCornerScale(cr[2], true)
				self:_renderSettingsTab("size", true)
			end)
		end

		local gRow = create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, stP)
		create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6) }, gRow)
		label({ Size = UDim2.fromOffset(78, 24), Text = "Glass Alpha:", TextSize = 10.2, Font = F.Bold, TextColor3 = C.textMuted, ZIndex = 7 }, gRow)
		for _, ga in ipairs({ 0, 0.08, 0.16, 0.24, 0.32 }) do
			local on = math.abs(self._glassAlpha - ga) < 0.02
			local b = create("TextButton", {
				Size = UDim2.fromOffset(58, 26),
				BackgroundColor3 = on and C.coral or C.cardInner,
				AutoButtonColor = false,
				Text = tostring(math.floor(ga * 100 + 0.5)) .. "%",
				TextSize = 9.8,
				Font = F.Bold,
				TextColor3 = on and C.white or C.textSoft,
				BorderSizePixel = 0,
				ZIndex = 8,
			}, gRow)
			corner(b, 999)
			b.MouseButton1Click:Connect(function()
				Util.playSound("click")
				self:SetTransparency(ga, true)
				self:_renderSettingsTab("size", true)
			end)
		end

		local dRow = create("Frame", {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, stP)
		create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6) }, dRow)
		label({ Size = UDim2.fromOffset(78, 24), Text = "Dock Anchor:", TextSize = 10.2, Font = F.Bold, TextColor3 = C.textMuted, ZIndex = 7 }, dRow)
		for _, dp in ipairs({ "bottom", "bottom-left", "bottom-right", "top" }) do
			local on = (self._dockPosition == dp)
			local b = create("TextButton", {
				Size = UDim2.fromOffset(88, 26),
				BackgroundColor3 = on and C.coral or C.cardInner,
				AutoButtonColor = false,
				Text = dp,
				TextSize = 9.6,
				Font = F.Bold,
				TextColor3 = on and C.white or C.textSoft,
				BorderSizePixel = 0,
				ZIndex = 8,
			}, dRow)
			corner(b, 999)
			b.MouseButton1Click:Connect(function()
				Util.playSound("click")
				self:SetDockPosition(dp)
				self:_renderSettingsTab("size", true)
			end)
		end

		self:_makeToggleRow(stP, 4, "Show Hub Overview Card", "Toggle the wide brand overview card on the Home dashboard.", self._showBrandCard, function(on)
			self:SetShowBrandCard(on)
		end)
		self:_makeToggleRow(stP, 5, "Hero Carousel Auto-Play", "Automatically cycle featured slides every few seconds.", self._heroAutoPlay, function(on)
			self._heroAutoPlay = on
		end)

	-- TAB 5: GENERAL, KEYBIND & ANIMATION CHOREOGRAPHY
	else
		local anP = self:_makeSettingPanel(self._settingsBody, 1, "Animation Sequencing & Controls", "Tune motion choreography speed, toggle keybind, and audio feedback.")

		local kbRow = create("Frame", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 40),
			BackgroundColor3 = C.cardInner,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, anP)
		corner(kbRow, 12)
		stroke(kbRow, C.borderSoft, 1, 0.45)
		label({
			Position = UDim2.fromOffset(12, 6),
			Size = UDim2.new(1, -150, 0, 16),
			Text = "Toggle Menu Keybind",
			TextSize = 11.5,
			Font = F.Bold,
			TextColor3 = C.white,
			ZIndex = 8,
		}, kbRow)
		label({
			Position = UDim2.fromOffset(12, 22),
			Size = UDim2.new(1, -150, 0, 13),
			Text = "Click the badge and press any key (Esc cancels).",
			TextSize = 9.5,
			Font = F.Regular,
			TextColor3 = C.textMuted,
			ZIndex = 8,
		}, kbRow)
		local kbBtn = create("TextButton", {
			Name = "KeybindCaptureBtn",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(118, 26),
			BackgroundColor3 = C.searchBg,
			AutoButtonColor = false,
			Text = (typeof(self.ToggleKey) == "EnumItem" and self.ToggleKey.Name) or "RightShift",
			TextSize = 10.2,
			Font = F.Bold,
			TextColor3 = C.cream,
			BorderSizePixel = 0,
			ZIndex = 8,
		}, kbRow)
		corner(kbBtn, 9)
		stroke(kbBtn, C.coral, 1, 0.45)
		kbBtn.MouseButton1Click:Connect(function()
			Util.playSound("click")
			self._capturingKeybind = true
			kbBtn.Text = "Press key..."
			self._onKeybindCaptured = function(kc)
				if kbBtn and kbBtn.Parent then
					kbBtn.Text = (typeof(self.ToggleKey) == "EnumItem" and self.ToggleKey.Name) or "RightShift"
				end
				if kc then
					self:Notify({ Title = "Keybind Updated", Content = "Toggle key set to " .. kc.Name, Type = "success", Duration = 2.0 })
				end
			end
		end)

		self:_makeToggleRow(anP, 2, "Smooth Motion & Choreography", "Enable elastic indicators, staggered cascades, and inertial dragging.", self._animations, function(on)
			self:SetAnimations(on)
		end)

		local spRow = create("Frame", {
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, anP)
		create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6) }, spRow)
		label({ Size = UDim2.fromOffset(82, 24), Text = "Anim Speed:", TextSize = 10.2, Font = F.Bold, TextColor3 = C.textMuted, ZIndex = 7 }, spRow)
		for _, sp in ipairs({ { "0.5× Slow", 0.5 }, { "0.75× Calm", 0.75 }, { "1.0× Normal", 1.0 }, { "1.5× Snappy", 1.5 }, { "2.0× Turbo", 2.0 } }) do
			local on = math.abs((self._animSpeed or 1) - sp[2]) < 0.04
			local b = create("TextButton", {
				Size = UDim2.fromOffset(78, 26),
				BackgroundColor3 = on and C.coral or C.cardInner,
				AutoButtonColor = false,
				Text = sp[1],
				TextSize = 9.4,
				Font = F.Bold,
				TextColor3 = on and C.white or C.textSoft,
				BorderSizePixel = 0,
				ZIndex = 8,
			}, spRow)
			corner(b, 999)
			b.MouseButton1Click:Connect(function()
				Util.playSound("click")
				self:SetAnimationSpeed(sp[2])
				self:_renderSettingsTab("general", true)
			end)
		end

		self:_makeToggleRow(anP, 4, "UI Interaction Sounds", "Subtle click and hover sound feedback.", Util.isSoundEnabled(), function(on)
			Util.setSoundEnabled(on)
		end)
		self:_makeToggleRow(anP, 5, "Confirm Before Closing", "Show confirmation modal when clicking the Close button.", self._confirmOnClose, function(on)
			self._confirmOnClose = on
		end)

		local actP = self:_makeSettingPanel(self._settingsBody, 2, "Maintenance & Actions", "VanadoraHub v" .. VanadoraHub.Version .. " · Executor: " .. Util.getExecutorName())
		local aRow = create("Frame", {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			ZIndex = 7,
		}, actP)
		create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, aRow)
		local function mkAct(txt, wB, bg, tc, cb)
			local b = create("TextButton", {
				Size = UDim2.fromOffset(wB, 32),
				BackgroundColor3 = bg,
				AutoButtonColor = false,
				Text = txt,
				TextSize = 10.4,
				Font = F.Bold,
				TextColor3 = tc,
				BorderSizePixel = 0,
				ZIndex = 8,
			}, aRow)
			corner(b, 10)
			b.MouseButton1Click:Connect(function()
				Util.playSound("click")
				cb()
			end)
		end
		mkAct("Replay Entrance", 122, C.coral, C.white, function()
			self:ReplayEntrance()
		end)
		mkAct("Clear Image Cache", 126, C.searchBg, C.textSoft, function()
			Util.clearImageCache()
			self:Notify({ Title = "Cache Cleared", Content = "Cached artwork cleared.", Type = "info", Duration = 2.0 })
		end)
		mkAct("Reset UI Defaults", 122, C.searchBg, C.cream, function()
			self:SetScale(1)
			self:SetWindowSize(1040, 652)
			self:SetCornerScale(1, true)
			self:SetTransparency(0, true)
			self:SetAnimationSpeed(1.0)
			self:SetFontSizeOffset(0)
			self:SetFont("gotham", "Regular", true)
			self:SetTheme("crimson", { silent = true })
			self:_renderSettingsTab("general", true)
			self:Notify({ Title = "Defaults Restored", Content = "UI preferences reset to v1.6.0 defaults.", Type = "success", Duration = 2.2 })
		end)
		mkAct("Unload Hub", 96, Color3.fromRGB(68, 22, 26), Color3.fromRGB(254, 202, 202), function()
			self:RequestClose()
		end)
	end

	if not skipAnim and self._animations then
		self:_staggerReveal(self._settingsStaggerCards, "settings_reveal", 0.022, 0.974)
	end
end

function Window:OpenSettings(tab)
	if tab ~= nil then
		self:_renderSettingsTab(tab, true)
	end
	self:SelectPage("settings")
	return self
end

return VanadoraHub
