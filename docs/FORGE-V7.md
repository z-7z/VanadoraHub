# ForgeFuscator v7

v7 is this repository's own derivative of the ideas in **Eatfuscator 0.56.7**
(`github.com/tienxida112-blip/Eatfuscator`, MIT). The upstream tree was read, not
modified. Two layers were rebuilt against this codebase's existing emitter; the
rest of the v5.2 pipeline is unchanged.

```
banner:  do local F={n=[[ForgeFuscator]],v=[[6.0-beta]]}end;
```

The banner is a statement, not a comment. `--` attribution dies the moment a
dumper strips comments, which is the one tool it is supposed to survive; a
`do ... end` block around a local table does not. It parses, allocates one table
at chunk start, and binds nothing outside its own scope, so it cannot collide
with or change the artifact.

The label (`6.0-beta`) and the engine identity (`BUILD_VERSION = 'v7'`) are
deliberately separate: the stamp is branding, the engine version is what the
audit, the CLI and the version-sensitive tests key off. Renaming the engine to
match a label would misreport what the artifact actually is.

## What v7 adds

### 1. AT7 — tag-folded anti-tamper chain

`server/core/v7-anti-tamper.js`, wired in `server/core/obfuscator.js` and
consumed by `server/core/luraph-emitter.js`.

The pre-v7 guard set was boolean: probe → true/false, compare, move on. Patching
one branch defeats it. AT7 replaces the boolean with three coupled changes.

**Tags, not booleans.** Each probe answers with a per-build random nonce. The fold
multiplies the *match* into a running seed:

```
seed = (seed*33 + matched*salt[i] + (i+1)*5) % 2^24
```

Replacing a probe with `return true`, or moving a probe to another slot, changes
the answer, because the tag travels with the probe and the array index does not.

**Salts and tags are derived, not stored.** A literal 16-entry array is the exact
"big numeric array" fingerprint the v5.2 zero-exposure rule forbids, and it hands
a reader the whole chain. The artifact carries four LCG constants and regenerates
the sequence at run time; the build fold replays the same recurrence. Both sides
draw those constants **once** — drawing them twice produces a chain that traps an
intact artifact, which is the bug this comment exists to prevent.

**No type literals.** `type(x) == "table"` would put the word `table` in the
artifact. Every such comparison builds the word from byte codes instead, so the
zero-type-literal guarantee still holds.

**The verdict feeds the VM, it is not just compared.** The rolling-state seed of
the Luraph table envelope is emitted as `rollInit + (residue - target)`. On an
intact host the offset is exactly 0, so the state machine starts where it always
did. Anything else shifts the start state and the micro-VM walks to a decoy
state and never leaves. A stripped chain leaves the residue name undefined, and
the arithmetic raises.

### 2. Decoy opcode table bank

`server/core/v7-opcode-tables.js` and `server/core/v7-vm-build.js`.

The build already had two things the upstream `Vm/Image/tables.js` was reaching
for, so this is an addition rather than a replacement:

* `custom-vm.js` emits a per-build **binary comparison tree** dispatcher whose
  comparison space passes through a per-tree bijective transform. Opcode values
  are not recoverable from dispatch shape.
* `opcode-remap.js` pushes compiled chunk opcodes through a per-build bijection of
  the whole 0..255 byte range, with the inverse carried in engine settings.

What neither provides is **ambiguity**. A bijection is one permutation; invert it
and everything lines up. The bank ships 4–8 tables of 256 slots that *disagree*:

* every live opcode appears exactly once in every table, at a seeded slot;
* the remaining slots hold filler values the build never emits;
* consecutive protos never dispatch through the same table;
* every pair of tables differs on at least 75% of slots.

Reading a stream with the wrong column still yields bytes, still yields a
program, and yields the wrong program. `auditBank()` enforces all four
properties at build time; a bank that fails the audit aborts the build rather
than shipping, because a degenerate bank is worse than no bank.

## Verified behaviour

Run `node --test ForgeFuscator/tests/v7-forge-vm.test.js` with
`LUAU_COMPILE`, `LUAU_RUN` and `DARKLUA` set. 11 tests, all passing.

