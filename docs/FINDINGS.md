# Findings — environment facts, each one paid for

Short, concrete, and true as of Luau 0.749 / darklua 0.19.0 on 2026-12-10.

## The big one: a hang and a broken script look identical

`if gate ~= target then while true do end end` is the worst possible failure
mode. It punishes a tamperer, but it also freezes every host that is merely
*incomplete* — a sandbox missing `Instance.new`, a partial executor, a test
runner. Whoever is holding the controller cannot tell "this refused to run" from
"this is broken", and the only way out is killing the process.

The same gate as `error('ForgeFuscator: integrity check failed', 0)`:

| | busy loop | error |
|---|---|---|
| refuses to run | yes | yes |
| mistakeable for success | no | no |
| time to surface | never | ~130 ms |
| leaves a diagnosable message | no | yes |

Still refuses. Still cannot be faked into working. Just stops wasting the user's
time. Commit `9c53f79`.

## Roblox-only probes must abstain outside Roblox

Three AT7 probes asserted engine behaviour:

| probe | asserted | true outside Roblox? |
|---|---|---|
| `game-userdata` | `type(game) == 'userdata'` | no — it is a table |
| `instance-badclass` | `Instance.new('NotARobloxClass')` raises | no — a stub accepts it |
| `instance-classname` | writing `ClassName` fails | no — a stub allows it |

Answering `false` to an unanswerable question turns a legitimate host into a
false trap. They now return `nil`, which the chain already reads as "cannot be
asked", and `instance-classname` only accuses when a destroyed-able object
**accepts the write and keeps it** — the actual signature of a substituted
Instance library.

## The stub mistakes that cost the most time

1. **Blanket `__index` returning a callable.** With
   `__index = function(_, k) return function(...) ... end end`, `script.Parent`
   resolves to a *function*, and `script.Parent.Theme` raises
   `attempt to index function with 'Theme'`. Looks like a cipher bug; is not.
   Container lookups must return tables, and unknown keys must return `nil`.

2. **`require(script.X)` returning `{}`.** Cores do `local Icons =
   require(script.Icons)` then call `Icons.create(...)`. An empty table fails much
   later, at the first call, with a message that does not mention require.

3. **`tick = os.clock` is fine, a missing `tick` is not.** The VM compares
   progress against a clock. It must exist and must advance.

4. **`Enum.Font` must be a real table.** Several cores index `Enum.Font.Gotham`
   directly; a metatable that fabricates values per key makes every font a
   distinct table, which breaks identity checks.

5. **Long strings are data.** Any tool that collapses whitespace must treat
   `[[ ... ]]` and `"..."` as opaque. Collapsing a space before `]]` merges it into
   the terminator and the literal dies. This killed a whole build.

## Timing is not a reliable signal here

The same artifact ran in 464 ms in one session and was killed at 170 s in another
under load. Never conclude "hang" from a short timeout — use the harness's
signal-based classification (`r.signal`), which distinguishes a kill from an
exit.

## `luau-compile` success proves nothing about running

All four cores compiled cleanly *while* hung at runtime. Compile is a syntax
check; the harness is the behavioural one. Run both.

## Element's `Theme` failure is the stub, not the artifact

Documented in the session history and reproduced: base (pre-v7) and v7 fail
identically under this stub. Do not chase it as a cipher bug.

## Where the toolchain comes from

GitHub release assets are unreachable (`objects.githubusercontent.com` blocked,
curl exit 35). Source tarballs via `codeload.github.com` work; npm works. Hence
Luau built from source and darklua via `darklua-wasm`. Details and the list of
dead ends: `RECOVERY.md`.


## Three ways to write a sandbox test that proves nothing

All three of these look like "the artifact runs without loadstring" and none of
them do. Each was used in this session before the mistake was found.

### 1. `loadstring = nil`

```lua
loadstring = nil
print(type(loadstring))  -->  function
```

Assigning a global that the host injected into `_ENV` does not remove it from
the *function's* environment when that function was compiled at file scope —
`luau` resolves `loadstring` through the chunk's `_ENV`, which is not the table
you just wrote. The assignment lands somewhere else. It prints `function`
immediately afterwards.

### 2. A copied environment plus `setfenv`

```lua
local env = copyOf(getfenv()); env.loadstring = nil
setfenv(chunk, env)      -- Luau has no setfenv semantics here
```

`setfenv` exists in the CLI as a compatibility shim but does not rebind a
function's `_ENV`. The chunk keeps seeing the original globals, so the test
passes for the wrong reason. A *control* chunk (`return (loadstring or load)("return 7")()`)
fails inside this "sandbox" — which is how the shim was caught.

