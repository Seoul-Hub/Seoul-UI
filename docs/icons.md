
# Icons

Most `Icon` fields accept three forms:

```lua
Icon = "map"                    -- Lucide name
Icon = "rbxassetid://123456789" -- asset string
Icon = 123456789                -- numeric asset id
```

Lucide names use kebab-case, for example `map-pin`, `heart-pulse`, and
`circle-check`. Lucide glyphs follow the theme and selected state.
Asset icons are never tinted.

```lua
Group:Toggle({
    Title = "Auto Farm",
    Icon = "play",
    Value = false,
    Callback = function(value)
        print("Auto Farm:", value)
    end,
})
```

## Where icons are accepted

| Place | Notes |
| --- | --- |
| Window `Logo`, `Tag.Icon` | Logo falls back to the Seoul planet mark when unset/invalid |
| Tab / Section / Group `Icon`, Group `HeaderAction.Icon` | Structure icons |
| Element `Icon` (Toggle, Slider, Button, Input, Keybind, Paragraph, Colorpicker, Segmented, Pager, Tracker, Code) | Row/header icon |
| Dropdown option `Icon` / `Image` | Per-row icon; `Image` (asset only) wins over `Icon` |
| Segmented option `Icon` / `Image` | Per-pill icon |
| CardGrid item `Image` / `Icon` | Card image; `Image` wins over `Icon` |
| Paragraph `Image` / `Thumbnail`, button `Icon` | Box image, large thumbnail, button icon |
| Popup/Dialog `Icon`, button `Icon` | `IconThemed` tints Lucide only |
| Notification `Icon` | Defaults to the Kind icon |
| Tracker `RightIcon` | Plain header icon beside `RightText` |

Dropdown values can carry their own icons:

```lua
Group:Dropdown({
    Title = "Select Map",
    Values = {
        { Title = "Map 1", Icon = "map" },
        { Title = "Map 2", Icon = "rbxassetid://123456789" },
        { Title = "Map 3", Icon = 123456789 },
    },
    Callback = function(value)
        print(value)
    end,
})
```

## Loading and fallback

Lucide icons are loaded at runtime from the lucide-roblox release
(`game:HttpGet`, with a short bounded wait so a slow download never
blocks the UI). If that download fails, or a name is unknown,
letter-chip fallbacks keep the UI usable. Asset icons do not depend on
that download.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
