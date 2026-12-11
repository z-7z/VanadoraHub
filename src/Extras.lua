-- VanadoraHub Extras v1.7 — theme tooling, command palette helpers, and
-- zero-dependency diagnostics that ship alongside the protected core.
--
-- Everything here is *side-effect free* on require: no Instances are created,
-- no connections are made, and nothing is preloaded. Call the helpers you need.
--
--   local Extras = loadstring(game:HttpGet(".../VanadoraHub/Extras.lua"))()
--   Extras.ThemeCommands(window)  -- registers :theme, :accent, :shuffle, :audit
--
-- The module also powers the encrypted LIB_HOOK inside the [v5.2] cores, so the
-- same 20-preset catalog + WCAG audit is available even when a script only loads
-- the single-file Bundle.lua.

local Extras = {}

Extras.Version = "1.8.0"
Extras.PackVersion = 2

-- ── Colour math (kept byte-identical to VanadoraHub/Theme.lua) ───────────────
local function hexToColor3(s)
	local clean = tostring(s or "#000000"):gsub("^#", "")
	if #clean == 3 then
		clean = clean:sub(1, 1):rep(2) .. clean:sub(2, 2):rep(2) .. clean:sub(3, 3):rep(2)
	end
	local r = tonumber(clean:sub(1, 2), 16) or 0
	local g = tonumber(clean:sub(3, 4), 16) or 0
	local b = tonumber(clean:sub(5, 6), 16) or 0
	return Color3.fromRGB(r, g, b)
end

local function relativeLuminance(c)
	return 0.2126 * (c.R ^ 2.2) + 0.7152 * (c.G ^ 2.2) + 0.0722 * (c.B ^ 2.2)
end

function Extras.ContrastRatio(a, b)
	if typeof(a) ~= "Color3" or typeof(b) ~= "Color3" then
		return 1
	end
	local la, lb = relativeLuminance(a), relativeLuminance(b)
	if la < lb then
		la, lb = lb, la
	end
	return (la + 0.05) / (lb + 0.05)
end

function Extras.ToHex(c)
	if typeof(c) ~= "Color3" then
		return "#000000"
	end
	return string.format(
		"#%02X%02X%02X",
		math.floor(c.R * 255 + 0.5),
		math.floor(c.G * 255 + 0.5),
		math.floor(c.B * 255 + 0.5)
	)
end

function Extras.IsHex(s)
	return type(s) == "string" and (string.match(s, "^#%x%x%x%x%x%x$") ~= nil or string.match(s, "^#%x%x%x$") ~= nil)
end

-- Mixes `c` toward `target` until its perceived luminance hits `targetL`.
-- Shared by Theme.WithAccent and the runtime auto-contrast guard.
function Extras.ScaleToLum(c, targetL)
	local lum = relativeLuminance(c)
	if lum <= targetL then
		return c
	end
	local factor = (targetL / lum) ^ (1 / 2.2)
	return c:Lerp(Color3.new(0, 0, 0), math.clamp(1 - factor, 0, 0.92))
end

-- ── WCAG AA helpers ──────────────────────────────────────────────────────────
function Extras.EnsureAA(fg, bg, fallback)
	local ratio = Extras.ContrastRatio(fg, bg)
	if ratio >= 4.5 then
		return fg, ratio
	end
	local dark = Color3.fromRGB(15, 16, 22)
	local light = Color3.fromRGB(255, 255, 255)
	local darkRatio = Extras.ContrastRatio(dark, bg)
	local lightRatio = Extras.ContrastRatio(light, bg)
	if darkRatio >= lightRatio then
		return fallback or dark, math.max(darkRatio, ratio)
	end
	return fallback or light, math.max(lightRatio, ratio)
end

function Extras.AuditPreset(preset)
	if type(preset) ~= "table" then
		return nil
	end
	local white = preset.white or Color3.new(1, 1, 1)
	local hero = math.min(
		Extras.ContrastRatio(preset.heroTop, white),
		Extras.ContrastRatio(preset.heroMid, white),
		Extras.ContrastRatio(preset.heroBot, white)
	)
	local deep = Extras.ContrastRatio(preset.coralDeep or preset.coral or white, white)
	local body = Extras.ContrastRatio(preset.text or white, preset.cardBot or preset.shellBot or Color3.new(0, 0, 0))
	local muted = Extras.ContrastRatio(preset.textMuted or preset.text or white, preset.cardBot or Color3.new(0, 0, 0))
	return {
		hero = hero,
		deep = deep,
		body = body,
		muted = muted,
		pass = hero >= 4.5 and deep >= 4.5 and body >= 7.0 and muted >= 4.5,
	}
end

