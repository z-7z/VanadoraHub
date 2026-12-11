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
local Players = __vh_service("Players")
local RunService = __vh_service("RunService")
local SoundService = __vh_service("SoundService")
local TweenService = __vh_service("TweenService")

local Util = {}

function Util.create(className, props, parent)
	local inst = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			inst[k] = v
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

function Util.corner(parent, px)
	local c = Instance.new("UICorner")
	if px and px >= 900 then
		c.CornerRadius = UDim.new(0.5, 0)
	else
		c.CornerRadius = UDim.new(0, px or 8)
	end
	c.Parent = parent
	return c
end

function Util.stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(255, 255, 255)
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

-- A 1px highlight along the top inner edge. This is what separates a card that
-- looks drawn from one that looks lit: the border reads as a real bevel catching
-- light from above, instead of a uniform outline sitting on a flat fill.
function Util.topEdge(parent, color, transparency, inset)
	local line = Instance.new("Frame")
	line.Name = "TopEdge"
	line.BorderSizePixel = 0
	line.BackgroundColor3 = color or Color3.fromRGB(255, 255, 255)
	line.BackgroundTransparency = transparency or 0.86
	line.AnchorPoint = Vector2.new(0, 0)
	line.Position = UDim2.fromOffset(inset or 1, inset or 1)
	line.Size = UDim2.new(1, -2 * (inset or 1), 0, 1)
	line.ZIndex = (parent.ZIndex or 1) + 1
	line.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = line
	return line
end

function Util.padding(parent, top, right, bottom, left)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top or 0)
	p.PaddingRight = UDim.new(0, right or top or 0)
	p.PaddingBottom = UDim.new(0, bottom or top or 0)
	p.PaddingLeft = UDim.new(0, left or right or top or 0)
	p.Parent = parent
	return p
end

function Util.gradient(parent, rotation, keypoints, transKeypoints)
	local g = Instance.new("UIGradient")
	g.Rotation = rotation or 90
	if keypoints then
		if typeof(keypoints) == "ColorSequence" then
			g.Color = keypoints
		else
			g.Color = ColorSequence.new(keypoints)
		end
	end
	if transKeypoints then
		if typeof(transKeypoints) == "NumberSequence" then
			g.Transparency = transKeypoints
		else
			g.Transparency = NumberSequence.new(transKeypoints)
		end
	end
	g.Parent = parent
	return g
end

function Util.label(props, parent)
	local defaults = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = "",
	}
	if props then
		for k, v in pairs(props) do
			defaults[k] = v
		end
	end
	return Util.create("TextLabel", defaults, parent)
end

local _activeTweens = setmetatable({}, { __mode = "k" })

local function _goalSig(goal)
	local keys = {}
	for k in pairs(goal) do
		table.insert(keys, tostring(k))
	end
	if #keys == 1 then
		return keys[1]
	end
	table.sort(keys)
	return table.concat(keys, "|")
end

local _tweenSpeed = 1.0

function Util.setTweenSpeed(mult)
	_tweenSpeed = math.clamp(tonumber(mult) or 1.0, 0.4, 3.0)
	return _tweenSpeed
end

function Util.getTweenSpeed()
	return _tweenSpeed
end

function Util.scaleTweenInfo(info)
	if not info or math.abs(_tweenSpeed - 1.0) < 0.001 then
		return info
	end
	local ok, scaled = pcall(function()
		return TweenInfo.new(
			math.max(0.02, info.Time / _tweenSpeed),
			info.EasingStyle,
			info.EasingDirection,
			info.RepeatCount,
			info.Reverses,
			info.DelayTime / _tweenSpeed
		)
	end)
	return ok and scaled or info
end

function Util.colorToHex(col)
	if typeof(col) ~= "Color3" then
		return "ffffff"
	end
	local r = math.clamp(math.floor(col.R * 255 + 0.5), 0, 255)
	local g = math.clamp(math.floor(col.G * 255 + 0.5), 0, 255)
	local b = math.clamp(math.floor(col.B * 255 + 0.5), 0, 255)
	return string.format("%02x%02x%02x", r, g, b)