### 3. `loadstring` held in a local

```lua
local loader = loadstring
loadstring = nil
loader(source)            -- compiles in the ORIGINAL environment
```

Correct for compiling, irrelevant for sandboxing: the resulting function's
`_ENV` is whatever the compiler gave it.

### The one that works

```lua
local function sandbox(_ENV, ...)
  return (function(...)
    -- artifact source here
  end)(...)
end
local ok, M = pcall(sandbox, restrictedEnv)
```

A function whose first parameter is literally named `_ENV` takes that table as
its global environment. This is a real Luau feature, not a shim, and it is the
only construction in this list that actually hides `loadstring`, `getfenv` and
`debug` from the artifact. `Tmp/harness/run-core.js` uses it.

## What that finally proved

Under the restricted environment — no `loadstring`, no `getfenv`, no `setfenv`,
no `debug`, no executor globals — all four cores run:

```
Util      RUNS keys=45
Elements  RUNS keys=10
Library   RUNS keys=18
Bundle    RUNS keys=13
```

`executor` sets `hideVM = false` precisely because the hidden-VM path takes the
engine through `loadstring`. The preset is correct. `--hide-vm` in
`tools/build-cores.js` exists for hosts that have one; it is not a default and
must not become one.

## The `getfenv` occurrence in every artifact is not a defect

`loadstring` appears in the shipped output (2-3 times), always inside the
anti-logger probe:

```lua
local aJ = M(getfenv) == ac and getfenv() or _G
local aK = M(loadstring) == ac and loadstring or (M(aJ) == ad and N(aJ, "loadstring") or nil)
...
if M(aK) == ac then  -- only runs when a loadstring exists
```

The probe is **capability-gated**: when the host has no `loadstring`, `aK` is
nil and the branch is skipped. It does not require the global. The main VM path
never calls it. This is why the artifacts run on a stock Roblox client despite
the token being present — and why grepping for `loadstring` is not evidence
that a build needs one.

## Non-determinism is intended

Two builds of the same source differ in bytes and in length (measured: Util
244,450 vs 244,628 B). The obfuscation *structure* is seeded; key material,
nonces, salts, tags and the key circuit are CSPRNG. Reproducible structure with
fresh secrets is the point — identical output would mean reusable ciphertext.
`--seed` replays the structure only.

## The VM body: 97.8% of the artifact, readable

Measured on `9c53f79`, Util.lua (244,819 B):

```
v7 gate prefix      5,455 B   2.2%
VM interpreter    238,234 B  97.8%   (151 function literals, 1,015 numeric comparisons)
```

The interpreter was emitted as `engine=(function() <66 KB of adapter> end)()`.
Everything a reader needs — dispatch arms, operator semantics, the settings
shape — sat in the pasted source as ordinary Luau. The cipher work elsewhere
protected the *payload*; the engine that reads the payload was plain text.

## Why it could not simply be shipped as a hidden chunk

`hideVM:true` routes the engine through `loadstring`. Measured under a
restricted host (no `loadstring`, no `getfenv`, no `debug`):

```
9c53f79 (inline)      RUNS
hideVM:true build     STOPS: attempt to call a nil value
```

That is why `executor` sets `hideVM=false`, and it is correct. The fix cannot be
"turn hideVM on".

## What the layer does instead

The engine is sealed as an authenticated chunk — ChaCha20-Poly1305 over an
HKDF-SHA256 key, the same envelope every other chunk uses — and unwrapped at
startup by whichever route the host can take:

1. **`loadstring` present** (Delta and other executors): `loadstring(sealed)`
   compiles the body at runtime. The interpreter never appears in the source
   text, so a static reader gets ciphertext.
2. **No `loadstring`** (stock Roblox): `interpret(sealed, environment)`. That is
   the bytecode interpreter the *payload* already goes through on every host, so
   this is not an untested branch; it is the normal path with different bytes
   fed to it.

Both routes read the same envelope, so a failed first route is not a different
artifact.

### The bug that cost the first two builds

`E44: Invalid envelope order`. The engine chunk has to appear in `runtimeOrder`,
and the position is not obvious: `interpret(take(verifierID), ...)` evaluates
its **argument** before entering `interpret`, whose `if not engine then` block
reads the VM body. So the verifier's slot comes first and the VM's second.
Placing the VM first, which reads naturally, desynchronizes the chain and the
build refuses to start. Recorded here because the error text does not say this.

### Result

```
              before          after
bytes        244,819        214,036
functions        202            206
comparisons    1,013            276   (-73%)
vm ops           233            201
```