function Extras.AuditAll(themeModule)
	local theme = themeModule
	if type(theme) ~= "table" then
		theme = Extras.Theme
	end
	if type(theme) ~= "table" or type(theme.Presets) ~= "table" then
		return {}
	end
	local rows = {}
	local order = theme.Order or {}
	for _, key in ipairs(order) do
		local preset = theme.Presets[key]
		if type(preset) == "table" then
			local row = Extras.AuditPreset(preset)
			if row then
				row.key = key
				row.name = preset.name or key
				row.pack = Extras.IsPackKey(key)
				rows[#rows + 1] = row
			end
		end
	end
	return rows
end

Extras.PackKeys = { "aqua", "citrine", "coralreef", "prism", "verdant", "rosegold" }

function Extras.IsPackKey(key)
	local k = string.lower(tostring(key or ""))
	for _, v in ipairs(Extras.PackKeys) do
		if v == k then
			return true
		end
	end
	return false
end

-- ── Command palette registration ─────────────────────────────────────────────
-- Registers theme-aware commands on any object exposing `AddCommand`/`RegisterCommand`
-- (the v5.2 window does); silently no-ops on older windows so this stays compatible.
local function addCommand(window, spec)
	if type(window) ~= "table" then
		return false
	end
	local register = window.AddCommand or window.RegisterCommand or window.AddPaletteCommand
	if type(register) ~= "function" then
		return false
	end
	pcall(register, window, spec)
	return true
end

function Extras.ThemeCommands(window, themeModule)
	local theme = themeModule or Extras.Theme
	if type(theme) ~= "table" or type(theme.Presets) ~= "table" then
		return 0
	end
	local added = 0
	local apply = window.SetTheme or window.ApplyTheme or window.LoadTheme
	for _, key in ipairs(theme.Order or {}) do
		local preset = theme.Presets[key]
		if type(preset) == "table" then
			local ok = addCommand(window, {
				Name = "Theme: " .. tostring(preset.name or key),
				Description = (Extras.IsPackKey(key) and "Theme Pack v2 · " or "") .. tostring(preset.palette or key),
				Keywords = { "theme", "palette", key },
				Icon = "palette",
				Callback = function()
					if type(apply) == "function" then
						pcall(apply, window, key)
					end
				end,
			})
			if ok then
				added += 1
			end
		end
	end
	return added
end

function Extras.AccentCommands(window, accents)
	local list = accents or {
		{ name = "Coral", hex = "#F43F5E" },
		{ name = "Violet", hex = "#A78BFA" },
		{ name = "Cyan", hex = "#22D3EE" },
		{ name = "Lime", hex = "#84CC16" },
		{ name = "Gold", hex = "#F5C451" },
		{ name = "Rose", hex = "#FB7185" },
		{ name = "White", hex = "#FFFFFF" },
	}
	local setter = window.SetAccent or window.ApplyAccent
	if type(setter) ~= "function" then
		return 0
	end
	local added = 0
	for _, accent in ipairs(list) do
		local ok = addCommand(window, {
			Name = "Accent: " .. tostring(accent.name),
			Description = "Live WCAG-safe accent (" .. tostring(accent.hex) .. ")",
			Keywords = { "accent", "color", tostring(accent.name) },
			Icon = "sparkles",
			Callback = function()
				pcall(setter, window, accent.hex)
			end,
		})
		if ok then
			added += 1
		end
	end
	return added
end

function Extras.AuditCommand(window, themeModule)
	return addCommand(window, {
		Name = "Theme: Run WCAG Audit",
		Description = "Checks every palette for AA contrast and reports the weakest pair",
		Keywords = { "theme", "audit", "wcag", "contrast", "accessibility" },
		Icon = "shield",
		Callback = function()
			local rows = Extras.AuditAll(themeModule or Extras.Theme)
			local worst, worstRatio = nil, math.huge
			local failed = 0
			for _, row in ipairs(rows) do
				if not row.pass then
					failed += 1
				end
				if row.hero < worstRatio then
					worst, worstRatio = row, row.hero
				end
			end
			if type(window.Notify) == "function" then
				pcall(window.Notify, window, {
					Title = "WCAG Audit",
					Content = failed == 0
						and string.format("%d palettes passed AA (weakest hero %.2f:1).", #rows, worstRatio)
						or string.format("%d/%d palettes need attention (weakest %s %.2f:1).", failed, #rows, worst and worst.key or "?", worstRatio),
					Type = failed == 0 and "success" or "warning",
					Duration = 4,
				})
			end
		end,
	})
end

-- ── Config helpers ───────────────────────────────────────────────────────────
-- Serializes a preset to a compact, stable, human-readable JSON-ish string that
-- Theme.Import/Extras.ImportTheme can read back without any JSON library.
function Extras.ExportTheme(themeModule, key, accent)
	local theme = themeModule or Extras.Theme
	if type(theme) ~= "table" then
		return "{}"
	end
	local resolved
	if type(theme.Resolve) == "function" then
		local ok, value = pcall(theme.Resolve, key, accent)
		resolved = ok and value or nil
	end
	if type(resolved) ~= "table" then
		resolved = type(theme.Presets) == "table" and theme.Presets[key] or nil
	end
	if type(resolved) ~= "table" then
		return "{}"
	end
	local parts = {}
	local names = {}
	for name in pairs(resolved) do
		if typeof(resolved[name]) == "Color3" then
			names[#names + 1] = name
		end
	end
	table.sort(names)
	for _, name in ipairs(names) do
		parts[#parts + 1] = string.format("%q:%q", name, Extras.ToHex(resolved[name]))
	end
	return "{" .. table.concat(parts, ",") .. "}"
end

function Extras.ImportTheme(themeModule, text, baseKey)
	local theme = themeModule or Extras.Theme
	if type(theme) ~= "table" or type(text) ~= "string" then
		return nil
	end
	local palette = {}
	for name, hex in string.gmatch(text, '"([%w_]+)"%s*:%s*"([#%x]+)"') do
		if Extras.IsHex(hex) then
			palette[name] = hex
		end
	end
	if next(palette) == nil then
		return nil
	end
	if type(theme.Import) == "function" then
		local ok, value = pcall(theme.Import, palette, baseKey)
		if ok and type(value) == "table" then
			return value
		end
	end
	local base = (type(theme.Presets) == "table" and (theme.Presets[string.lower(tostring(baseKey or "burgundy"))] or theme.Presets.burgundy)) or {}
	local copy = {}
	for k, v in pairs(base) do
		copy[k] = v
	end
	for k, v in pairs(palette) do
		copy[k] = hexToColor3(v)
	end
	return copy
end

-- ── Diagnostics ──────────────────────────────────────────────────────────────
-- Reports executor capabilities the library cares about without ever erroring.
function Extras.Diagnostics()
	local caps = {
		Version = Extras.Version,
		Hex = "unknown",
		Executors = {
			HttpGet = type(game) == "table" and type(game.HttpGet) == "function",
			Loadstring = type(loadstring) == "function",
			WriteFile = type(writefile) == "function",
			SetClipboard = type(setclipboard) == "function",
			GetCustomAsset = type(getcustomasset) == "function",
			Request = type(request) == "function",
			Buffer = type(buffer) == "table",
			Bit32 = type(bit32) == "table",
			TaskWait = type(task) == "table" and type(task.wait) == "function",
		},
		Services = {},
	}
	pcall(function()
		local players = game:GetService("Players")
		caps.Services.Players = type(players) == "table"
	end)
	pcall(function()
		local runService = game:GetService("RunService")
		caps.Services.RunService = type(runService) == "table"
	end)
	return caps
end

-- ── Chrome & profile helpers (mirrors the hook's derived-depth layer) ────────
-- These read whatever the core exposes; when the hook has not run they simply
-- report the palette itself, so callers never branch on availability.

Extras.ChromeKeys = {
	"sky", "skySoft", "aurora", "auroraSoft", "foilTop", "foilBot",
	"rimLight", "rimDark", "glow", "glowSoft", "inkDeep", "glass", "glassEdge", "scrim",
}

-- Returns the profile table the core knows about, or a safe default.
function Extras.GetProfile(key, themeModule)
	local theme = themeModule or Extras.Theme
	if type(theme) ~= "table" then
		return { key = "balanced", label = "Balanced", blurb = "The shipped look" }
	end
	if type(theme.GetProfile) == "function" then
		local p = theme.GetProfile(key)
		if type(p) == "table" then
			return p
		end
	end
	return { key = key or "balanced", label = tostring(key or "balanced"), blurb = "" }
end

-- Lists every profile as { key, label, blurb }.
function Extras.ListProfiles(themeModule)
	local theme = themeModule or Extras.Theme
	local out = {}
	if type(theme) == "table" and type(theme.ProfileOrder) == "table" then
		for _, k in ipairs(theme.ProfileOrder) do
			local p = Extras.GetProfile(k, theme)
			out[#out + 1] = { key = k, label = p.label or k, blurb = p.blurb or "" }
		end
	end
	return out
end

-- Hex dump of the chrome layer for one preset/profile pair.
function Extras.ExportChrome(key, profileKey, themeModule)
	local theme = themeModule or Extras.Theme
	local out = {}
	if type(theme) ~= "table" then
		return out
	end
	if type(theme.ExportChrome) == "function" then
		return theme.ExportChrome(key, nil, profileKey)
	end
	-- Fallback: derive nothing, just echo the palette so the shape stays stable.
	if type(theme.Export) == "function" then
		local base = theme.Export(key)
		for _, k in ipairs(Extras.ChromeKeys) do
			if base[k] ~= nil then
				out[k] = base[k]
			end
		end
		return base
	end
	return out
end

-- Every preset × every profile must stay AA. Mirrors Theme.AuditProfiles.
function Extras.AuditProfiles(themeModule)
	local theme = themeModule or Extras.Theme
	if type(theme) == "table" and type(theme.AuditProfiles) == "function" then
		return theme.AuditProfiles()
	end
	return { rows = 0, fails = { "theme module does not expose AuditProfiles" }, worst = 0 }
end

-- One call to wire the whole feature set onto a v5.2+ window.
function Extras.Install(window, themeModule)
	local theme = themeModule or Extras.Theme
	local report = { themes = 0, accents = 0, audit = false }
	if type(theme) == "table" and type(theme.Presets) ~= "table" and type(Extras.Theme) == "table" then
		theme = Extras.Theme
	end
	report.themes = Extras.ThemeCommands(window, theme)
	report.accents = Extras.AccentCommands(window)
	report.audit = Extras.AuditCommand(window, theme)
	return report
end

return Extras
