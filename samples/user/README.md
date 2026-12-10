# user script sample

The exact snippet:

```lua
print("67")

task.wait(5)

print'Successful Obfuacate'
```

Sealed with the current `fortress` build (11 cipher rounds, quadruple AEAD,
16 shards / 6 decoys, all six guards on). 169,019 B.

## Verified

Executed after sealing with `task.wait` stubbed to record its argument:

```
67
WAIT 5
Successful Obfuacate
ok=true
```

The sealed file contains no readable copy of either string.

## Run it

```lua
local url = "https://raw.githubusercontent.com/z-7z/VanadoraHub/refs/heads/main/samples/Sample-user.lua?t=" .. os.time()
loadstring(game:HttpGet(url, true))()
```

Prints `67`, waits 5 seconds, prints `Successful Obfuacate`.