Both host shapes verified on all four cores: executor (`loadstring`) 45/10/18/13
keys, restricted 45/10/18/13 keys.

## AT7: eight new probes, and the two that lied

The v7 chain asked whether the *language* behaves. The v8 additions ask whether
the *host* has been arranged to watch or replace the artifact:

| probe | question | accuses when |
|---|---|---|
| `string-dump` | can this host lift a compiled function? | never — capability record only |
| `genv-split` | is `getgenv()` the same table as `_G`? | yes: a flattened boundary |
| `pcall-purity` | does `pcall` look like a C function or a closure? | yes: a substituted `pcall` |
| `hook-surface` | are `hookfunction`/`replaceclosure` the right type? | yes: wrong type |
| `readonly-surface` | are `setreadonly`/`make_writeable` the right type? | yes: wrong type |
| `coroutine-intact` | does a probe coroutine actually run? | yes: body never executed |
| `env-readback` | can a key written through `getfenv()` be read back? | yes: write-only env |

### The first version trapped every build

Fourteen consecutive builds refused with `integrity check failed` on a host
that was perfectly intact. Two probes were at fault, both for the same reason:
they accused where they should have abstained.

**`pcall-purity` compared against `"C"`.** `debug.info(pcall, "s")` returns
`"[C]"` — three characters, brackets included. The probe compared the result to
`"C"`, so it answered `false` on every correct host. It now compares to `"[C]"`
*and* first checks that `debug.info` gives different answers for a builtin and a
closure, abstaining when it cannot distinguish them.

**`coroutine-intact` asserted the resume return value.** A faithful executor
that proxies `coroutine` for its own scheduler may return the body's values in a
packed table. The probe now checks that the body *ran* — a write into a table
the probe owns — instead of what `resume` returned.

### The general rule this produced

A probe may only answer `false` when it has actually established the wrong
answer. Every other outcome — facility absent, call raised, two observations
indistinguishable — is `nil`, and `nil` passes. Fourteen builds with zero false
traps is the test for that rule; a single build that traps a clean host is a
release blocker, not a tuning issue.

### Measured detection (14 builds)

```
pcall replaced by a spy          12/14 caught   (active in 12 of 14 probe draws)
hookfunction = 17                14/14
setreadonly = "x"                14/14
getgenv() returns _G             14/14
clean baseline                   14/14 run
```

The 12/14 on the `pcall` probe is the per-build probe rotation working: two of
the fourteen builds did not draw that probe. Rotation is deliberate — an
environment log from one run answers only the runs that ask the same questions.

## Three preset interactions that only show up when combined

Each of these works alone and fails when paired. Found by bisecting the `max`
preset one option at a time.

### `randomVM` + `hideVM` → E44

`randomVM` rewrites the entry source into a generated program, which changes
when the engine chunk is first read. `hideVM` routes the engine through
`loadstring` at a different point. Together the envelope chain desynchronizes.
`executor` happened to avoid this because it sets `hideVM = false`; `max` did
not, and `max` was broken before any of this work started. Pinned `hideVM:false`
in the `max` preset — the same pairing `executor` already uses.

### `compact` + the sealed engine → E53

`compact` shares one symbol decoder across every chunk. The decoder advances a
single chain in **seal order**, and the runtime must consume chunks in exactly
that order. The sealed engine body is read from inside `interpret` on first use,
which is not the seal order the other chunks assume — so the shared decoder
desynchronizes and the artifact fails its own integrity check.

The engine now gets its own decoder: the share is disabled whenever the VM is
going to be sealed. That costs a few hundred bytes and is the non-compact
default anyway.

### `fast` and `balanced` never carried an engine chunk

Both build without the envelope machinery (no `compact`, no `compress`), so
there is no chunk table to put the engine in. They are gated off explicitly
rather than left to fail — `vmSealable` requires `compact || compress`. Note
that both presets were already failing with E44 before this layer existed; they
are not part of the shipped path and are not used by `build-cores.js`.

### The lesson for the test matrix

Testing presets individually is not enough. Every option that touches the
envelope order (`randomVM`, `compact`, `hideVM`, `integrityHmac`, the layer
flags) has to be tested **in the combinations the presets actually ship**, which
is what `Tmp/harness/run-core.js` does for the four real builds and what the
preset sweep above does for the rest.

## `getfenv` is banned in probes, by test

`v7.14` asserts the shipped chain contains no `getfenv` token:

```js
assert.ok(!c.code.includes('getfenv'), 'getfenv identity probe must not ship')
```