end

function Util.parseHexColor(str)
	if typeof(str) == "Color3" then
		return str
	end
	if type(str) ~= "string" then
		return nil
	end
	local clean = str:gsub("^%s+", ""):gsub("%s+$", ""):gsub("^#", "")
	if #clean == 3 and clean:match("^[0-9a-fA-F]+$") then
		clean = clean:sub(1, 1):rep(2) .. clean:sub(2, 2):rep(2) .. clean:sub(3, 3):rep(2)
	end
	if #clean ~= 6 or not clean:match("^[0-9a-fA-F]+$") then
		return nil
	end
	local r = tonumber(clean:sub(1, 2), 16)
	local g = tonumber(clean:sub(3, 4), 16)
	local b = tonumber(clean:sub(5, 6), 16)
	if not r or not g or not b then
		return nil
	end
	return Color3.fromRGB(r, g, b)
end

function Util.colorDist(a, b)
	local dr = a.R - b.R
	local dg = a.G - b.G
	local db = a.B - b.B
	return dr * dr + dg * dg + db * db
end

function Util.tween(target, info, goal)
	if not target or not goal then
		return nil
	end
	local bucket = _activeTweens[target]
	local sig = _goalSig(goal)
	if bucket and bucket[sig] then
		pcall(function()
			bucket[sig]:Cancel()
		end)
		bucket[sig] = nil
	end
	if not info then
		for k, v in pairs(goal) do
			pcall(function()
				target[k] = v
			end)
		end
		return nil
	end
	local useInfo = Util.scaleTweenInfo(info)
	local ok, tw = pcall(TweenService.Create, TweenService, target, useInfo, goal)
	if ok and tw then
		if not bucket then
			bucket = {}
			_activeTweens[target] = bucket
		end
		bucket[sig] = tw
		tw:Play()
		return tw
	end
	return nil
end

function Util.addFeatheredGlow(parent, name, pos, maxW, maxH, color, layers, outerTrans, innerTrans, zIndex)
	local wrap = Util.create("Frame", {
		Name = name or "Glow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = pos or UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(maxW, maxH),
		BackgroundTransparency = 1,
		ZIndex = zIndex or 1,
	}, parent)
	local count = math.max(8, (layers or 6) * 2)
	local oT = math.clamp(outerTrans or 0.96, 0.5, 0.995)
	local iT = math.clamp(innerTrans or 0.82, 0.3, 0.99)
	local perLayerPeak = 1 - ((1 - iT) / (count * 0.42))
	perLayerPeak = math.clamp(perLayerPeak, 0.84, 0.992)
	for i = 0, count - 1 do
		local u = i / (count - 1)
		local frac = 1 - u * 0.78
		local ring = Util.create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(maxW * frac, maxH * frac),
			BackgroundColor3 = color,
			BackgroundTransparency = oT + (perLayerPeak - oT) * (u ^ 1.15),
			BorderSizePixel = 0,
			ZIndex = zIndex or 1,
		}, wrap)
		Util.corner(ring, 999)
	end
	return wrap
end

function Util.addDashedOutline(parent, size, radius, color, dashLen, gapLen, thickness, trans, zIndex)
	local wrap = Util.create("Frame", {
		Name = "DashedOutline",
		Size = size or UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = zIndex or 1,
	}, parent)
	local w = size.X.Offset
	local h = size.Y.Offset
	local r = math.min(radius or 10, w * 0.4, h * 0.4)
	local dl = dashLen or 5
	local gl = gapLen or 4
	local th = thickness or 1.2
	local tr = trans or 0.45

	local function put(x, y, dw, dh, rot)
		local d = Util.create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(dw, dh),
			Rotation = rot or 0,
			BackgroundColor3 = color,
			BackgroundTransparency = tr,
			BorderSizePixel = 0,
			ZIndex = zIndex or 1,
		}, wrap)
		Util.corner(d, 99)
	end

	local step = dl + gl
	local x = r + dl * 0.5
	while x <= w - r - dl * 0.3 do
		put(x, th * 0.5, dl, th, 0)
		put(x, h - th * 0.5, dl, th, 0)
		x += step
	end
	local y = r + dl * 0.5
	while y <= h - r - dl * 0.3 do
		put(th * 0.5, y, th, dl, 0)
		put(w - th * 0.5, y, th, dl, 0)
		y += step
	end
	local corners = {
		{ r, r, 200, 250 },
		{ w - r, r, 290, 340 },
		{ w - r, h - r, 20, 70 },
		{ r, h - r, 110, 160 },
	}
	for _, c in ipairs(corners) do
		local mid = math.rad((c[3] + c[4]) * 0.5)
		put(c[1] + math.cos(mid) * r, c[2] + math.sin(mid) * r, math.max(3, dl * 0.8), th, (c[3] + c[4]) * 0.5 + 90)
	end
	return wrap
