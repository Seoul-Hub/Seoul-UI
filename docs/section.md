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
`SetLayout`, `LockAll`, `UnlockAll`, `Destroy`, plus `Group` and the element
factories.

---

[← Documentation index](README.md) · [Repository](../README.md)
