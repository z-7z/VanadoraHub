# Protection tests (Luau only)

Every case here is valid **Luau**. `run-protection-tests.sh` compiles each one
with the official compiler first: a case that does not compile is a bug in the
test, not a protection result, and the script fails loudly instead of reporting
a false pass.

| Case | What it covers |
|---|---|
| `luau-edge.lua` | `continue`, `+=`, type annotations, string interpolation, generalized iteration, `if`-expressions, varargs |
| `roblox-surface.lua` | Roblox globals, `Color3`/`UDim2`/`Vector2`/`CFrame`, `task.*`, `typeof`, `game:HttpGet`, `string.format` |

Each case is sealed at all three levels and the sealed output is compiled again.

```
$ bash tests/run-protection-tests.sh
  luau-edge       source compiles
  luau-edge       L1 sealed+compiles
  luau-edge       L2 sealed+compiles
  luau-edge       L3 sealed+compiles
  roblox-surface  source compiles
  roblox-surface  L1 sealed+compiles
  roblox-surface  L2 sealed+compiles
  roblox-surface  L3 sealed+compiles

passed: 6   failed: 0
```

`roblox-surface.lua` was also executed after sealing: all 7 service names,
all 10 Roblox constructors and `string.format` survived intact.

## Why Luau-only matters

The compiler is the source of truth. Lua 5.1 constructs (`setfenv`/`getfenv`
calls, `goto`, `module`, `unpack`) either do not exist on Roblox or behave
differently. The obfuscator emits a guarded probe instead:

```lua
local at = M(getfenv) == aa and M(setfenv) == aa
if at then ... end
```

`M(getfenv)` is a type check, so on Roblox the block is skipped. Anything that
calls `getfenv` unguarded would break.
