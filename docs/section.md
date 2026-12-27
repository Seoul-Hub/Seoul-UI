# Tab Section

```lua
local Farm = Battle:Section({
    Title = "Farm",
    Icon = "sprout",
    Desc = "Wild, Enraged and Keeper farming",
    Layout = "TwoColumn",
    Locked = false,
    Callback = function()
        -- Fires only on a real selection change.
    end,
})
```

`Layout` is `"TwoColumn"` or `"OneColumn"`. Section buttons are 120×40 and
scroll horizontally when they overflow.

## Methods

`Select`, `Lock`, `Unlock`, `SetLocked`, `SetTitle`, `SetIcon`, `SetDesc`,
`SetLayout`, `LockAll`, `UnlockAll`, `Destroy`, plus `Group` and all element
factories: Dropdown, Toggle, Tracker, Code, Slider, Button, Input, Keybind,
Paragraph, Colorpicker, Divider, Segmented, CardGrid, and Pager. A Tracker
placed on a Section renders below the Section buttons, only on that page.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
