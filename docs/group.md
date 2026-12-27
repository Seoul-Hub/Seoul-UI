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

## Methods

`SetTitle`, `SetIcon`, `LockAll`, `UnlockAll`, `Destroy`, plus all element
factories: Dropdown, Toggle, Tracker, Code, Slider, Button, Input, Keybind,
Paragraph, Colorpicker, Divider, Segmented, CardGrid, and Pager.

---

[← Documentation index](README.md) · [Repository](../README.md)
