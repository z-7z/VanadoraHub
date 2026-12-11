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

local UserInputService = __vh_service("UserInputService")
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
		return script.Parent.Theme
	end)
	if not (okTree and treeProbe ~= nil) then
		local okFetch, body = pcall(function()
			return game:HttpGet("https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/VanadoraHub/Bundle.lua", true)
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

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)
local Icons = require(script.Parent.Icons)

local create, corner, stroke, gradient, label, tween, safeCall, topEdge =
	Util.create, Util.corner, Util.stroke, Util.gradient, Util.label, Util.tween, Util.safeCall, Util.topEdge
local F, T = Theme.Fonts, Theme.Tween

local Elements = {}

local function nextOrder(sec)
	sec._order = (sec._order or 0) + 1
	return sec._order
end

local function createRow(sec, name, desc, reserveRight, iconName, heightOverride)
	local C = sec.Window.Colors
	local hasDesc = type(desc) == "string" and desc ~= ""
	local hasIcon = type(iconName) == "string" and iconName ~= ""
	-- +4px of vertical room: the old 52/40 heights cramped descenders against the
	-- card edge once the label sizes below went up.
	local rowH = heightOverride or (hasDesc and 56 or 42)

	local row = create("Frame", {
		Name = "Row_" .. tostring(name or "Item"),
		LayoutOrder = nextOrder(sec),
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundColor3 = C.cardInner,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, sec.Body)
	corner(row, 11)
	-- Soft outline for nested rows; the top bevel below does the heavy lifting so
	-- this edge only has to close the shape rather than carry the whole card.
	local rowStroke = stroke(row, C.borderSoft, 1, 0.34)
	topEdge(row, C.white, 0.90, 1)

	local hit = create("TextButton", {
		Name = "Hit",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 7,
	}, row)

	local leftPad = 12
	if hasIcon then
		local tile = create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 11, 0.5, 0),
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = C.cardHover,
			BorderSizePixel = 0,
			ZIndex = 7,
		}, row)
		corner(tile, 9)
		-- Hairline inner edge so the icon well reads as a recessed slot.
		stroke(tile, C.borderSoft, 1, 0.55)
		Icons.create(tile, iconName, 15, C.coralSoft, UDim2.fromScale(0.5, 0.5), 8)
		leftPad = 48
	end

	local titleLbl = label({
		Position = UDim2.new(0, leftPad, 0, hasDesc and 10 or 0),
		Size = UDim2.new(1, -(leftPad + (reserveRight or 60)), 0, hasDesc and 18 or rowH),
		Text = tostring(name or ""),
		TextSize = 12,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
	}, row)

	local descLbl = nil
	if hasDesc then
		descLbl = label({
			Position = UDim2.new(0, leftPad, 0, 30),
			Size = UDim2.new(1, -(leftPad + (reserveRight or 60)), 0, 15),
			Text = desc,
			TextSize = 9.8,
			Font = F.Regular,
			TextColor3 = C.textMuted,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 7,
		}, row)
	end

	hit.MouseEnter:Connect(function()
		tween(row, T.Fast, { BackgroundColor3 = C.cardHover })
		tween(rowStroke, T.Fast, { Color = C.border, Transparency = 0.15 })
	end)
	hit.MouseLeave:Connect(function()
		tween(row, T.Fast, { BackgroundColor3 = C.cardInner })
		tween(rowStroke, T.Fast, { Color = C.borderSoft, Transparency = 0.25 })
	end)

	return row, hit, titleLbl, descLbl, rowStroke
end

