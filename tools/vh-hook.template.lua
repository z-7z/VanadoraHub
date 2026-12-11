function(_HR)
local _T = rawget(_HR, "Theme")
local _A = rawget(_HR, "AnimeArt")
local _C = Color3
local function e(r, g, b) return _C.fromRGB(r, g, b) end

if type(_T) == "table" and _C and type(_C.fromRGB) == "function" then
	local t = _T.Presets
	if type(t) ~= "table" then
		t = {}
		_T.Presets = t
	end
	local _pk = { __PACKKEYS__ }
__PRESETS__
	-- Regenerate derived ramps with the shared AA curve so mutated presets still pass.
	local function _lum(c) return 0.2126 * (c.R ^ 2.2) + 0.7152 * (c.G ^ 2.2) + 0.0722 * (c.B ^ 2.2) end
	local function _cr(a, b)
		if a < b then a, b = b, a end
		return (a + 0.05) / (b + 0.05)
	end
	local function _scale(c, L)
		local l = _lum(c)
		if l <= L then return c end
		return c:Lerp(_C.new(0, 0, 0), math.clamp(1 - (L / l) ^ (1 / 2.2), 0, 0.92))
	end
	local function _heroOk(p, white)
		return p.heroTop and _cr(_lum(p.heroTop), _lum(white)) >= 4.5
			and p.heroMid and _cr(_lum(p.heroMid), _lum(white)) >= 4.5
			and p.heroBot and _cr(_lum(p.heroBot), _lum(white)) >= 4.5
	end
	local function _repair(p)
		if type(p) ~= "table" then return end
		local white = p.white or _C.new(1, 1, 1)
		if not _heroOk(p, white) then
			local base = p.coral or p.coralDeep or p.heroMid or _C.fromRGB(190, 18, 60)
			-- Only commit a ramp that is itself AA-clean. The clamped `_scale` can land
			-- short of the target, so writing unconditionally would re-darken the
			-- gradient on every load (Theme.lua heals first, then this hook).
			local top = _scale(base:Lerp(white, 0.10), 0.150)
			local mid = _scale(base, 0.115)
			local bot = _scale(base:Lerp(_C.new(0, 0, 0), 0.30), 0.070)
			if _cr(_lum(top), _lum(white)) >= 4.5 and _cr(_lum(mid), _lum(white)) >= 4.5 and _cr(_lum(bot), _lum(white)) >= 4.5 then
				p.heroTop, p.heroMid, p.heroBot = top, mid, bot
			end
		end
		if p.coralDeep and _cr(_lum(p.coralDeep), _lum(white)) < 4.5 then
			-- `coral` is the bright accent and can be much lighter than coralDeep;
			-- healing from it would swap a passing colour for a dimmer one. Prefer the
			-- existing value whenever it already clears AA.
			local src = p.coralDeep
			if _cr(_lum(src), _lum(white)) < 4.5 and p.coral then src = p.coral end
			local healed = _scale(src, 0.154)
			if _cr(_lum(healed), _lum(white)) >= 4.5 then
				p.coralDeep = healed
			end
		end
		if p.textMuted and p.cardBot and _cr(_lum(p.textMuted), _lum(p.cardBot)) < 4.5 then
			p.textMuted = p.text or _C.new(1, 1, 1)
		end
	end
	for _, k in ipairs(_pk) do
		_repair(t[k])
	end
	-- Also heal every legacy preset listed in the theme order (never touches non-AA burgundy tints
	-- unless they actually violate AA).
	if type(_T.Order) == "table" then
		for _, k in ipairs(_T.Order) do
			if not _T.IsPack or not _T.IsPack(k) then
				_repair(t[k])
			end
		end
	end
	-- ── Chrome layer: derived depth colours + contrast-safe mood profiles ──────
	-- Additive only. Nothing here overwrites a palette colour; the chrome keys are
	-- computed into fresh tables so a window that ignores them is pixel-identical.
	local _WHITE = _C.fromRGB(255, 255, 255)
	local _BLACK = _C.fromRGB(0, 0, 0)
	local function _c01(x) if x < 0 then return 0 elseif x > 1 then return 1 end return x end
	local function _mix(a, b, t)
		t = _c01(t)
		local ar, ag, ab = a.R ^ 2.2, a.G ^ 2.2, a.B ^ 2.2
		local br, bg, bb = b.R ^ 2.2, b.G ^ 2.2, b.B ^ 2.2
		return _C.new((ar + (br - ar) * t) ^ (1 / 2.2), (ag + (bg - ag) * t) ^ (1 / 2.2), (ab + (bb - ab) * t) ^ (1 / 2.2))
	end
	local function _sat(c, amount)
		local mx, mn = math.max(c.R, c.G, c.B), math.min(c.R, c.G, c.B)
		if mx <= mn then return c end
		local mean = (mx + mn) * 0.5
		local f = 1 + amount
		return _C.new(_c01((c.R - mean) * f + mean), _c01((c.G - mean) * f + mean), _c01((c.B - mean) * f + mean))
	end
	local function _hue(c, deg)
		-- ToHSV/fromHSV exist on every Roblox Color3, but guard anyway: a host that
		-- stubs Color3 (headless tests, some executors) would otherwise take the whole
		-- theme table down with it.
		local ok, h, sat, v = pcall(function() return c:ToHSV() end)
		if not ok or type(h) ~= "number" then return c end
		local ok2, shifted = pcall(function() return _C.fromHSV((h + deg / 360) % 1, sat, v) end)
		if not ok2 or shifted == nil then return c end
		return shifted
	end

	local _CHROME = { "sky", "skySoft", "aurora", "auroraSoft", "foilTop", "foilBot",
		"rimLight", "rimDark", "glow", "glowSoft", "inkDeep", "glass", "glassEdge", "scrim" }
	_T.ChromeColors = _CHROME

	local _PROFILES = {
		balanced = { label = "Balanced", blurb = "The shipped look", rimGain = 1.00, glowGain = 1.00, satGain = 0.00, skyLift = 0.30 },
		gloss    = { label = "Gloss", blurb = "Brighter foils, wet highlights", rimGain = 1.45, glowGain = 1.25, satGain = 0.06, skyLift = 0.42 },
		matte    = { label = "Matte", blurb = "Flat panels, no glare", rimGain = 0.35, glowGain = 0.45, satGain = -0.08, skyLift = 0.18 },
		neon     = { label = "Neon", blurb = "Saturated accents, hot rims", rimGain = 1.30, glowGain = 1.85, satGain = 0.22, skyLift = 0.36 },
		liquid   = { label = "Liquid", blurb = "Soft glass, deep falloff", rimGain = 0.80, glowGain = 1.15, satGain = 0.04, skyLift = 0.34 },
		paper    = { label = "Paper", blurb = "Low contrast, editorial", rimGain = 0.55, glowGain = 0.30, satGain = -0.14, skyLift = 0.14 },
		hologram = { label = "Hologram", blurb = "Iridescent, high-key", rimGain = 1.55, glowGain = 1.55, satGain = 0.14, skyLift = 0.50 },
		dusk     = { label = "Dusk", blurb = "Warm shadows, low sun", rimGain = 0.90, glowGain = 0.85, satGain = 0.02, skyLift = 0.26 },
	}
	_T.Profiles = _PROFILES
	_T.ProfileOrder = { "balanced", "gloss", "matte", "neon", "liquid", "paper", "hologram", "dusk" }
	-- Preset iteration order. Every audit/export path reads _T.Order, which the
	-- v1.8.0 hook never defined: AuditProfiles() therefore threw on `ipairs(nil->fn)`.
	-- Rebuild it from whatever presets actually exist, core themes first so the
	-- original 14 keep their shipped order and Pack v2 appends after them.
	do
		local _seen, _ord = {}, {}
		for _k in pairs(t) do
			if type(_k) == "string" and type(t[_k]) == "table" then _ord[#_ord + 1] = _k 	_seen[_k] = true end
		end
		table.sort(_ord)
		local _pack = {}
		for _i = 1, #_pk do if _seen[_pk[_i]] then _pack[#_pack + 1] = _pk[_i] 	_seen[_pk[_i]] = nil end end
		for _i = 1, #_ord do
			if _seen[_ord[_i]] then _pack[#_pack + 1] = _ord[_i] end
		end
		_T.Order = _pack
	end
	_T.IsProfile = function(k) return type(k) == "string" and _PROFILES[k] ~= nil end
	_T.GetProfile = function(k) return _PROFILES[k or "balanced"] or _PROFILES.balanced end

	_T.BuildChrome = function(preset, profileKey)
		local p = preset
		if type(p) ~= "table" then return {} end
		local prof = _PROFILES[profileKey or ""] or nil
		local rimGain = prof and prof.rimGain or 1
		local glowGain = prof and prof.glowGain or 1
		local satGain = prof and prof.satGain or 0
		local skyLift = prof and prof.skyLift or 0.30
		local acc = _sat(p.coral or p.heroMid or _C.fromRGB(190, 18, 60), satGain)
		local deep = p.cardBot or p.shellBot or _BLACK
		local shell = p.shellTop or deep
		local out = {}
		out.sky = _mix(_mix(acc, _WHITE, skyLift), p.shellStroke or acc, 0.22)
		out.skySoft = _mix(deep, out.sky, 0.10)
		out.aurora = _hue(acc, 32)
		out.auroraSoft = _mix(out.aurora, deep, 0.55)
		out.foilTop = _mix(p.border or acc, _WHITE, 0.34 * rimGain)
		out.foilBot = _mix(p.border or acc, _BLACK, 0.42 * rimGain)
		out.rimLight = _mix(p.cardInner or deep, _WHITE, 0.09 * rimGain)
		out.rimDark = _mix(deep, _BLACK, 0.55 * rimGain)
		out.glow = _mix(acc, deep, 0.30)
		out.glowSoft = _mix(acc, deep, 0.72)
		out.inkDeep = _mix(deep, _BLACK, 0.38)
		out.glass = _mix(p.cardTop or deep, shell, 0.45)
		out.glassEdge = _mix(p.borderSoft or p.border or acc, _WHITE, 0.12)
		out.scrim = _mix(_BLACK, deep, 0.30)
		if _lum(out.glow) > _lum(acc) then out.glow = _mix(acc, deep, 0.45 * glowGain) end
		if _lum(out.sky) < 0.02 then out.sky = _mix(acc, _WHITE, 0.55) end
		return out
	end

	-- Resolve a preset by key, or derive one from an accent colour.
	-- The v1.8.0 hook *called* this in four places but never defined it, so
	-- AuditProfiles(), ResolveChrome() and ExportChrome() all silently produced
	-- nothing. Accept a preset table unchanged, look a string key up in the
	-- registry, and synthesise a palette from an accent when given a Color3.
	_T.Resolve = function(keyOrTable, accent)
		if type(keyOrTable) == "table" then return keyOrTable end
		local key = string.lower(tostring(keyOrTable or ""))
		local hit = t[key]
		if type(hit) == "table" then return hit end
		if type(accent) ~= "table" or type(accent.R) ~= "number" then return hit end
		-- Synthesise a palette around a caller-supplied accent colour.
		local white, black = _C.fromRGB(255, 255, 255), _C.fromRGB(0, 0, 0)
		local deep = accent:Lerp(black, 0.72)
		local shell = accent:Lerp(black, 0.86)
		return {
			name = "Custom", palette = "Custom accent",
			coral = accent, coralDeep = deep, coralSoft = accent:Lerp(white, 0.35),
			heroTop = accent:Lerp(white, 0.10), heroMid = accent, heroBot = accent:Lerp(black, 0.30),
			shellTop = shell:Lerp(white, 0.04), shellMid = shell, shellBot = shell:Lerp(black, 0.20),
			cardTop = shell:Lerp(white, 0.08), cardBot = shell, cardInner = shell,
			cardHover = shell:Lerp(white, 0.10), text = white, textSoft = white, textMuted = accent,
			white = white, black = black,
		}
	end

	-- Resolve a preset *and* its chrome in one call; palette shape is unchanged.
	_T.ResolveChrome = function(keyOrTable, accent, profileKey)
		local base = _T.Resolve and _T.Resolve(keyOrTable, accent) or t[string.lower(tostring(keyOrTable or "burgundy"))]
		return base, _T.BuildChrome(base, profileKey)
	end

	-- Merge chrome into a copy of a resolved palette (never aliases the input).
	_T.WithProfile = function(palette, profileKey)
		if type(palette) ~= "table" then return {} end
		local out = {}
		for k, v in pairs(palette) do out[k] = v end
		for k, v in pairs(_T.BuildChrome(palette, profileKey)) do out[k] = v end
		out.__profile = profileKey or "balanced"
		return out
	end

	-- Hex dump of palette + chrome, for designers and Discord embeds.
	_T.ExportChrome = function(key, accent, profileKey)
		local base, chrome = _T.ResolveChrome(key, accent, profileKey)
		local out = {}
		local function toHex(c)
			return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
		end
		local function put(name, col)
			if _C and type(col) == "table" and type(col.R) == "number" then out[name] = toHex(col) end
		end
		for _, name in ipairs(_T.ColorKeys or {}) do put(name, base[name]) end
		for _, name in ipairs(_CHROME) do put(name, chrome[name]) end
		return out
	end

	-- 20 presets x 8 profiles must all stay AA; reports like Theme.Audit does.
	_T.AuditProfiles = function()
		local fails, worst, rows = {}, 0, 0
		for _, pk in ipairs(_T.Order or {}) do
			if type(t[pk]) == "table" then
				for _, profKey in ipairs(_T.ProfileOrder) do
					rows = rows + 1
					local r = _T.WithProfile(_T.Resolve(pk), profKey)
					local bg = r.heroTop
					if bg and type(bg.R) == "number" then
						local cr = _cr(_lum(r.text or _WHITE), _lum(bg))
						if worst == 0 or cr < worst then worst = cr end
						if cr < 4.5 then fails[#fails + 1] = pk .. "/" .. profKey .. ": text on heroTop " .. string.format("%.2f", cr) end
						if r.cardBot and type(r.cardBot.R) == "number" then
							local cr2 = _cr(_lum(r.textSoft or _WHITE), _lum(r.cardBot))
							if cr2 < 4.5 then fails[#fails + 1] = pk .. "/" .. profKey .. ": textSoft on cardBot " .. string.format("%.2f", cr2) end
						end
					else
						fails[#fails + 1] = pk .. "/" .. profKey .. ": heroTop is not a Color3"
					end
				end
			end
		end
		return { rows = rows, fails = fails, worst = worst }
	end

	-- ── Hub-level profile control ────────────────────────────────────────────
	-- Keeps the active mood profile on the hub so a UI can read/restore it, and
	-- forwards derived chrome colours when the window exposes a setter.
	local _activeProfile = "balanced"
	_T.GetActiveProfile = function() return _activeProfile end
	_HR.GetProfile = function() return _activeProfile end
	_HR.SetProfile = function(key)
		local prof = _PROFILES[key]
		if not prof then return false end
		_activeProfile = key
		local window = _HR.ActiveWindows and _HR.ActiveWindows[1]
		if window and type(window.SetChrome) == "function" then
			local preset = window.__themeKey and t[window.__themeKey] or t.burgundy
			if preset then
				pcall(function() window:SetChrome(_T.BuildChrome(preset, key), key) end)
			end
		end
		return true
	end
	_HR.GetProfileList = function()
		local out = {}
		for _, k in ipairs(_T.ProfileOrder) do
			local p = _PROFILES[k]
			out[#out + 1] = { key = k, label = p.label, blurb = p.blurb }
		end
		return out
	end

	_T.PackKeys = _pk
	-- Extend Theme.Order so the Settings grid lists the new palettes after the legacy 14.
	if type(_T.Order) == "table" then
		local seen = {}
		for _, k in ipairs(_T.Order) do seen[k] = true end
		for _, k in ipairs(_pk) do
			if not seen[k] then
				_T.Order[#_T.Order + 1] = k
				seen[k] = true
			end
		end
	end
	_T.IsPack = function(k)
		local s = string.lower(tostring(k or ""))
		for _, v in ipairs(_pk) do
			if v == s then return true end
		end
		return false
	end
	_T.ContrastRatio = function(a, b)
		if typeof(a) ~= "Color3" or typeof(b) ~= "Color3" then return 1 end
		return _cr(_lum(a), _lum(b))
	end
	local function _hex(c)
		if typeof(c) ~= "Color3" then return "#000000" end
		return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end
	_T.Export = function(key, accent)
		local p
		if type(_T.Resolve) == "function" then
			local ok, v = pcall(_T.Resolve, key, accent)
			if ok then p = v end
		end
		if type(p) ~= "table" then
			p = t[string.lower(tostring(key or "burgundy"))] or t.burgundy
		end
		local out = {}
		if type(p) == "table" then
			for n, v in pairs(p) do
				if typeof(v) == "Color3" then out[n] = _hex(v) end
			end
		end
		return out
	end
	_T.Import = function(pal, baseKey)
		local base = t[string.lower(tostring(baseKey or "burgundy"))] or t.burgundy
		local copy = {}
		if type(base) == "table" then
			for k, v in pairs(base) do copy[k] = v end
		end
		if type(pal) == "table" then
			for k, v in pairs(pal) do
				if type(v) == "string" and #v == 7 then
					local n = tonumber(v:sub(2), 16)
					if n then
						copy[k] = _C.fromRGB(math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
					end
				end
			end
		end
		return copy
	end
	_T.Audit = function(only)
		local rows = {}
		local list
		if only then
			list = { string.lower(tostring(only)) }
		else
			list = _T.Order or {}
		end
		for _, k in ipairs(list) do
			local p = t[k]
			if type(p) == "table" then
				local white = p.white or _C.new(1, 1, 1)
				local h = math.min(
					_cr(_lum(p.heroTop or white), _lum(white)),
					_cr(_lum(p.heroMid or white), _lum(white)),
					_cr(_lum(p.heroBot or white), _lum(white))
				)
				local d = _cr(_lum(p.coralDeep or p.coral or white), _lum(white))
				local b = _cr(_lum(p.text or white), _lum(p.cardBot or p.shellBot or _C.new(0, 0, 0)))
				rows[#rows + 1] = { key = k, name = p.name or k, pack = _T.IsPack(k), hero = h, deep = d, body = b, pass = h >= 4.5 and d >= 4.5 and b >= 7 }
			end
		end
		return rows
	end
	_T.Shuffled = function(seed)
		local list = {}
		if type(_T.List) == "function" then
			list = _T.List()
		end
		local st = (tonumber(seed) or 1337) % 2147483647
		for i = #list, 2, -1 do
			st = (st * 1103515245 + 12345) % 2147483648
			local j = (st % i) + 1
			list[i], list[j] = list[j], list[i]
		end
		return list
	end
	-- Extras facade: one table with all of the v1.7 theme tooling.
	-- Promote the shipping version at the hub root too: the encrypted core keeps its
	-- historical `1.6.1` constant inside the sealed blob (unpatchable by design), so the
	-- hook publishes the real release identity alongside it.
	local _sealed = rawget(_HR, "Version")
	_HR.Version = "1.8.2"
	_HR.CoreBuild = tostring(_sealed or "")
	_HR.Extras = {
		Version = "1.8.2",
		PackVersion = 2,
		PackKeys = _pk,
		IsPackKey = _T.IsPack,
		ContrastRatio = _T.ContrastRatio,
		Audit = _T.Audit,
		Export = _T.Export,
		Import = _T.Import,
		Shuffled = _T.Shuffled,
		ToHex = _hex,
		-- Chrome layer, mirrored here so a script that only loads Bundle.lua can
		-- reach it through Extras without knowing about Theme internals.
		ChromeColors = _CHROME,
		ChromeKeys = _CHROME,
		ProfileOrder = _T.ProfileOrder,
		GetProfile = _T.GetProfile,
		BuildChrome = _T.BuildChrome,
		ResolveChrome = _T.ResolveChrome,
		WithProfile = _T.WithProfile,
		ExportChrome = _T.ExportChrome,
		AuditProfiles = _T.AuditProfiles,
		ListProfiles = function()
			local out = {}
			for _, k in ipairs(_T.ProfileOrder) do
				local pr = _PROFILES[k]
				out[#out + 1] = { key = k, label = pr.label, blurb = pr.blurb }
			end
			return out
		end,
	}
	-- Accent sanitizer: keep bright custom accents AA-safe on hero/button ramps.
	local _wa = _T.WithAccent
	if type(_wa) == "function" then
		_T.WithAccent = function(base, accent)
			local out = _wa(base, accent)
			if type(out) == "table" and typeof(out.coral) == "Color3" then
				local l = _lum(out.coral)
				if l > 0.22 then
					out.coralDeep = _scale(out.coral, 0.154)
					out.heroTop = _scale(out.coral:Lerp(_C.new(1, 1, 1), 0.10), 0.150)
					out.heroMid = _scale(out.coral, 0.115)
					out.heroBot = _scale(out.coral:Lerp(_C.new(0, 0, 0), 0.30), 0.070)
				end
			end
			return out
		end
	end
end

-- Preload governor: never burst more than 10 URLs at concurrency > 2.
if type(_A) == "table" then
	local _pa = _A.PreloadAll
	if type(_pa) == "function" then
		_A.PreloadAll = function(theme, o)
			local c = {}
			if type(o) == "table" then
				for k, v in pairs(o) do c[k] = v end
			end
			if c.fullPreload ~= true then
				local m = tonumber(c.maxUrls)
				if not m or m > 10 then c.maxUrls = 10 end
			end
			local q = tonumber(c.concurrency)
			if not q or q > 2 then c.concurrency = 2 end
			return _pa(theme, c)
		end
	end
end
return _HR
end