end

function Util.copyToClipboard(text)
	local str = tostring(text or "")
	if type(setclipboard) == "function" then
		return pcall(setclipboard, str)
	elseif type(toclipboard) == "function" then
		return pcall(toclipboard, str)
	elseif type(Clipboard) == "table" and type(Clipboard.set) == "function" then
		return pcall(Clipboard.set, str)
	end
	return false
end

function Util.getExecutorName()
	if type(identifyexecutor) == "function" then
		local ok, name = pcall(identifyexecutor)
		if ok and name and tostring(name) ~= "" then
			return tostring(name)
		end
	elseif type(getexecutorname) == "function" then
		local ok, name = pcall(getexecutorname)
		if ok and name and tostring(name) ~= "" then
			return tostring(name)
		end
	end
	local studio = false
	pcall(function()
		studio = RunService:IsStudio()
	end)
	return studio and "Roblox Studio" or "Executor"
end

function Util.getGuiParent()
	local parent = nil
	pcall(function()
		if type(gethui) == "function" then
			parent = gethui()
		end
	end)
	if parent then
		return parent
	end
	local lp = Players.LocalPlayer
	if lp then
		return lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui")
	end
	pcall(function()
		parent = game:GetService("CoreGui")
	end)
	return parent
end

function Util.safeCall(fn, ...)
	if type(fn) ~= "function" then
		return
	end
	local args = table.pack(...)
	task.spawn(function()
		local ok, err = pcall(fn, table.unpack(args, 1, args.n))
		if not ok then
			warn("[VanadoraHub] " .. tostring(err))
		end
	end)
end

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ _conns = {} }, Signal)
end

function Signal:Connect(fn)
	local c = { Connected = true, _fn = fn }
	function c:Disconnect()
		self.Connected = false
	end
	table.insert(self._conns, c)
	return c
end

function Signal:Fire(...)
	local snap = {}
	for _, c in ipairs(self._conns) do
		if c.Connected then
			table.insert(snap, c)
		end
	end
	for _, c in ipairs(snap) do
		if c.Connected then
			Util.safeCall(c._fn, ...)
		end
	end
end

function Signal:Destroy()
	for _, c in ipairs(self._conns) do
		c.Connected = false
	end
	table.clear(self._conns)
end

Util.Signal = Signal

local Maid = {}
Maid.__index = Maid

function Maid.new()
	return setmetatable({ _tasks = {} }, Maid)
end

function Maid:Give(taskItem)
	if taskItem ~= nil then
		table.insert(self._tasks, taskItem)
	end
	return taskItem
end

function Maid:Destroy()
	for i = #self._tasks, 1, -1 do
		local item = self._tasks[i]
		self._tasks[i] = nil
		local t = type(item)
		if t == "function" then
			pcall(item)
		elseif typeof(item) == "RBXScriptConnection" then
			pcall(item.Disconnect, item)
		elseif typeof(item) == "Instance" then
			pcall(item.Destroy, item)
		elseif t == "table" then
			if type(item.Disconnect) == "function" then
				pcall(item.Disconnect, item)
			elseif type(item.Destroy) == "function" then
				pcall(item.Destroy, item)
			elseif type(item.Cancel) == "function" then
				pcall(item.Cancel, item)
			end
		end
	end
end

Util.Maid = Maid