local function registerControl(sec, cfg, obj, row, titleLbl, descLbl)
	local listeners = {}
	obj.Instance = row
	obj._flag = cfg.Flag
	if type(obj.GetValue) == "function" then
		obj._default = obj:GetValue()
	end

	function obj:_emit(val)
		for _, fn in ipairs(listeners) do
			safeCall(fn, val)
		end
		if cfg.Flag then
			sec.Window:_emitFlag(cfg.Flag, val)
		end
	end

	function obj:OnChanged(fn)
		if type(fn) == "function" then
			table.insert(listeners, fn)
		end
		return self
	end

	function obj:Reset(silent)
		if type(self.SetValue) == "function" and self._default ~= nil then
			self:SetValue(self._default, silent)
		end
	end

	function obj:SetName(text)
		if titleLbl then
			titleLbl.Text = tostring(text)
		end
	end

	function obj:SetDescription(text)
		if descLbl then
			descLbl.Text = tostring(text)
		end
	end

	function obj:SetVisible(v)
		row.Visible = v == true
	end

	if cfg.Flag then
		sec.Window.Flags[cfg.Flag] = obj
	end
	if cfg.Name then
		sec.Window:_registerSearch(obj.Type or "Control", cfg.Name, sec.Page.Title, sec.Page)
	end
	return obj
end

function Elements.Toggle(sec, cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or (cfg or {})
	local C = sec.Window.Colors
	local value = cfg.Default == true
	local activeCol = cfg.Accent == "violet" and C.violet
		or (cfg.Accent == "cream" and C.cream)
		or (cfg.Accent == "green" and C.green)
		or C.coral

	local row, hit, tLbl, dLbl = createRow(sec, cfg.Name or "Toggle", cfg.Description, 58, cfg.Icon)

	local track = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		BackgroundColor3 = value and activeCol or C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, row)
	corner(track, 999)
	local tStroke = stroke(track, value and activeCol or C.border, 1, 0.25)

	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, value and 21 or 3, 0.5, 0),
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = (value and cfg.Accent == "cream") and C.creamDark or C.white,
		BorderSizePixel = 0,
		ZIndex = 9,
	}, track)
	corner(knob, 999)

	local obj = { Type = "Toggle" }
	function obj:GetValue()
		return value
	end
	function obj:SetValue(nv, silent)
		local b = nv == true
		if b == value then
			return
		end
		value = b
		tween(track, T.Fast, { BackgroundColor3 = value and activeCol or C.searchBg })
		tween(tStroke, T.Fast, { Color = value and activeCol or C.border })
		if sec.Window._animations ~= false then
			tween(knob, T.Press, { Size = UDim2.fromOffset(21, 15) })
			task.delay(0.08, function()
				if knob and knob.Parent then
					tween(knob, T.Spring, { Size = UDim2.fromOffset(16, 16) })
				end
			end)
		end
		tween(knob, T.Spring, {
			Position = UDim2.new(0, value and 21 or 3, 0.5, 0),
			BackgroundColor3 = (value and cfg.Accent == "cream") and C.creamDark or C.white,
		})
		if silent ~= true then
			safeCall(cfg.Callback, value)
			obj:_emit(value)
		end
	end

	hit.MouseButton1Click:Connect(function()
		Util.playSound("toggle")
		obj:SetValue(not value, false)
	end)

	return registerControl(sec, cfg, obj, row, tLbl, dLbl)
end

function Elements.Checkbox(sec, cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or (cfg or {})
	local C = sec.Window.Colors
	local value = cfg.Default == true
	local activeCol = cfg.Accent == "violet" and C.violet or C.coral

	local row, hit, tLbl, dLbl = createRow(sec, cfg.Name or "Checkbox", cfg.Description, 46, cfg.Icon)

	local box = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -13, 0.5, 0),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = value and activeCol or C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, row)
	corner(box, 6)
	local bStroke = stroke(box, value and activeCol or C.border, 1.1)
	local tick = Icons.create(box, "check", 12, C.white, UDim2.fromScale(0.5, 0.5), 9)
	tick.holder.Visible = value

	local obj = { Type = "Checkbox" }
	function obj:GetValue()
		return value
	end
	function obj:SetValue(nv, silent)
		local b = nv == true
		if b == value then
			return
		end
		value = b
		tween(box, T.Fast, { BackgroundColor3 = value and activeCol or C.searchBg })
		tween(bStroke, T.Fast, { Color = value and activeCol or C.border })
		tick.holder.Visible = value
		if silent ~= true then
			safeCall(cfg.Callback, value)
			obj:_emit(value)
		end
	end

	hit.MouseButton1Click:Connect(function()
		Util.playSound("toggle")
		obj:SetValue(not value, false)
	end)

	return registerControl(sec, cfg, obj, row, tLbl, dLbl)
