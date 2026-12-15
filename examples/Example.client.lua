-- VanadoraHub complete example
-- Demonstrates the public page/control APIs and a clean left navigation layout.
-- This file only wires UI callbacks; it does not execute third-party scripts.

local BUNDLE_URL = "https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/src/Bundle.lua"

local function cacheBust(url)
	local stamp = (type(os) == "table" and type(os.time) == "function") and os.time() or 0
	if stamp > 0 then
		return url .. (string.find(url, "?", 1, true) and "&" or "?") .. "t=" .. tostring(stamp)
	end
	return url
end

local function validSource(value)
	if type(value) ~= "string" or #value < 200 then return false end
	local head = string.lower(string.sub(value, 1, 256))
	return not string.find(head, "404", 1, true)
		and not string.find(head, "not found", 1, true)
		and not string.find(head, "<!doctype", 1, true)
end

local function loadHub()
	if script and script.Parent then
		local sibling = script.Parent:FindFirstChild("Library")
		if sibling and sibling:IsA("ModuleScript") then
			return require(sibling)
		end
	end

	local source
	local ok, response = pcall(function()
		return game:HttpGet(cacheBust(BUNDLE_URL), true)
	end)
	if ok and validSource(response) then
		source = response
	elseif type(request) == "function" or type(http_request) == "function" then
		local requestFn = request or http_request
		local requestOk, data = pcall(requestFn, { Url = BUNDLE_URL, Method = "GET" })
		if requestOk and type(data) == "table" and validSource(data.Body) then
			source = data.Body
		end
	end

	assert(source, "VanadoraHub: failed to load Bundle.lua from GitHub")
	local chunk, compileError = loadstring(source, "VanadoraHub.Bundle")
	assert(chunk, "VanadoraHub: bundle compile error: " .. tostring(compileError))
	return chunk()
end

local VanadoraHub = loadHub()
local function notify(window, title, content, kind)
	window:Notify({
		Title = title,
		Content = content,
		Type = kind or "info",
		Duration = 2.6,
	})
end

local Window = VanadoraHub:CreateWindow({
	Title = "VanadoraHub",
	Greeting = "Welcome back, ",
	UserName = "Builder",
	Theme = "crimson",
	ThemeSyncAnime = true,
	IconPack = "solar",
	ToggleKey = Enum.KeyCode.RightShift,
	ConfirmOnClose = true,
	DockPosition = "bottom",
	Animations = true,
	AnimationSpeed = 1.0,
	LoadingScreen = true,
	LoadingTitle = "VanadoraHub",
	LoadingSubtitle = "Preparing your workspace",
	ConfigFolder = "VanadoraHub/configs",
	IncludeUIInConfig = true,
	ShowBrandCard = true,
	AutoDetectGame = false,
	AutoLoad = false,
	ShowChat = true,
	ChatFontSize = 14,
	BrandCard = {
		SectionTitle = "Workspace Overview",
		Badge = "READY",
		Version = "v" .. tostring(VanadoraHub.GetVersion and VanadoraHub.GetVersion() or VanadoraHub.Version),
		Title = "VanadoraHub",
		Subtitle = "A structured Roblox interface with reusable pages, controls, themes and profiles.",
		Character = "camellya",
		PrimaryLabel = "Open Automation",
		SecondaryLabel = "Open Settings",
		ShowShuffle = false,
	},
	Statistic = {
		Label = "Session health",
		Total = "100%",
		Status = "Stable",
		Trend = "live workspace",
		Items = {
			{ Label = "Pages", Value = "7", Icon = "layers", Tone = "coral" },
			{ Label = "Controls", Value = "24", Icon = "sparkles", Tone = "cream" },
			{ Label = "Profiles", Value = "3", Icon = "save", Tone = "violet" },
		},
	},
	Credits = {
		BannerTitle = "VanadoraHub Example",
		BannerSubtitle = "A complete reference layout for the public API.",
		Members = {
			{ Name = "VanadoraHub", Handle = "@vanadorahub", Role = "Library", Category = "developer", Badge = "CORE", Status = "online", Avatar = 1, Bio = "Reusable UI components and theme-aware navigation.", CopyValue = "https://github.com/z-7z/VanadoraHub" },
		},
		Socials = {
			{ Platform = "GitHub", Handle = "z-7z/VanadoraHub", Url = "https://github.com/z-7z/VanadoraHub", Icon = "code", Color = "#E4E4E7" },
		},
	},
})

-- Public API usage: page events, page lookup and page count.
Window:OnPageChanged(function(page, previous)
	local from = previous and previous:GetId() or "start"
	local to = page and page:GetId() or "unknown"
	if from ~= to then
		Window:SetLastLoaded({
			Title = page and page:GetTitle() or "VanadoraHub",
			Tag = "Navigation",
			Status = "Active",
			TimeText = "just now",
			Progress = 1,
			Playing = false,
		})
	end
end)

