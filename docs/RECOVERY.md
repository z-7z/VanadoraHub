# Recovery — what to run after the sandbox wipes itself

The workspace resets periodically. `/tmp` is always lost; the checkout and its
committed history survive. This directory exists so the *build environment* is
reproducible too, not just the code.

## Three commands

```bash
bash Tmp/tools/restore-tools.sh      # ~2 min: Luau from source + darklua via wasm
bash Tmp/tools/build-all.sh          # build, run under a Roblox harness, repackage
bash Tmp/tools/verify-all.sh         # crypto, probes, runtime, compile, watermark, suite
```

`verify-all.sh` is the release gate: six independent checks, nonzero exit on any
failure. `build-all.sh` builds; `verify-all.sh` decides whether the result may
ship.

## If the checkout is reset

This happened once mid-branch: the working tree came back at the base commit
with every later commit missing locally. The work was not lost — it is on the
remote — but it looks alarming. Two commands:

```bash
git fetch origin
git reset --hard origin/arena/6e432894-testlib
```

Then re-run `restore-tools.sh`, because `ForgeFuscator/.tools/` is ignored and
does not survive a reset.

## Why it is not just `npm run setup`

`ForgeFuscator/scripts/setup.js` downloads official release ZIPs. Those live on
`objects.githubusercontent.com`, which this sandbox cannot reach — `curl` exits
35 (SSL) on every attempt. Confirmed again on 2026-12-10.

What *is* reachable:

| host | status | what it gives us |
|---|---|---|
| `github.com` | 200 | API, redirects (but assets go to the blocked host) |
| `codeload.github.com` | 200 | **source tarballs** — the way in |
| `api.github.com` | 200 | release metadata |
| `registry.npmjs.org` | 200 | **darklua-wasm** — the real engine, as wasm |
| `objects.githubusercontent.com` | blocked | release binaries end here |

So: Luau is **built from source** (it has a plain Makefile, ~90 s), and darklua
is **the wasm build of the same Rust crate**, wrapped in a shim that speaks the
`darklua process <in> <out> --config <json>` CLI.

### Both are the real thing, not stand-ins

- Luau from source at tag `0.749` is the same C++ the binaries are built from.
- `darklua-wasm` wraps `darklua`'s own Rust code. `process_code(code, cfg)` runs
  the genuine `rename_variables` / `remove_comments` / `remove_spaces` rules, not
  a regex approximation. That matters: an earlier hand-written minifier merged a
  `]]` inside a long string and broke every artifact.

## What was tried and does not work

Recorded so nobody spends an hour on it again.

| approach | outcome |
|---|---|
| `curl` the release ZIP from `github.com/.../releases/download/...` | 302 → blocked host → exit 35 |
| `npm run setup` | "fetch failed" (same host) |
| `cargo build` darklua | no `cargo`/`rustc` in the image |
| hand-written `darklua` replacement | broke artifacts; see the `]]` note above |
| `darklua` npm package | does not exist (404) |
| `npm view darklua-wasm version` | **0.1.0 — this is the one that works** |

## Verifying a rebuild

`Tmp/harness/run-core.js` runs each core under `roblox-stub.luau` and prints
PASS / RUNTIME-FAIL / HANG. A rebuild that "looks fine" but hangs is exactly the
failure mode that produced the two v7 fixes in commit `9c53f79`, so this check is
not optional.

Expected today:

```
Util      PASS           ...ms   OK keys=45
Library   PASS           ...ms   OK keys=13
Bundle    PASS           ...ms   OK keys=13
Elements  RUNTIME-FAIL   ...ms   needs a fuller stub (see below)
```

Elements still fails on `attempt to index function with 'Theme'`. That is a
limitation of `roblox-stub.luau`, not of the artifact: `script` is an `inst()`
whose `__index` must not hand back a callable for container keys, and the
`require(script.Parent.Theme)` chain in `src/Elements.lua` exercises exactly that
path. In the real engine `script.Parent` is an Instance, not a function. Fixing
the stub means making `inst()` return a table for `Parent` specifically.

## Files here

| path | why it matters |
|---|---|
| `tools/restore-tools.sh` | rebuilds Luau + the darklua shim |
| `tools/build-all.sh` | build → run → package, one command |
| `harness/roblox-stub.luau` | the faithful Roblox surface, with every gotcha documented inline |
| `harness/run-core.js` | executes a core under the stub and classifies the result |
| `docs/RECOVERY.md` | this file |
| `docs/FINDINGS.md` | the environment facts that cost the most time |