end

function Elements.Button(sec, cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or (cfg or {})
	local C = sec.Window.Colors
	local btnTxt = tostring(cfg.ButtonText or "Run")
	local style = string.lower(tostring(cfg.Style or "coral"))
	local btnW = math.clamp(math.floor(#btnTxt * 6.5 + 24), 56, 128)

	local row, hit, tLbl, dLbl = createRow(sec, cfg.Name or "Button", cfg.Description, btnW + 34, cfg.Icon)

	local bgCol = style == "cream" and C.cream
		or (style == "violet" and C.violet)
		or (style == "dark" and C.searchBg)
		or C.coral
	local txtCol = style == "cream" and C.creamDark or C.white

	-- Button geometry: a soft 10px rectangle reads more modern than the old
	-- full-round pill, and the extra height gives the label room to breathe.
	local pill = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(btnW + 8, 28),
		BackgroundColor3 = bgCol,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, row)
	corner(pill, 10)
	if style == "dark" then
		stroke(pill, C.border, 1, 0.35)
	else
		-- A faint inner sheen makes the filled variants feel raised instead of flat.
		local sheen = create("Frame", {
			Size = UDim2.new(1, 0, 0.5, 0),
			BackgroundColor3 = C.white,
			BackgroundTransparency = 0.88,
			BorderSizePixel = 0,
			ZIndex = 9,
		}, pill)
		corner(sheen, 10)
	end
	local pillSc = create("UIScale", { Scale = 1 }, pill)
	label({
		Size = UDim2.fromScale(1, 1),
		Text = btnTxt,
		TextSize = 10.5,
		Font = F.Bold,
		TextColor3 = txtCol,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 9,
	}, pill)

	local obj = { Type = "Button" }
	function obj:Fire()
		safeCall(cfg.Callback)
	end

	hit.MouseButton1Down:Connect(function()
		tween(pillSc, T.Press, { Scale = 0.91 })
	end)
	hit.MouseButton1Up:Connect(function()
		tween(pillSc, T.Spring, { Scale = 1 })
	end)
	hit.MouseButton1Click:Connect(function()
		Util.playSound("click")
		obj:Fire()
	end)

	return registerControl(sec, cfg, obj, row, tLbl, dLbl)
end

function Elements.Slider(sec, cfg)
	cfg = cfg or {}
	local C = sec.Window.Colors
	local minV = tonumber(cfg.Min) or 0
	local maxV = tonumber(cfg.Max) or 100
	local step = tonumber(cfg.Step) or 1
	local suffix = tostring(cfg.Suffix or "")
	local value = math.clamp(tonumber(cfg.Default) or minV, minV, maxV)

	local row, _, tLbl = createRow(sec, cfg.Name or "Slider", nil, 72, cfg.Icon, 56)
	tLbl.Position = UDim2.new(0, cfg.Icon and 44 or 12, 0, 8)
	tLbl.Size = UDim2.new(1, -110, 0, 17)

	local function fmt(v)
		if step < 1 then
			return string.format("%.1f%s", v, suffix)
		end
		return string.format("%d%s", math.floor(v + 0.5), suffix)
	end

	local valBadge = create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 8),
		Size = UDim2.fromOffset(52, 18),
		BackgroundColor3 = C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, row)
	corner(valBadge, 999)
	local valLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = fmt(value),
		TextSize = 9.5,
		Font = F.Bold,
		TextColor3 = C.cream,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 9,
	}, valBadge)

	local barLeft = cfg.Icon and 44 or 12
	local bar = create("TextButton", {
		Position = UDim2.new(0, barLeft, 0, 36),
		Size = UDim2.new(1, -(barLeft + 12), 0, 7),
		BackgroundColor3 = C.searchBg,
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		ZIndex = 8,
	}, row)
	corner(bar, 999)

	local initFrac = (maxV > minV) and ((value - minV) / (maxV - minV)) or 0
	local fill = create("Frame", {
		Size = UDim2.fromScale(initFrac, 1),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 9,
	}, bar)
	corner(fill, 999)
	gradient(fill, 0, {
		ColorSequenceKeypoint.new(0, C.coralDeep),
		ColorSequenceKeypoint.new(1, C.coralSoft),
	})

	local thumb = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(initFrac, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = C.white,
		BorderSizePixel = 0,
		ZIndex = 10,
	}, bar)
	corner(thumb, 999)
	stroke(thumb, C.coral, 2)
	local thumbSc = create("UIScale", { Scale = 1 }, thumb)

	local obj = { Type = "Slider" }
	function obj:GetValue()
		return value
	end
	function obj:SetValue(nv, silent)
		local snapped = math.floor((math.clamp(tonumber(nv) or minV, minV, maxV) - minV) / step + 0.5) * step + minV
		snapped = math.clamp(snapped, minV, maxV)
		if math.abs(snapped - value) < 1e-6 and silent ~= false then
			return
		end
		value = snapped
		local frac = (maxV > minV) and ((value - minV) / (maxV - minV)) or 0
		valLbl.Text = fmt(value)
		valBadge.Size = UDim2.fromOffset(math.clamp(#valLbl.Text * 6.4 + 14, 42, 86), 18)
		local ti = sec.Window._animations ~= false and T.Drag or nil
		tween(fill, ti, { Size = UDim2.fromScale(frac, 1) })
		tween(thumb, ti, { Position = UDim2.fromScale(frac, 0.5) })
		if silent ~= true then
			safeCall(cfg.Callback, value)
			obj:_emit(value)
		end
	end

	local dragging = false
	local function applyX(px)
		local aw = bar.AbsoluteSize.X
		if aw <= 1 then
			return
		end
		local frac = math.clamp((px - bar.AbsolutePosition.X) / aw, 0, 1)
		obj:SetValue(minV + frac * (maxV - minV), false)
	end
	bar.MouseEnter:Connect(function()
		if sec.Window._animations ~= false then
			tween(thumbSc, T.Fast, { Scale = 1.16 })
		end
	end)
	bar.MouseLeave:Connect(function()
		if not dragging then
			tween(thumbSc, T.Fast, { Scale = 1 })
		end
	end)
	bar.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			if sec.Window._animations ~= false then
				tween(thumbSc, T.Fast, { Scale = 1.24 })
			end
			applyX(inp.Position.X)
		end
	end)
	sec.Window.maid:Give(UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			applyX(inp.Position.X)
		end
	end))
	sec.Window.maid:Give(UserInputService.InputEnded:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			tween(thumbSc, T.Fast, { Scale = 1 })
		end
	end))

	return registerControl(sec, cfg, obj, row, tLbl)
