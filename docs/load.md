# Load Seoul UI

```lua
local SeoulUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Seoul-Hub/Seoul-UI/main/SeoulUI.lua"))()
```

Loading `SeoulUI.lua` only returns the `SeoulUI` table. It does not create a
Window by itself.

```lua
print(SeoulUI.Version) -- "0.1.0"

local Window = SeoulUI:CreateWindow({
    Title = "My Hub",
    Tag = { Icon = "sparkles", Text = "v0.1.0 beta" },
    Logo = "moon",
    Folder = "MyHub",
    Theme = "Seoul Midnight",
    ToggleKey = Enum.KeyCode.RightShift,
    ConfirmClose = true,
    BlockGameInput = true,
})
```

## Executor requirements

| Feature | Needs |
| --- | --- |
| Config save/load | `writefile` / `readfile` / `makefolder` |
| Copy buttons | `setclipboard` or an equivalent |
| FPS Cap | `setfpscap` |
| Auto Execute | `queue_on_teleport` + `AutoExecuteCode` |
| GUI outside PlayerGui | `gethui` (falls back to PlayerGui) |
| Executor name in Home | `identifyexecutor` |

Optional features degrade honestly when a function is missing. Android and
executor coverage is not fully tested yet in v0.1.0 beta.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