local soundEnabled = true
local soundVolume = 0.45
local SOUND_IDS = {
	click = "rbxassetid://6895079853",
	hover = "rbxassetid://10066931761",
	toggle = "rbxassetid://6895079853",
	open = "rbxassetid://9119713951",
	notify = "rbxassetid://4590662766",
}

function Util.setSoundEnabled(v)
	soundEnabled = v == true
end

function Util.isSoundEnabled()
	return soundEnabled
end

function Util.setSoundVolume(v)
	soundVolume = math.clamp(tonumber(v) or 0.45, 0, 1)
end

function Util.playSound(name, pitch)
	if not soundEnabled or soundVolume <= 0 then
		return
	end
	local id = SOUND_IDS[name]
	if not id then
		return
	end
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = id
		s.Volume = soundVolume * (name == "hover" and 0.35 or 0.7)
		s.PlaybackSpeed = pitch or (name == "hover" and 1.25 or 1)
		s.Parent = SoundService
		s.Ended:Once(function()
			if s.Parent then
				s:Destroy()
			end
		end)
		task.delay(2, function()
			if s.Parent then
				s:Destroy()
			end
		end)
		s:Play()
	end)
end

local CACHE_DIR = "VanadoraHub_Cache"
local IMAGE_CACHE = {}
local IMAGE_PENDING = {}
local directUrlMode = false

local function getRequestFn()
	if type(request) == "function" then
		return request
	end
	if type(http_request) == "function" then
		return http_request
	end
	if type(syn) == "table" and type(syn.request) == "function" then
		return syn.request
	end
	if type(http) == "table" and type(http.request) == "function" then
		return http.request
	end
	if type(fluxus) == "table" and type(fluxus.request) == "function" then
		return fluxus.request
	end
	return nil
end

local function getCustomAssetFn()
	if type(getcustomasset) == "function" then
		return getcustomasset
	end
	if type(getsynasset) == "function" then
		return getsynasset
	end
	return nil
end

local function ensureCacheDir()
	if type(isfolder) == "function" and type(makefolder) == "function" then
		local ok, exists = pcall(isfolder, CACHE_DIR)
		if ok and not exists then
			pcall(makefolder, CACHE_DIR)
		end
		return true
	end
	return false
end