end

function Elements.Dropdown(sec, cfg)
	cfg = cfg or {}
	local C = sec.Window.Colors
	local options = type(cfg.Options) == "table" and table.clone(cfg.Options) or {}
	local multi = cfg.Multi == true
	local open = false
	local value = multi and (type(cfg.Default) == "table" and table.clone(cfg.Default) or {})
		or (cfg.Default ~= nil and cfg.Default or options[1])

	local wrap = create("Frame", {
		Name = "Dropdown_" .. tostring(cfg.Name or "Select"),
		LayoutOrder = nextOrder(sec),
		Size = UDim2.new(1, 0, 0, 42),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, sec.Body)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, wrap)

	local header = create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = C.cardInner,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, wrap)
	corner(header, 13)
	stroke(header, C.borderSoft, 1, 0.25)

	local hit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 7,
	}, header)

	local tLbl = label({
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(0.48, -12, 1, 0),
		Text = tostring(cfg.Name or "Dropdown"),
		TextSize = 11.5,
		Font = F.Bold,
		TextColor3 = C.text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 7,
	}, header)

	local function summary()
		if multi then
			if #value == 0 then
				return "None"
			elseif #value <= 2 then
				return table.concat(value, ", ")
			end
			return tostring(#value) .. " selected"
		end
		return value ~= nil and tostring(value) or "Select..."
	end

	local selPill = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(136, 25),
		BackgroundColor3 = C.searchBg,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, header)
	corner(selPill, 9)
	local selLbl = label({
		Position = UDim2.fromOffset(9, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Text = summary(),
		TextSize = 9.8,
		Font = F.Medium,
		TextColor3 = C.textSoft,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 9,
	}, selPill)
	local chev = Icons.create(selPill, "chevdown", 10, C.textMuted, UDim2.new(1, -10, 0.5, 0), 9)

	local list = create("Frame", {
		Name = "List",
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardInner,
		Visible = false,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, wrap)
	corner(list, 11)
	stroke(list, C.border, 1, 0.2)
	Util.padding(list, 5, 5, 5, 5)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, list)

	local obj = { Type = "Dropdown" }
	local function isSelected(opt)
		if multi then
			for _, v in ipairs(value) do
				if v == opt then
					return true
				end
			end
			return false
		end
		return value == opt
	end

	local function rebuildList()
		for _, ch in ipairs(list:GetChildren()) do
			if ch:IsA("TextButton") then
				ch:Destroy()
			end
		end
		for i, opt in ipairs(options) do
			local active = isSelected(opt)
			local item = create("TextButton", {
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 27),
				BackgroundColor3 = active and C.coral or C.searchBg,
				BackgroundTransparency = active and 0.15 or 0.55,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				ZIndex = 9,
			}, list)
			corner(item, 8)
			label({
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -28, 1, 0),
				Text = tostring(opt),
				TextSize = 10.5,
				Font = active and F.Bold or F.Medium,
				TextColor3 = active and C.white or C.textSoft,
				ZIndex = 10,
			}, item)
			if active then
				Icons.create(item, "check", 10, C.white, UDim2.new(1, -12, 0.5, 0), 10)
			end
			item.MouseButton1Click:Connect(function()
				Util.playSound("click")
				if multi then
					local found = nil
					for idx, v in ipairs(value) do
						if v == opt then
							found = idx
							break
						end
					end
					if found then
						table.remove(value, found)
					else
						table.insert(value, opt)
					end
					selLbl.Text = summary()
					rebuildList()
					safeCall(cfg.Callback, table.clone(value))
					obj:_emit(table.clone(value))
				else
					value = opt
					selLbl.Text = summary()
					open = false
					list.Visible = false
					tween(chev.holder, T.Fast, { Rotation = 0 })
					rebuildList()
					safeCall(cfg.Callback, value)
					obj:_emit(value)
				end
			end)
		end
	end

	function obj:GetValue()
		return multi and table.clone(value) or value
	end
	function obj:SetValue(nv, silent)
		value = multi and (type(nv) == "table" and table.clone(nv) or {}) or nv
		selLbl.Text = summary()
		rebuildList()
		if silent ~= true then
			safeCall(cfg.Callback, self:GetValue())
			obj:_emit(self:GetValue())
		end
	end
	function obj:Refresh(newOpts)
		options = type(newOpts) == "table" and table.clone(newOpts) or {}
		rebuildList()
	end

	local listSc = create("UIScale", { Scale = 1 }, list)
	hit.MouseButton1Click:Connect(function()
		Util.playSound("click")
		open = not open
		list.Visible = open
		if open and sec.Window._animations ~= false then
			listSc.Scale = 0.96
			tween(listSc, T.Smooth, { Scale = 1 })
		else
			listSc.Scale = 1
		end
		tween(chev.holder, T.Smooth, { Rotation = open and 180 or 0 })
	end)

	rebuildList()
	return registerControl(sec, cfg, obj, wrap, tLbl)
