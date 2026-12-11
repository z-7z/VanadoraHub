-- Surfaces that exist only on Roblox. These must survive sealing without
-- being evaluated, because the obfuscator must not touch identifiers it does
-- not understand -- it may only relocate and encrypt them.
local api = {}

-- Roblox globals referenced by name, never called at seal time.
api.services = {
	"Players", "Workspace", "ReplicatedStorage", "RunService",
	"UserInputService", "TweenService", "HttpService",
}

-- Roblox-only library functions.
api.patterns = {
	Color3.fromRGB, Color3.fromHex,
	UDim2.fromOffset, UDim2.fromScale, UDim.new,
	Vector2.new, CFrame.new, Instance.new,
	TweenInfo.new, Enum.KeyCode.RightShift,
}

-- Roblox task scheduler.
api.tasks = { task.wait, task.spawn, task.delay, task.defer }

-- Roblox bit32 + buffer (both exist in Luau proper as well).
api.numeric = { bit32.bxor, bit32.band, bit32.lshift, math.clamp, math.round }

-- typeof, not type, for Roblox instances.
function api.describe(v)
	return typeof(v)
end

-- A realistic guarded call the library actually performs.
function api.safeHttpGet(url)
	local ok, res = pcall(function()
		return game:HttpGet(url, true)
	end)
	return ok and type(res) == "string" and #res > 200
end

-- String formatting used throughout the UI.
function api.fmt(n)
	return string.format("%d/%d", n, n * 2)
end

return api