local function hashUrl(str)
	local h = 2166136261
	for i = 1, #str do
		h = bit32.bxor(h, string.byte(str, i))
		local lo = bit32.band(h, 0xFFFF)
		local hi = bit32.rshift(h, 16)
		h = bit32.band(lo * 16777619 + bit32.lshift(bit32.band(hi * 16777619, 0xFFFF), 16), 0xFFFFFFFF)
	end
	return string.format("%08x_%x", h, #str)
end

local function detectImageExt(bytes)
	if type(bytes) ~= "string" or #bytes < 64 then
		return nil
	end
	if string.sub(bytes, 1, 8) == "\137PNG\r\n\26\n" then
		return "png"
	end
	if string.byte(bytes, 1) == 0xFF and string.byte(bytes, 2) == 0xD8 and string.byte(bytes, 3) == 0xFF then
		return "jpg"
	end
	if string.sub(bytes, 1, 4) == "GIF8" then
		return "gif"
	end
	if string.sub(bytes, 1, 4) == "RIFF" and string.sub(bytes, 9, 12) == "WEBP" then
		return "webp"
	end
	return nil
end

local function withFandomOriginal(url)
	if not string.find(url, "static%.wikia%.nocookie%.net") then
		return nil
	end
	if string.find(url, "format=original", 1, true) then
		return nil
	end
	return url .. (string.find(url, "?", 1, true) and "&format=original" or "?format=original")
end

function Util.httpGet(url, headers)
	local req = getRequestFn()
	if req then
		local ok, res = pcall(req, {
			Url = url,
			Method = "GET",
			Headers = headers or {
				["User-Agent"] = "Mozilla/5.0",
				["Accept"] = "*/*",
			},
		})
		if ok and type(res) == "table" then
			local code = res.StatusCode or res.status_code or 200
			local body = res.Body or res.body
			if code >= 200 and code < 300 and type(body) == "string" and #body > 0 then
				return body
			end
		end
	end
	local okGet, body = pcall(function()
		return game:HttpGet(url, true)
	end)
	if okGet and type(body) == "string" and #body > 0 then
		return body
	end
	local okAsync, body2 = pcall(HttpService.GetAsync, HttpService, url, true)
	if okAsync and type(body2) == "string" and #body2 > 0 then
		return body2
	end
	return nil
end

function Util.httpRequest(opts)
	if type(opts) ~= "table" or type(opts.Url) ~= "string" then
		return false, 0, nil
	end
	local req = getRequestFn()
	if req then
		local ok, res = pcall(req, {
			Url = opts.Url,
			Method = string.upper(tostring(opts.Method or "GET")),
			Headers = opts.Headers or {},
			Body = opts.Body,
		})
		if ok and type(res) == "table" then
			local code = tonumber(res.StatusCode or res.status_code) or 0
			local body = res.Body or res.body or ""
			return (code >= 200 and code < 300), code, tostring(body)
		end
	end
	local m = string.upper(tostring(opts.Method or "GET"))
	if m == "GET" then
		local b = Util.httpGet(opts.Url, opts.Headers)
		if b ~= nil then
			return true, 200, b
		end
	elseif m == "POST" then
		local okPost, resBody = pcall(function()
			return HttpService:PostAsync(opts.Url, tostring(opts.Body or ""), Enum.HttpContentType.TextPlain, false, opts.Headers)
		end)
		if okPost then
			return true, 200, tostring(resBody or "")
		end
	end
	return false, 0, nil
end

function Util.connectWebSocket(url)
	if type(url) ~= "string" or url == "" then
		return nil
	end
	local candidates = {}
	if type(WebSocket) == "table" and type(WebSocket.connect) == "function" then
		table.insert(candidates, WebSocket.connect)
	end
	if type(syn) == "table" and type(syn.websocket) == "table" and type(syn.websocket.connect) == "function" then
		table.insert(candidates, syn.websocket.connect)
	end
	if type(fluxus) == "table" and type(fluxus.websocket) == "table" and type(fluxus.websocket.connect) == "function" then
		table.insert(candidates, fluxus.websocket.connect)
	end
	local okG, g = pcall(getgenv)
	if okG and type(g) == "table" and type(g.WebSocket) == "table" and type(g.WebSocket.connect) == "function" then
		table.insert(candidates, g.WebSocket.connect)
	end
	for _, fn in ipairs(candidates) do
		local ok, ws = pcall(fn, url)
		if ok and ws ~= nil then
			return ws
		end
	end
	return nil
end

function Util.readCacheFile(filename)
	if type(isfile) ~= "function" or type(readfile) ~= "function" then
		return nil
	end
	local path = CACHE_DIR .. "/" .. filename
	local okExists, exists = pcall(isfile, path)
	if not okExists or not exists then
		return nil
	end
	local okRead, content = pcall(readfile, path)
	if okRead and type(content) == "string" and #content > 0 then
		return content
	end
	return nil
end

function Util.writeCacheFile(filename, content)
	if type(writefile) ~= "function" or type(content) ~= "string" then
		return false
	end
	ensureCacheDir()
	return pcall(writefile, CACHE_DIR .. "/" .. filename, content)
end

function Util.setDirectUrlMode(enabled)
	directUrlMode = enabled == true
end

function Util.clearImageCache()
	table.clear(IMAGE_CACHE)
	if type(isfolder) == "function" and type(listfiles) == "function" and type(delfile) == "function" then
		local ok, exists = pcall(isfolder, CACHE_DIR)
		if ok and exists then
			local okList, files = pcall(listfiles, CACHE_DIR)
			if okList and type(files) == "table" then
				for _, fp in ipairs(files) do
					pcall(delfile, fp)
				end
			end
		end
	end
end

local function assignImage(imgLabel, assetId, fadeInfo, targetTrans)
	if not imgLabel or not imgLabel.Parent then
		return
	end
	local goal = targetTrans or 0
	pcall(function()
		imgLabel.Image = assetId
	end)
	if fadeInfo then
		local tw = Util.tween(imgLabel, fadeInfo, { ImageTransparency = goal })
		if not tw then
			pcall(function()
				imgLabel.ImageTransparency = goal
			end)
		end
	else
		pcall(function()
			imgLabel.ImageTransparency = goal
		end)
	end
end

function Util.resolveImageAsync(url, callback)
	if type(url) ~= "string" or url == "" then
		return
	end
	local cached = IMAGE_CACHE[url]
	if cached then
		callback(cached)
		return
	end
	local toAsset = getCustomAssetFn()
	if directUrlMode or not toAsset or type(writefile) ~= "function" then
		IMAGE_CACHE[url] = url
		callback(url)
		return
	end

	local key = hashUrl(url)
	if type(isfile) == "function" then
		for _, ext in ipairs({ "png", "jpg", "webp", "gif" }) do
			local fp = CACHE_DIR .. "/" .. key .. "." .. ext
			local okE, exists = pcall(isfile, fp)
			if okE and exists then
				local okA, asset = pcall(toAsset, fp)
				if okA and type(asset) == "string" and asset ~= "" then
					IMAGE_CACHE[url] = asset
					callback(asset)
					return
				end
			end
		end
	end

	if IMAGE_PENDING[url] then
		table.insert(IMAGE_PENDING[url], callback)
		return
	end
	IMAGE_PENDING[url] = { callback }

	task.spawn(function()
		local headers = {
			["User-Agent"] = "Mozilla/5.0",
			["Accept"] = "image/png,image/jpeg,image/*;q=0.8",
		}
		local fetchUrl = withFandomOriginal(url) or url
		local bytes = Util.httpGet(fetchUrl, headers)
		local ext = detectImageExt(bytes)
		if (not ext or ext == "webp") and fetchUrl ~= url then
			local b2 = Util.httpGet(url, headers)
			local e2 = detectImageExt(b2)
			if e2 and (not ext or e2 ~= "webp") then
				bytes, ext = b2, e2
			end
		end
		local resolved = url
		if bytes and ext then
			ensureCacheDir()
			local fp = CACHE_DIR .. "/" .. key .. "." .. ext
			local okW = pcall(writefile, fp, bytes)
			if okW then
				local okA, asset = pcall(toAsset, fp)
				if okA and type(asset) == "string" and asset ~= "" then
					resolved = asset
				end
			end
		end
		IMAGE_CACHE[url] = resolved
		local waiters = IMAGE_PENDING[url]
		IMAGE_PENDING[url] = nil
		if waiters then
			for _, fn in ipairs(waiters) do
				pcall(fn, resolved)
			end
		end
	end)
end

function Util.applyImage(imgLabel, src, fadeIn, targetTrans)
	if not imgLabel or src == nil then
		return
	end
	local goal = targetTrans or 0
	if type(src) == "number" then
		assignImage(imgLabel, "rbxassetid://" .. tostring(src), nil, goal)
		return
	end
	local str = tostring(src)
	if str == "" then
		return
	end
	if string.match(str, "^%d+$") then
		assignImage(imgLabel, "rbxassetid://" .. str, nil, goal)
		return
	end
	if not string.match(str, "^https?://") then
		assignImage(imgLabel, str, nil, goal)
		return
	end
	local cached = IMAGE_CACHE[str]
	if cached then
		assignImage(imgLabel, cached, nil, goal)
		return
	end
	local fadeInfo = fadeIn and TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) or nil
	if fadeInfo then
		pcall(function()
			imgLabel.ImageTransparency = 1
		end)
	end
	Util.resolveImageAsync(str, function(resolved)
		assignImage(imgLabel, resolved, fadeInfo, goal)
	end)
