
# Load Seoul UI

Load the library with `loadstring`. Loading `SeoulUI.lua` only returns
the `SeoulUI` table; it does not create a Window by itself. Re-executing
destroys the previous Window properly instead of stacking GUIs.

```lua
local SeoulUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Seoul-Hub/Seoul-UI/main/SeoulUI.lua"))()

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

## `SeoulUI` table

| Field / method | Type | Description |
| --- | --- | --- |
| `SeoulUI.Version` | string | `"0.1.0"` |
| `SeoulUI:CreateWindow(config)` | function | Create the Window; see [Window](window.md) |
| `SeoulUI:Notify(config)` | function | Toast on the current Window; warns and returns `false` before a Window exists |
| `SeoulUI:Popup(config)` | function | One-shot modal on the current Window; returns boolean |
| `SeoulUI:Dialog(config)` | function | Reusable dialog object, or `nil` before a Window exists |
| `SeoulUI:AddTheme` / `SetTheme` / `GetTheme` / `GetThemes` / `RemoveTheme` / `OnThemeChanged` / `Gradient` | functions | See [Themes](themes.md) |
| `SeoulUI.GameAbbreviation(name)` | function | Game-name badge abbreviation, e.g. `"Eleons"` → `"ELE"` |

## Executor requirements

| Feature | Needs |
| --- | --- |
| Config save/load | `writefile` / `readfile` / `makefolder` (plus `isfile` / `listfiles` / `delfile` for listing and deleting) |
| Copy buttons | `setclipboard` (or `toclipboard` / `set_clipboard` / `syn.set_clipboard`) |
| FPS Cap | `setfpscap` |
| Auto Execute | `queue_on_teleport` (or equivalent) + `AutoExecuteCode` |
| GUI outside PlayerGui | `gethui` (falls back to CoreGui, then PlayerGui) |
| Executor name in Home | `identifyexecutor` (or `getexecutorname`) |
| Lucide icons | `game:HttpGet` to the lucide-roblox release; letter-chip fallbacks if it fails |

Optional features degrade honestly when a function is missing: config
calls return `false` instead of erroring, and copy reports failure
instead of claiming success. Android and executor coverage is not fully
tested yet in v0.1.0 beta.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