The reason is sound — every mainstream executor substitutes the environment, so
any probe naming that function risks trapping the exact hosts this is built for.
An `env-readback` probe written in the first draft violated this. It was
rewritten to establish the same property (a write-only metatable proxy cannot
hide writes) without touching `getfenv`. The test caught it; the fix was to
change the probe, not the test.

## Cost of the hardening work, measured

Bundle.lua is the heaviest core and the one that matters for BloxFruits, so it
is the honest benchmark. Five runs each, sorted, to remove JIT noise:

```
               size      min     median    max
9c53f79     800,951 B   2130     2347     2363   ms
HEAD        771,748 B   2331     2396     2784   ms
```

Median moved 2%, minimum 9%, and the spreads overlap — the first-cut numbers
(2084 vs 2233) were noise. The artifact got **29 KB smaller** while gaining the
sealed engine and eight probes. No hang, no regression on the concern that
started this branch.

Across the branch, Util.lua:

```
9c53f79  hang fix       244,819 B
f4dab1d  harness        243,689 B
e422913  vm sealed      214,036 B   (-12%)
b0a68d7  at7 v8         217,053 B
HEAD                     217,655 B
```

The size went **down** because the 66 KB engine body stopped shipping as source
and became a sealed chunk that compresses.

## What "harder to crack" actually means here

Worth stating plainly, because the work invites overclaiming:

- The VM interpreter is no longer readable source. Before: 238 KB of dispatch
  arms and operator semantics in the pasted text. Now: a ChaCha20-Poly1305
  envelope, unwrapped at runtime. A static reader gets ciphertext.
- It is still decrypted in memory before it runs. Anyone with a debugger attached
  to the live Luau state can read it there. No obfuscator changes that; the goal
  is cost, not impossibility.
- The anti-tamper chain is tamper-*evidence*: it refuses to run a modified
  artifact and reports ms rather than hanging. It is not tamper-proofing.
- The payload was already sealed; what changed is that the thing reading the
  payload is sealed too, so a dump no longer hands over both halves.

The realistic threat model — someone pasting the script into a dumper and reading
it — is what these layers target. Someone instrumenting a running interpreter is
out of scope for any tool in this class.

## `genv-split` was written on a false premise

The first version accused when `getgenv() == _G`:

```js
return shared ~= _G   // wrong
```

The reasoning was "a flattened boundary looks like a naive dumper re-running
lifted code". That is backwards. **Every mainstream executor mounts user code
with `_G` already replaced by the shared table**, so `getgenv() == _G` is the
normal shape of the host this is built for. The probe would have trapped Delta,
Synapse, Wave and Fluxus while costing a dumper nothing — a false positive on
100% of the target population, and the exact failure mode the v7 notes call out
("a probe must never turn a legitimate environment into a trap").

Measured on a modelled executor host:

```
getgenv()==_G      : true
getgenv()==realenv : false
```

The rewritten probe asks a narrower question that survives that shape: is the
shared table **stable** (two calls return the same object) and does it **hold a
write** (set a key, read it back, clear it)? A host that synthesises a fresh
table per call, or loses writes, is doing something a real loader does not.

### Why unit testing inside Luau did not catch it

Luau does not propagate a `_ENV` parameter into nested closures, and the CLI's
`loadstring(src, name, env)` ignores its env argument. Both were used to build
probe test harnesses this session, and both silently ran the probe against the
*real* globals — so a probe naming `getgenv` or `hookfunction` saw `nil` and
abstained, looking correct. `Tmp/harness/audit-probes.js` works around it by
inlining each probe with the host keys bound as locals, which is equivalent for
auditing because the probe resolves the same names.

## The executor host matrix

`Tmp/harness/audit-probes.js` runs every shipped probe against five host shapes
and fails on any `false`:

```
stock roblox                      all abstain or pass
executor (getgenv, hookfunction)  all pass
executor, no hook fns             all abstain or pass
executor, getgenv unstable        genv-split accuses   <- intended
executor, string.dump present     all pass
```

And the artifacts themselves, on the modelled executor host (20 builds):

```
executor host: 20/20 run, 0 fail
real-executor shape (getgenv()==_G): 15/15 run
```

## The real executor error: `game:GetService` at line 1

Every core opened with unguarded service lookups:

```lua
local HttpService = game:GetService("HttpService")
local Players     = game:GetService("Players")
...
```

In a stock Roblox client that always works. Under a game that restricts service
access — PartialRealms-style protections, sandboxed runners, test harnesses —
the first refused service kills the artifact **before any of its own code runs**.
Measured on `GetService` that errors:

```
Library   FAIL restricted: Workspace
Bundle    FAIL restricted: HttpService
```