end

function Util.preloadImages(urls)
	if type(urls) ~= "table" then
		return
	end
	for _, u in ipairs(urls) do
		if type(u) == "string" and string.match(u, "^https?://") then
			Util.resolveImageAsync(u, function() end)
		end
	end
end

local _memFs = {}

function Util.hasFileSystem()
	return type(writefile) == "function" and type(readfile) == "function"
end

function Util.sanitizeFileName(name)
	local s = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
	s = s:gsub("[^%w%-%_ ]", ""):gsub("%s+", "_")
	if #s > 42 then
		s = s:sub(1, 42)
	end
	return s
end

function Util.fsEnsureFolder(folder)
	if type(folder) ~= "string" or folder == "" then
		return false
	end
	local norm = folder:gsub("\\", "/"):gsub("/+$", "")
	if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
		return false
	end
	local acc = ""
	for part in norm:gmatch("[^/]+") do
		acc = acc == "" and part or (acc .. "/" .. part)
		local okE, exists = pcall(isfolder, acc)
		if not okE or not exists then
			pcall(makefolder, acc)
		end
	end
	return true
end

function Util.fsWrite(path, content)
	local norm = tostring(path or ""):gsub("\\", "/")
	local data = tostring(content or "")
	_memFs[norm] = data
	if type(writefile) == "function" then
		local dir = norm:match("^(.*)/[^/]+$")
		if dir and dir ~= "" then
			Util.fsEnsureFolder(dir)
		end
		local ok = pcall(writefile, norm, data)
		if ok then
			return true, "fs"
		end
	end
	return true, "memory"
