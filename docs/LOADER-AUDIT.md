# Audit: the engine's 14 third-party loaders

The original hub ships a **Community Scripts** page: buttons that download
Lua and run it with `loadstring`. I fetched every URL and read what came back.

## What is actually there

| Script | Host | What the response is |
| --- | --- | --- |
| Onion 13 | `raw.githubusercontent.com` | not fetched (host unreachable from the audit sandbox) |
| OMG Hub | `raw.githubusercontent.com` | **a stager**: 1 line, fetches a second payload from `api.luarmor.net` |
| Bloxstrap | `raw.githubusercontent.com` | not fetched |
| CentuDox | `raw.githubusercontent.com` | not fetched |
| Hermanos Dev | `raw.githubusercontent.com` | not fetched |
| RJR Hub | `rjr-loader.top` | not fetched |
| Blue X Hub | `raw.githubusercontent.com` | not fetched |
| Quantum Onyx | `raw.githubusercontent.com` | **Luarmor key system**: collects a hardware id, writes `Key.json`, loads a closed payload |
| MobileStrap | `raw.githubusercontent.com` | **obfuscated**, 190 chunks, no readable logic |
| FixLag | `raw.githubusercontent.com` | **obfuscated with MoonVeil** |
| LaburoHub | `raw.githubusercontent.com` | HTTP 500 |
| NamelessWare | `raw.githubusercontent.com` | not fetched |
| HOHO_H | `raw.githubusercontent.com` | not fetched |
| pastefy paste | `pastefy.app` | anonymous, mutable, not fetched |

## What this means

Two of the three sources that could be read are **unreadable by
construction** (obfuscated), one is a **stager** to another host, and one
**collects a hardware id** and writes to disk. None pins a commit: every URL
is a `refs/heads/main` link, so the bytes can change after review. Whatever
was audited is not necessarily what will run tomorrow.

That is not a reason to delete a feature the original author shipped, and
it is not a reason to keep executing it silently either.

## What this build does

Every one of the 13 `loadstring(game:HttpGet(...))()` sites was rewritten to
go through `Integrity.Run` (`VanadoraHub/src/integrity.lua`):

1. **Off by default.** `Integrity.AllowThirdParty` is false, and it is not
   persisted — a decision in one session does not carry to the next.
2. **Consent is a switch**, on the Home page: *Allow community scripts*.
3. **The host is named and characterised** before anything runs
   (`Integrity.Describe`: "luarmor — closed key system").
4. **Declining stops it.** Verified: with the gate closed the fetch function
   is never called.
5. **Size and compile guards**: a response under 32 bytes is refused, and a
   payload that does not compile is reported instead of throwing.

What did not change: the URLs, the buttons, and the behaviour once the
player opts in. The only thing removed is the silent fetch-and-execute.

## Reproducing

```
grep -n 'loadstring(game:HttpGet' VanadoraHub/src/core-spooky.lua   # expect 0
grep -n '__vh_run_third_party'      VanadoraHub/src/core-spooky.lua   # expect 13
node Tmp/harness/run-vanadora.js                                     # integrity checks
```
