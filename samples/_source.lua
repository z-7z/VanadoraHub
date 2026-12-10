-- VanadoraHub protection sample
-- A small, self-contained module used to verify that a sealed build still runs:
-- every function here is pure Luau, nothing touches the Roblox API, so the
-- output can be loaded with plain loadstring() in an executor.
local M = {}

function M.hello(name)
	return "VanadoraHub says hello, " .. tostring(name)
end

function M.sum(a, b)
	return (tonumber(a) or 0) + (tonumber(b) or 0)
end

-- Factorial is the cheapest way to prove the VM's integer path and loop
-- handling survived sealing: 10! overflows nothing and its result is known.
function M.factorial(n)
	n = math.floor(tonumber(n) or 0)
	if n < 0 then
		return 0
	end
	local acc = 1
	for i = 2, n do
		acc = acc * i
	end
	return acc
end

-- Table building exercises the string pool and table literals after decrypt.
function M.describe()
	local parts = {}
	for _, key in ipairs({ "hello", "sum", "factorial" }) do
		parts[#parts + 1] = key .. "=" .. type(M[key])
	end
	return table.concat(parts, " ")
end

M.Version = "1.8.2"
M.Build = "protection-sample"
M.Levels = { L1 = "triple AEAD", L2 = "quadruple AEAD", L3 = "quadruple AEAD + 16 rounds" }

return M