end

function Util.fsRead(path)
	local norm = tostring(path or ""):gsub("\\", "/")
	if type(readfile) == "function" then
		local canRead = true
		if type(isfile) == "function" then
			local okI, ex = pcall(isfile, norm)
			canRead = okI and ex == true
		end
		if canRead then
			local ok, raw = pcall(readfile, norm)
			if ok and type(raw) == "string" then
				_memFs[norm] = raw
				return raw
			end
		end
	end
	return _memFs[norm]
end

function Util.fsDelete(path)
	local norm = tostring(path or ""):gsub("\\", "/")
	local hadMem = _memFs[norm] ~= nil
	_memFs[norm] = nil
	if type(delfile) == "function" then
		local exists = true
		if type(isfile) == "function" then
			local okI, ex = pcall(isfile, norm)
			exists = okI and ex == true
		end
		if exists then
			local ok = pcall(delfile, norm)
			if ok then
				return true
			end
		end
	end
	return hadMem
end

function Util.fsList(folder, ext)
	local norm = tostring(folder or ""):gsub("\\", "/"):gsub("/+$", "")
	local seen = {}
	local out = {}
	local function consider(p)
		local s = tostring(p or ""):gsub("\\", "/")
		local base = s:match("([^/]+)$") or s
		if ext and ext ~= "" then
			if base:sub(-#ext):lower() ~= ext:lower() then
				return
			end
			base = base:sub(1, #base - #ext)
		end
		if base ~= "" and base:sub(1, 1) ~= "_" and not seen[base] then
			seen[base] = true
			table.insert(out, base)
		end
	end
	if type(listfiles) == "function" then
		Util.fsEnsureFolder(norm)
		local ok, entries = pcall(listfiles, norm)
		if ok and type(entries) == "table" then
			for _, p in ipairs(entries) do
				consider(p)
			end
		end
	end
	local prefix = norm .. "/"
	for k in pairs(_memFs) do
		if k:sub(1, #prefix) == prefix then
			local rest = k:sub(#prefix + 1)
			if not rest:find("/") then
				consider(rest)
			end
		end
	end
	table.sort(out)
	return out
end

local WEIGHT_LOOKUP = {
	regular = "Regular",
	medium = "Medium",
	semibold = "SemiBold",
	bold = "Bold",
	heavy = "Heavy",
	extrabold = "ExtraBold",
	light = "Light",
}

local function getEnumWeight(weightName)
	local norm = WEIGHT_LOOKUP[string.lower(tostring(weightName or "Regular"))] or "Regular"
	local ok, val = pcall(function()
		return Enum.FontWeight[norm]
	end)
	if ok and val ~= nil then
		return val
	end
	local ok2, def = pcall(function()
		return Enum.FontWeight.Regular
	end)
	return ok2 and def or nil
end

function Util.makeFontFace(family, weightName, styleName)
	if type(family) ~= "string" or family == "" then
		return nil
	end
	if type(Font) ~= "table" and type(Font) ~= "userdata" then
		return nil
	end
	local okNew, ff = pcall(function()
		local w = getEnumWeight(weightName)
		local st = nil
		pcall(function()
			st = styleName == "Italic" and Enum.FontStyle.Italic or Enum.FontStyle.Normal
		end)
		if w ~= nil and st ~= nil then
			return Font.new(family, w, st)
		elseif w ~= nil then
			return Font.new(family, w)
		end
		return Font.new(family)
	end)
	if okNew and ff ~= nil then
		return ff
	end
	return nil
end

local _customFontCache = {}

function Util.resolveCustomFont(spec, weightName)
	local raw = tostring(spec or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if raw == "" then
		return nil, "Empty font value"
	end
	local wName = WEIGHT_LOOKUP[string.lower(tostring(weightName or "Regular"))] or "Regular"

	if raw:match("^%d+$") then
		local fam = "rbxassetid://" .. raw
		return { kind = "face", family = fam, face = Util.makeFontFace(fam, wName), label = fam }
	end

	if raw:match("^rbxassetid://") or raw:match("^rbxasset://") then
		return { kind = "face", family = raw, face = Util.makeFontFace(raw, wName), label = raw }
	end

	local enumName = raw:gsub("^Enum%.Font%.", "")
	local okEnum, enumVal = pcall(function()
		return Enum.Font[enumName]
	end)
	if okEnum and enumVal ~= nil then
		return { kind = "enum", enum = enumVal, label = enumName }
	end

	if raw:match("^https?://") then
		local cacheKey = raw .. "|" .. wName
		if _customFontCache[cacheKey] then
			return _customFontCache[cacheKey]
		end
		local getAsset = type(getcustomasset) == "function" and getcustomasset
			or (type(getsynasset) == "function" and getsynasset)
		if not getAsset or type(writefile) ~= "function" then
			return nil, "Executor lacks writefile/getcustomasset for URL fonts"
		end
		local bytes = Util.httpGet(raw)
		if not bytes or #bytes < 64 then
			return nil, "Failed to download font file"
		end
		local h = 5381
		for i = 1, math.min(#raw, 256) do
			h = (h * 33 + string.byte(raw, i)) % 2147483647
		end
		local ext = raw:lower():match("%.(otf)$") and "otf" or "ttf"
		local fontDir = CACHE_DIR .. "/fonts"
		Util.fsEnsureFolder(fontDir)
		local fontPath = fontDir .. "/vh_font_" .. tostring(h) .. "." .. ext
		local okW = pcall(writefile, fontPath, bytes)
		if not okW then
			return nil, "Could not save font file"
		end
		local okA, assetUri = pcall(getAsset, fontPath)
		if not okA or type(assetUri) ~= "string" or assetUri == "" then
			return nil, "getcustomasset rejected downloaded font"
		end
		local manifestPath = fontDir .. "/vh_font_" .. tostring(h) .. ".json"
		local manifest = HttpService:JSONEncode({
			name = "VHCustom_" .. tostring(h),
			faces = {
				{ name = "Regular", weight = 400, style = "normal", assetId = assetUri },
				{ name = "Medium", weight = 500, style = "normal", assetId = assetUri },
				{ name = "SemiBold", weight = 600, style = "normal", assetId = assetUri },
				{ name = "Bold", weight = 700, style = "normal", assetId = assetUri },
				{ name = "Heavy", weight = 800, style = "normal", assetId = assetUri },
			},
		})
		pcall(writefile, manifestPath, manifest)
		local okM, manUri = pcall(getAsset, manifestPath)
		if not okM or type(manUri) ~= "string" or manUri == "" then
			return nil, "getcustomasset rejected font manifest"
		end
		local entry = { kind = "face", family = manUri, face = Util.makeFontFace(manUri, wName), label = raw:match("([^/]+)$") or "Custom Font" }
		_customFontCache[cacheKey] = entry
		return entry
	end

	return nil, "Use rbxassetid://, rbxasset://, Enum.Font name, or .ttf/.otf URL"
end

return Util