| Mutation | Result |
|---|---|
| pristine build | runs |
| salt recurrence constant +1 | trapped |
| chain block deleted | trapped |
| residue forced to 0 | trapped |
| **residue pinned to the real target** | **runs** |
| **fault gate deleted, coupling intact** | **runs** |

The last two rows are asserted in the suite as `documented limitation`, on
purpose. See below.


## Host compatibility (Roblox, executors, bare Luau)

The artifact must run on three kinds of host. They differ in one way that matters:
what the chunk's global environment contains.

| Host | loadstring | tick | Result |
|---|---|---|---|
| Roblox script | absent | present | runs |
| Executor (Delta, Codex, …) | present, chunk loaded under a substituted env table | present | runs |
| Bare Luau | absent | absent | runs |

Three bugs were found and fixed by testing against these, all of them the same
shape: **a guard that reads a global before checking it exists turns a good host
into a trap.**

* `os.clock` was captured with a bare `local f = os.clock`. On a host with no
  `os` that raises on the artifact's first line. It is now resolved through a
  guarded lookup with a counter fallback, so the timing ratios still mean
  something where a clock exists and are skipped where it does not.
* `tick` was likewise read by name. It is Roblox-only; a bare Luau host has none.
  Resolved out of the host's actual global table, with the same fallback.
* AT7 treated "the probe could not be evaluated" as tampering. That is wrong on
  every sandboxed executor: `getfenv()` identity checks cannot be answered under
  a substituted environment, so the chain failed on exactly the hosts we target.
  A probe now has three outcomes — `true` passes, `false` is tampering, and
  raised/`nil` means "cannot be asked here" and passes. The `getfenv` identity
  probe was removed outright: it was unanswerable on every real executor and
  cost a dumper nothing.

The suite covers all of it (`v7.11`–`v7.15`): loadstring present, loadstring
absent, no `tick`, fail-open probes, and a static check that no shipped probe
indexes a nil-able library without a guard.

**Luau version.** Verified against the 0.7xx API surface (0.749 is current
upstream): `buffer.readstring`/`writestring`, `vector.create`, `table.clone`,
`string.split`, `bit32.byteswap`, `math.lerp`, `utf8.char`, `coroutine.close`,
`__len`/`__iter` metamethods and `continue` all present and exercised.

## Limits — read this before trusting v7

**This is tamper-evidence, not tamper-proofing.** Anyone holding the text can
disable any textual check. What the layers do is raise the cost and make a dump
ambiguous:

* pinning the verdict requires reading the artifact to find the target word,
  finding where the residue is assigned, and rewriting the assignment — and it
  must be redone per build, because the name, target and constants are all
  per-build;
* deleting the gate leaves the `rollInit + (residue - target)` coupling, so the
  build still has to be edited in two places that do not look related;
* an instrumented interpreter still observes decoded opcodes at dispatch time.
  Nothing here defeats that, and no source-level obfuscator can.

**Do not put secrets in a shipped artifact.** The v5.2 README said this and v7
does not change it.

## Relationship to upstream

Eatfuscator 0.56.7 is MIT-licensed. Its `attestLua` (a tag-carrying check chain
whose residue salts the interpreter), `tables.js` (contradictory opcode tables)
and `dispatch.js` (reorderable dispatch) informed this work. No Eatfuscator file
is vendored: the modules here are written against this repository's emitter,
its zero-literal constraints and its test harness, and the upstream repository
was not modified in any way.

## Files

| Path | Role |
|---|---|
| `server/core/v7-anti-tamper.js` | AT7 probe catalogue, fold, chain emitter |
| `server/core/v7-opcode-tables.js` | table bank, dispatch reordering, permutation codec |
| `server/core/v7-vm-build.js` | bank planning, per-proto assignment, build-time audit |
| `server/core/obfuscator.js` | builds AT7, gates the artifact, passes the offset to the envelope |
| `server/core/luraph-emitter.js` | `stInit = rollInit + (residue - target)` |
| `server/core/guard-scatter.js` | `BUILD_VERSION = 'v7'` |
| `tests/v7-forge-vm.test.js` | 11 tests, including the tamper matrix above |
