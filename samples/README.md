# Protection samples

The same module (`hello`, `sum`, `factorial`, `describe`, `Version`, `Levels`)
sealed at each of the three tiers, generated from the **current** obfuscator:
16 shards + 6 decoy shards, `cipherRounds` wired through `createCipherSuite`,
`BST_DECOY_COUNT_V4 = 192`.

| Level | Options | Size | Load | Asserts |
|---|---|---|---|---|
| 1 | `fortress` · 10 rounds · triple AEAD | 167,761 B | 0.004s | 6/6 |
| 2 | `fortress` · 11 rounds · quadruple AEAD | 172,566 B | 0.004s | 6/6 |
| 3 | `fortress` · 16 rounds · quadruple AEAD | 173,149 B | 0.005s | 6/6 |

All three were executed after sealing. Every assert passed on every tier:

```
hello      -> "VanadoraHub says hello, test"
sum(2,40)  -> 42
factorial(10) -> 3628800
describe() -> "hello=function sum=function factorial=function"
Version    -> "1.8.2"
Levels.L3  -> "quadruple AEAD + 16 rounds"
```

Sealed output carries **zero** readable copies of those strings
(`grep 'VanadoraHub says hello'` = 0), is a single line, and opens with the
`--[==[ ForgeFuscator v6.0-beta | … ]==]` header.

## Test it

`TestLib` is **private**, so a Roblox game server cannot download from it — that
URL returns 404 for an anonymous client. Run the public sync once and the
samples are reachable at `z-7z/VanadoraHub`:

```bash
cd ~/TestLib && git fetch origin && git reset --hard origin/main && bash sync-public.sh
```

Then paste **one** of these into your executor:

```lua
-- LEVEL 1
local url = "https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/samples/Sample-L1.lua"
local M = loadstring(game:HttpGet(url .. "?t=" .. os.time(), true))()

print(M.hello("test"))       --> VanadoraHub says hello, test
print(M.sum(2, 40))          --> 42
print(M.factorial(10))       --> 3628800
print(M.describe())          --> hello=function sum=function factorial=function
print(M.Version)             --> 1.8.2
print(M.Levels.L3)           --> quadruple AEAD + 16 rounds
```

Swap `L1` for `L2` or `L3` to compare. All three must print the same six lines.

### Checking every tier in one paste

```lua
local base = "https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/samples/"
local expected = {
	hello = "VanadoraHub says hello, test",
	sum = 42,
	factorial = 3628800,
	describe = "hello=function sum=function factorial=function",
	version = "1.8.2",
}

for level = 1, 3 do
	local url = base .. "Sample-L" .. level .. ".lua?t=" .. os.time()
	local M = loadstring(game:HttpGet(url, true))()
	local ok = M.hello("test") == expected.hello
		and M.sum(2, 40) == expected.sum
		and M.factorial(10) == expected.factorial
		and M.describe() == expected.describe
		and M.Version == expected.version
	print("L" .. level, ok and "PASS" or "FAIL")
end
```

Expected:

```
L1 PASS
L2 PASS
L3 PASS
```

## Regenerate

```bash
export LUAU_COMPILE=/path/to/luau-compile
export DARKLUA=/path/to/darklua
node samples/generate.js
```

`samples/_source.lua` is the input. The generator uses the same `LEVELS` values
`tools/build-cores.js` uses.
