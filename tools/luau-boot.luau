-- Boot shim: install Roblox-ish globals on the real environment.
local env = (getfenv and getfenv(0)) or _ENV

local function stub(name)
	local t = {}
	setmetatable(t, {
		__index = function(_, k)
			if type(k) == "string" then
				local f = function() return t end
				rawset(t, k, f)
				return f
			end
		end,
		__call = function() return t end,
		__tostring = function() return name end,
	})
	return t
end

local function ctor(tbl)
	return setmetatable(tbl, { __call = function(_, ...) return stub("obj") end })
end

local g = rawget(env, "game") or stub("game")
env.game = g
env.Instance = env.Instance or ctor({ new = function() return stub("Instance") end })
env.typeof = env.typeof or function(v) return type(v) end
env.task = env.task or { wait=function() end, spawn=function(f) return f end, delay=function() end, defer=function() end }
env.Enum = env.Enum or setmetatable({}, { __index = function() return stub("Enum") end })
env.workspace = env.workspace or stub("workspace")

-- Roblox datatypes used by the library at construction time.
env.Color3 = env.Color3 or ctor({
	fromRGB = function(r,gg,b) return {R=r or 0,G=gg or 0,B=b or 0, _c3=true} end,
	fromHex = function() return {R=0,G=0,B=0,_c3=true} end,
	new = function(r,gg,b) return {R=r or 0,G=gg or 0,B=b or 0,_c3=true} end,
})
env.UDim2 = env.UDim2 or ctor({
	fromOffset = function(x,y) return {X=x or 0,Y=y or 0,_u2=true} end,
	fromScale = function(x,y) return {X=x or 0,Y=y or 0,_u2=true} end,
	new = function(a,b,c,d) return {X=a or 0,Y=c or 0,_u2=true} end,
})
env.UDim = env.UDim or ctor({ new = function(x,y) return {S=x or 0,O=y or 0,_ud=true} end })
env.Vector2 = env.Vector2 or ctor({ new = function(x,y) return {X=x or 0,Y=y or 0} end })
env.CFrame = env.CFrame or ctor({ new = function() return stub("CFrame") end })
env.TweenInfo = env.TweenInfo or ctor({ new = function() return stub("TweenInfo") end })
env.ColorSequence = env.ColorSequence or ctor({ new = function() return stub("ColorSequence") end })
env.NumberSequence = env.NumberSequence or ctor({ new = function() return stub("NumberSequence") end })
env.ColorSequenceKeypoint = env.ColorSequenceKeypoint or ctor({ new = function() return stub("kp") end })
env.NumberSequenceKeypoint = env.NumberSequenceKeypoint or ctor({ new = function() return stub("kp") end })
env.Rect = env.Rect or ctor({ new = function() return stub("Rect") end })
env.Vector3 = env.Vector3 or ctor({ new = function() return stub("V3") end })
env.warn = env.warn or function() end