end

function Elements.Input(sec, cfg)
	cfg = cfg or {}
	local C = sec.Window.Colors
	local value = tostring(cfg.Default or "")

	local row, _, tLbl, dLbl = createRow(sec, cfg.Name or "Input", cfg.Description, 146, cfg.Icon)

	local well = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(132, 26),
		BackgroundColor3 = C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, row)
	corner(well, 9)
	local wStroke = stroke(well, C.borderSoft, 1)

	local box = create("TextBox", {
		Position = UDim2.fromOffset(9, 0),
		Size = UDim2.new(1, -18, 1, 0),
		BackgroundTransparency = 1,
		Text = value,
		PlaceholderText = tostring(cfg.Placeholder or "Type..."),
		PlaceholderColor3 = C.textDim,
		TextColor3 = C.text,
		TextSize = 10,
		Font = F.Medium,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 9,
	}, well)

	local obj = { Type = "Input" }
	function obj:GetValue()
		return value
	end
	function obj:SetValue(nv, silent)
		value = tostring(nv or "")
		box.Text = value
		if silent ~= true then
			safeCall(cfg.Callback, value)
			obj:_emit(value)
		end
	end

	box.Focused:Connect(function()
		tween(wStroke, T.Fast, { Color = C.coral })
	end)
	box.FocusLost:Connect(function()
		tween(wStroke, T.Fast, { Color = C.borderSoft })
		if box.Text ~= value then
			obj:SetValue(box.Text, false)
		end
	end)

	return registerControl(sec, cfg, obj, row, tLbl, dLbl)
