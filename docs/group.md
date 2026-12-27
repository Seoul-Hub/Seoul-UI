
# Group

A Group is the content box inside a Tab or Tab Section: a header (icon +
title + divider) with Elements inside. The box height auto-fits its
visible Elements; hiding or destroying an Element reflows it.

```lua
local AutoFarm = Farm:Group({
    Title = "Auto Farm",
    Icon = "bot",
    Column = 1,
})

AutoFarm:Toggle({
    Title = "Auto Farm",
    Icon = "play",
    Value = false,
    Flag = "AutoFarm",
    Callback = function(value)
        print("Auto Farm:", value)
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `"Group"` | Header title |
| `Icon` | string/number | `nil` | Header icon: Lucide name, `rbxassetid://...`, or asset id |
| `Column` | number | flows to shorter column | `1` or `2` pins the side in a TwoColumn page; ignored in OneColumn |
| `HeaderAction` | table | `nil` | One button at the top-right of the header (below) |

## HeaderAction

The title and header divider shorten so nothing runs under the button.

```lua
local Party = Eleons:Group({
    Title = "Party",
    Icon = "users",
    HeaderAction = {
        Title = "Open Eleon Storage",
        Icon = "archive",
        IconSize = 24,
        Width = 180,
        Height = 36,
        Y = 12,
        Callback = function(group)
            print("Open storage")
        end,
    },
})
```

| HeaderAction field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `""` | Button text |
| `Icon` | string/number | `nil` | Lucide name or asset id |
| `IconSize` | number | `18` | Clamped to 12–32 |
| `Width` | number | `180` | Clamped to 64–320 |
| `Height` | number | `36` | Clamped to 24–48 |
| `Y` | number | `0` | Vertical offset in the header |
| `TextSize` | number | `12` | Button text size |
| `Callback` | function | `nil` | `Callback(group)` on click, through a protected call |

## Methods

| Method | Description |
| --- | --- |
| `Group:SetTitle(text)` / `Group:SetIcon(icon)` | Update the header |
| `Group:SetHeaderAction(action)` | Replace the header button, or remove it with `nil` |
| `Group:LockAll()` / `Group:UnlockAll()` | Lock/unlock every Element in the Group |
| `Group:Destroy()` | Destroy its Elements and the box; the page reflows |

Plus all 15 element factories: Dropdown, Toggle, Tracker, Code, Slider,
Button, Input, Keybind, Information, Paragraph, Colorpicker, Divider,
Segmented, CardGrid, and Pager.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
