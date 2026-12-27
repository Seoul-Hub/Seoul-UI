# Colorpicker

```lua
local Colorpicker = Group:Colorpicker({
    Title = "Accent Color",
    Desc = "Choose the menu accent color",
    Icon = "palette",
    Value = Color3.fromRGB(53, 112, 232),
    Transparency = 0,
    Flag = "AccentColor",
    Locked = false,
    Callback = function(color, transparency)
        print(color, transparency)
    end,
})
```

The modal provides saturation/value, hue, transparency, hex, and RGB inputs
with Apply/Cancel draft behavior. Config stores hex plus transparency.

Methods: `Set(color, transparency, fireCallback)`, `Open`, `Close`,
`SetTitle`, `SetDesc`, `SetIcon`, `SetPosition`, `SetWidth`, `SetVisible`,
`Lock`, `Unlock`, and `Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