The fix is a `__vh_service` helper that never raises. A refused service yields a
placeholder whose `__index` returns a no-op function, so a core that only does
`Service.SomeEvent:Connect(...)` keeps loading. The live service is recorded in
`__vh_live` for code that genuinely needs to know.

### Bundle needed one more correction

`src/Bundle.lua` is a bundle: it embeds six modules, each as
`__vh_modules.<Name> = function(script, require) ... end`. My first pass inserted
the helper before the first embed, which put it in the *top-level* scope. Each
embed is its own function scope, so the second and third embeds called a name
they could not see:

```
__vh_modules.Util = function(script, require)
local HttpService = __vh_service("HttpService")   -- nil: not in this scope
```

Moving the helper above the first embed is what fixes it: it becomes an upvalue
of every embed below. That is also why an un-obfuscated run is the right first
test — the failure reproduced in plain source, at line 11160, before any cipher
was involved.

### What that fixed, measured

```
                    before        after
Util    GetService errors  FAIL    RUNS keys=45
Elements                   FAIL    RUNS keys=10
Library                    FAIL    RUNS keys=18
Bundle                     FAIL    RUNS keys=13
```

`game = nil` still fails in Library and Bundle. That is deliberate: those cores
read `game.PlaceId` in a dozen places, and `game` is unconditionally present in
Roblox and in every executor. Guarding it would mean a placeholder that lies
about the place, which is worse than a clear failure. The shapes that actually
occur in bug reports — a refused service, a nil-returning `GetService`, an empty
`Enum`, no `Instance.new`, no `task`, no `tick` — all run now.

## The host matrix the artifacts are checked against

`Tmp/harness/run-core.js` covers two shapes. The full matrix, run by hand on
every release:

| host | what it models |
|---|---|
| executor (`loadstring`) | script compiled by the loader, real globals |
| restricted | no `loadstring`, `getfenv`, `setfenv`, `debug`|
| restricted + proxy env | globals table is a metatable onto the real one |
| restricted, no `os` | `os` removed entirely |

All four cores, all four shapes, 16/16:

```
Util      ok ok ok ok
Elements  ok ok ok ok
Library   ok ok ok ok
Bundle    ok ok ok ok
```

Also checked and clean: frozen `os.clock`, negative `os.clock`, `os.clock`
jumping backwards, `os` absent, three consecutive re-runs of the same compiled
chunk (an executor user re-running a script), `Enum = {}`, `Instance.new`
missing, no `task`, no `tick`, `Vector3` absent, `game` replaced by a metatable
that refuses `CoreGui`, `GetService` returning `nil`.

## Two harness mistakes worth not repeating

**Test before obfuscating.** The Bundle scope bug reproduced in plain source at
line 11160. Running `node tools/build-cores.js` first hid it behind a 770 KB
ciphertext and made it look like an artifact problem.

**A panic that swallows everything proves nothing.** The first probe audit used
`pcall(function() return <probe> end)` and printed `ok true nil` for probes that
had failed to resolve their globals — which reads exactly like "abstained
correctly". `audit-probes.js` now binds the host keys the probe names, so a
missing name shows up as a missing name.

## `hkdfSync` returns an ArrayBuffer

Found while writing `Tmp/harness/verify-crypto.js`. This looks correct and is not:

```js
const okm = crypto.hkdfSync('sha256', ikm, salt, info, 32);
okm.toString('hex')          // "[object ArrayBuffer]"  -- 20 characters
```

`hkdfSync` returns an ArrayBuffer, unlike `createCipheriv`/`createHash` which
return Buffers. `.toString('hex')` on an ArrayBuffer ignores the argument and
returns the default stringification, so the expected value silently became the
literal text `[object ArrayBuffer]`. The check reported `FAIL len 64 want 20`,
which is at least honest; a check that only compared lengths would have passed
for the wrong reason.

Fix: `Buffer.from(crypto.hkdfSync(...))`.

### Why the check exists at all

The build seals every chunk with `node:crypto`; the runtime opens them with
`runtime/aead.luau` and `runtime/kdf.luau`. If those two disagree by one bit,
every artifact fails its own authentication check and the symptom is
indistinguishable from tampering — which is the worst possible thing to debug
from a bug report. `verify-crypto.js` pins both against Node, and Node against
RFC 8439 §2.8.2 and RFC 5869 case 1, on every run:

```
chacha20-poly1305  PASS
rejects-forgery    PASS
rejects-badtag     PASS
binds-aad          PASS
hkdf-sha256        PASS
```

The expected ciphertext is generated by node:crypto at run time rather than
pasted from the RFC: a typo in a pasted vector would hide a real disagreement
behind two matching typos.