local function addSection(page, title, subtitle, column, icon)
	return page:AddCard({
		Title = title,
		Subtitle = subtitle,
		Column = column or 1,
		Icon = icon,
	})
end

local function addInfo(section, title, content)
	section:AddParagraph({ Title = title, Content = content })
end

-- 1) Automation: controls are demonstrations and are disabled by default.
local automation = Window:AddTab({
	Id = "automation",
	Title = "Automation",
	Subtitle = "Build safe workflows from reusable controls",
	Icon = "bolt",
})
local workflow = addSection(automation, "Workflow Controls", "Start only what you need", 1, "bolt")
local workflowToggle = workflow:AddControl("toggle", {
	Name = "Enable workflow preview",
	Description = "Shows how a callback can react to a state change.",
	Flag = "workflow_preview",
	Default = false,
	Callback = function(enabled)
		notify(Window, "Workflow Preview", enabled and "Preview enabled." or "Preview paused.", enabled and "success" or "info")
	end,
})
workflow:AddControl("slider", {
	Name = "Action interval",
	Description = "Example numeric setting for a scheduled action.",
	Flag = "workflow_interval",
	Min = 0.5,
	Max = 10,
	Default = 2,
	Step = 0.5,
	Suffix = "s",
})
workflow:AddControl("dropdown", {
	Name = "Execution mode",
	Flag = "workflow_mode",
	Options = { "Preview", "Manual", "Guided" },
	Default = "Preview",
})
workflow:AddControl("button", {
	Name = "Run one preview step",
	Description = "Runs a local UI callback only.",
	ButtonText = "Run",
	Style = "coral",
	Callback = function()
		notify(Window, "Preview", "One local preview step completed.", "success")
	end,
})
local workflowInfo = addSection(automation, "Status & Notes", "Keep the user informed", 2, "shield")
workflowInfo:AddControl("status", { Name = "Runtime", Status = "Ready", Tone = "green" })
workflowInfo:AddControl("status", { Name = "External scripts", Status = "Blocked", Tone = "cream" })
addInfo(workflowInfo, "Design rule", "All actions are opt-in. Use callbacks to connect your own trusted logic.")

-- 2) Visuals: theme, accent and animation APIs.
local visuals = Window:AddTab({
	Id = "visuals",
	Title = "Visuals",
	Subtitle = "Theme, motion and presentation",
	Icon = "palette",
})
local themeSection = addSection(visuals, "Theme Studio", "Tune the live appearance", 1, "palette")
themeSection:AddControl("dropdown", {
	Name = "Theme preset",
	Flag = "theme_preset",
	Options = Window:GetThemes(),
	Default = "crimson",
	Callback = function(choice)
		Window:SetTheme(choice)
	end,
})
themeSection:AddControl("slider", {
	Name = "Animation speed",
	Flag = "animation_speed",
	Min = 0.5,
	Max = 2,
	Default = 1,
	Step = 0.25,
	Suffix = "x",
	Callback = function(value)
		Window:SetAnimationSpeed(value)
	end,
})
themeSection:AddControl("toggle", {
	Name = "Theme character sync",
	Flag = "theme_character_sync",
	Default = true,
	Callback = function(value)
		Window:SetThemeSyncAnime(value)
	end,
})
local appearance = addSection(visuals, "Appearance", "Small details that make the hub feel complete", 2, "sparkles")
appearance:AddControl("slider", { Name = "Window scale", Flag = "window_scale", Min = 0.85, Max = 1.15, Default = 1, Step = 0.05, Suffix = "x", Callback = function(v) Window:SetScale(v) end })
appearance:AddControl("slider", { Name = "Transparency", Flag = "window_alpha", Min = 0, Max = 0.35, Default = 0, Step = 0.05, Callback = function(v) Window:SetTransparency(v) end })
appearance:AddControl("button", { Name = "Replay entrance", ButtonText = "Replay", Style = "violet", Callback = function() Window:ReplayEntrance() end })

-- 3) Player: input and session preferences.
local player = Window:AddTab({
	Id = "player",
	Title = "Player",
	Subtitle = "Personal controls and session preferences",
	Icon = "user",
})
local playerPrefs = addSection(player, "Input Preferences", "Make navigation comfortable", 1, "key")
playerPrefs:AddControl("keybind", { Name = "Toggle hub", Flag = "toggle_key", Default = Enum.KeyCode.RightShift, Callback = function() Window:Toggle() end })
playerPrefs:AddControl("dropdown", { Name = "Dock position", Flag = "dock_position", Options = { "bottom", "top", "left", "right" }, Default = "bottom", Callback = function(v) Window:SetDockPosition(v) end })
playerPrefs:AddControl("toggle", { Name = "Interaction sounds", Flag = "sound_feedback", Default = true, Callback = function(v) if VanadoraHub.Util and VanadoraHub.Util.setSoundEnabled then VanadoraHub.Util.setSoundEnabled(v) end end })
local session = addSection(player, "Session", "Useful information for the current run", 2, "clock")
session:AddControl("status", { Name = "Active page", Status = "Home", Tone = "coral" })
session:AddControl("status", { Name = "Registered pages", Status = tostring(Window:GetPageCount()), Tone = "violet" })
addInfo(session, "Tip", "Press RightShift to minimize or restore the window.")

