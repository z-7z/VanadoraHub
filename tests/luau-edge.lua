-- Luau edge cases that commonly break obfuscators
local t = {}
t.x = 1

-- 1. continue
for i = 1, 5 do
	if i == 3 then continue end
	t.x += i
end

-- 2. compound assignment + type annotations
local function f(a: number, b: number): number
	return a + b
end
t.y = f(2, 3)

-- 3. string interpolation
local name = "world"
t.s = `hello {name} {1 + 1}`

-- 4. generalized iteration (no pairs)
for k, v in t do
	if type(v) == "number" then t.x += 1 end
	break
end

-- 5. if-expression
t.big = if t.x > 3 then "yes" else "no"

-- 6. table spread-ish + varargs
local function g(...): number
	local args = {...}
	return #args
end
t.n = g(1, 2, 3, 4)

-- 7. math.clamp, task.wait are Roblox-only (guarded)
t.clamped = (math.clamp and math.clamp(5, 0, 3)) or 3

return t