end

function Elements.Keybind(sec, cfg)
	cfg = cfg or {}
	local C = sec.Window.Colors
	local key = cfg.Default or Enum.KeyCode.F
	local listening = false

	local row, _, tLbl, dLbl = createRow(sec, cfg.Name or "Keybind", cfg.Description, 92, cfg.Icon)

	local btn = create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(math.clamp(#key.Name * 6.2 + 22, 46, 96), 24),
		BackgroundColor3 = C.searchBg,
		AutoButtonColor = false,
		Text = key.Name,
		TextSize = 9.8,
		Font = F.Mono,
		TextColor3 = C.cream,
		TextXAlignment = Enum.TextXAlignment.Center,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, row)
	corner(btn, 8)
	local bStroke = stroke(btn, C.border, 1)

	local obj = { Type = "Keybind" }
	function obj:GetValue()
		return key
	end
	function obj:SetValue(kc, silent)
		if typeof(kc) == "EnumItem" then
			key = kc
			btn.Text = key.Name
			btn.Size = UDim2.fromOffset(math.clamp(#key.Name * 6.2 + 18, 48, 96), 24)
			if silent ~= true then
				obj:_emit(key)
			end
		end
	end

	btn.MouseButton1Click:Connect(function()
		listening = true
		btn.Text = "..."
		tween(bStroke, T.Fast, { Color = C.coral })
	end)
	sec.Window.maid:Give(UserInputService.InputBegan:Connect(function(inp, processed)
		if listening and inp.UserInputType == Enum.UserInputType.Keyboard then
			listening = false
			tween(bStroke, T.Fast, { Color = C.border })
			if inp.KeyCode ~= Enum.KeyCode.Escape then
				obj:SetValue(inp.KeyCode, false)
			else
				btn.Text = key.Name
			end
		elseif not processed and not listening and inp.KeyCode == key then
			safeCall(cfg.Callback, key)
		end
	end))

	return registerControl(sec, cfg, obj, row, tLbl, dLbl)
end

function Elements.StatusBadge(sec, cfg)
	cfg = type(cfg) == "string" and { Name = cfg } or (cfg or {})
	local C = sec.Window.Colors
	local stText = tostring(cfg.Status or "Active")
	local toneMap = {
		green = C.green,
		coral = C.coral,
		cream = C.cream,
		violet = C.violet,
		blue = C.blue,
		amber = C.amber,
		red = C.red,
	}
	local dotCol = toneMap[string.lower(tostring(cfg.Tone or "green"))] or C.green
	local pw = math.clamp(#stText * 6.2 + 28, 60, 140)

	local row, _, tLbl, dLbl = createRow(sec, cfg.Name or "Status", cfg.Description, pw + 22, cfg.Icon)

	local pill = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(pw, 23),
		BackgroundColor3 = C.searchBg,
		BorderSizePixel = 0,
		ZIndex = 8,
	}, row)
	corner(pill, 999)
	stroke(pill, dotCol, 1, 0.55)

	local dot = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 9, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = dotCol,
		BorderSizePixel = 0,
		ZIndex = 9,
	}, pill)
	corner(dot, 999)

	local pLbl = label({
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -26, 1, 0),
		Text = stText,
		TextSize = 9.5,
		Font = F.Bold,
		TextColor3 = C.textSoft,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 9,
	}, pill)

	local obj = { Type = "StatusBadge" }
	function obj:SetStatus(txt, tone)
		if txt ~= nil then
			stText = tostring(txt)
			pLbl.Text = stText
			pill.Size = UDim2.fromOffset(math.clamp(#stText * 6.2 + 28, 60, 140), 23)
		end
		if tone ~= nil then
			local nc = toneMap[string.lower(tostring(tone))] or C.green
			dot.BackgroundColor3 = nc
		end
		return self
	end
	function obj:GetValue()
		return stText
	end

	return registerControl(sec, cfg, obj, row, tLbl, dLbl)
end

function Elements.Label(sec, textOrCfg)
	local cfg = type(textOrCfg) == "string" and { Text = textOrCfg } or (textOrCfg or {})
	local C = sec.Window.Colors
	local row = create("Frame", {
		LayoutOrder = nextOrder(sec),
		Size = UDim2.new(1, 0, 0, 26),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, sec.Body)
	local lbl = label({
		Position = UDim2.fromOffset(4, 2),
		Size = UDim2.new(1, -8, 0, 20),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(cfg.Text or cfg.Name or ""),
		TextSize = 10.5,
		Font = F.Medium,
		TextColor3 = C.textMuted,
		TextWrapped = true,
		ZIndex = 6,
	}, row)
	local obj = { Type = "Label", Instance = row }
	function obj:SetText(t)
		lbl.Text = tostring(t)
	end
	return obj
end

function Elements.Paragraph(sec, cfg)
	cfg = cfg or {}
	local C = sec.Window.Colors
	local card = create("Frame", {
		LayoutOrder = nextOrder(sec),
		Size = UDim2.new(1, 0, 0, 56),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.cardInner,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, sec.Body)
	corner(card, 12)
	stroke(card, C.borderSoft, 1, 0.3)
	Util.padding(card, 10, 12, 10, 12)
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, card)
	local hLbl = label({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Text = tostring(cfg.Title or "Info"),
		TextSize = 11,
		Font = F.Bold,
		TextColor3 = C.cream,
		ZIndex = 7,
	}, card)
	local bLbl = label({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = tostring(cfg.Content or ""),
		TextSize = 10,
		Font = F.Regular,
		TextColor3 = C.textMuted,
		TextWrapped = true,
		ZIndex = 7,
	}, card)
	local obj = { Type = "Paragraph", Instance = card }
	function obj:SetContent(title, content)
		if title then
			hLbl.Text = tostring(title)
		end
		if content then
			bLbl.Text = tostring(content)
		end
	end
	return obj
end

return Elements
