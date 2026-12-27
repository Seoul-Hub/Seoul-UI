# Group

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

`Column = 1` or `2` chooses the side in a TwoColumn Section and is ignored
in OneColumn.

`HeaderAction` adds one button at the top-right of the Group header; the
title and header divider shorten so nothing runs under it:

```lua
local Party = Eleons:Group({
    Title = "Party",
    Icon = "users",
    HeaderAction = {
        Title = "Open Eleon Storage",
        Icon = "archive", IconSize = 24,
        Width = 180, Height = 36, Y = 12,
        Callback = function(group)
            print("Open storage")
        end,
    },
})
```

`group:SetHeaderAction(action)` replaces or removes (`nil`) it later.

## Methods

`SetTitle`, `SetIcon`, `SetHeaderAction`, `LockAll`, `UnlockAll`,
`Destroy`, plus all element
factories: Dropdown, Toggle, Tracker, Code, Slider, Button, Input, Keybind,
Information, Paragraph, Colorpicker, Divider, Segmented, CardGrid, and
Pager.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