-- 4) Tools: config, notifications and API inspection.
local tools = Window:AddTab({
	Id = "tools",
	Title = "Tools",
	Subtitle = "Profiles, diagnostics and public APIs",
	Icon = "settings",
})
local profiles = addSection(tools, "Config Profiles", "Save and restore named layouts", 1, "save")
local profileName = "default"
profiles:AddControl("input", { Name = "Profile name", Flag = "profile_name", Placeholder = "default", Callback = function(v) profileName = v ~= "" and v or "default" end })
profiles:AddControl("button", { Name = "Save profile", ButtonText = "Save", Style = "coral", Callback = function() Window:SaveNamedConfig(profileName); notify(Window, "Profile", "Saved " .. profileName .. ".", "success") end })
profiles:AddControl("button", { Name = "Load profile", ButtonText = "Load", Style = "violet", Callback = function() Window:LoadNamedConfig(profileName); notify(Window, "Profile", "Loaded " .. profileName .. ".", "info") end })
profiles:AddControl("button", { Name = "Reset current flags", ButtonText = "Reset", Style = "dark", Callback = function() Window:ResetConfig(); notify(Window, "Profile", "Defaults restored.", "info") end })
local apiSection = addSection(tools, "API Inspector", "The new navigation helpers in action", 2, "code")
apiSection:AddControl("status", { Name = "Version", Status = "v" .. tostring(VanadoraHub.GetVersion and VanadoraHub.GetVersion() or VanadoraHub.Version), Tone = "green" })
apiSection:AddControl("status", { Name = "Pages", Status = tostring(Window:GetPageCount()), Tone = "cream" })
apiSection:AddControl("button", { Name = "Open Visuals through API", ButtonText = "Open", Style = "coral", Callback = function() Window:OpenPage("visuals") end })
apiSection:AddControl("button", { Name = "Show active page", ButtonText = "Inspect", Style = "dark", Callback = function() local page = Window:GetPage(Window.ActivePage and Window.ActivePage.Id or "home"); notify(Window, "API Inspector", page and page:GetTitle() or "No page", "info") end })

-- 5) Community: links and release notes.
local community = Window:AddTab({
	Id = "community",
	Title = "Community",
	Subtitle = "Release notes and useful links",
	Icon = "chat",
})
local release = addSection(community, "VanadoraHub Example", "A focused reference implementation", 1, "star")
addInfo(release, "What is included", "Home dashboard, seven left-rail pages, schema-friendly controls, themes, named profiles, notifications and page events.")
release:AddControl("button", { Name = "Open credits", ButtonText = "Credits", Style = "violet", Callback = function() Window:OpenCredits() end })
local links = addSection(community, "Links", "Keep integrations easy to find", 2, "globe")
links:AddControl("button", { Name = "Copy GitHub URL", ButtonText = "Copy", Style = "coral", Callback = function() VanadoraHub:CopyToClipboard("https://github.com/z-7z/VanadoraHub"); notify(Window, "GitHub", "Repository URL copied.", "success") end })
links:AddControl("button", { Name = "Open settings", ButtonText = "Settings", Style = "dark", Callback = function() Window:OpenSettings("general") end })

-- Demonstrate the schema builder without hiding the normal, readable API above.
local schema = {
	{
		Id = "quick_access",
		Title = "Quick Access",
		Subtitle = "Shortcuts for the most common actions",
		Icon = "rocket",
		Sections = {
			{
				Title = "Shortcuts",
				Subtitle = "Generated from a small schema",
				Column = 1,
				Controls = {
					{ Type = "button", Config = { Name = "Open automation", ButtonText = "Open", Style = "coral", Callback = function() Window:OpenTab("automation") end } },
					{ Type = "button", Config = { Name = "Open tools", ButtonText = "Open", Style = "violet", Callback = function() Window:OpenTab("tools") end } },
				},
			},
		},
	},
}
Window:BuildFromSchema(schema)

Window:Notify({
	Title = "VanadoraHub Ready",
	Content = string.format("%d organized pages loaded. Every control is opt-in.", Window:GetPageCount()),
	Type = "success",
	Duration = 3.2,
})
