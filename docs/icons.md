# Icons

Most `Icon` fields accept three forms:

```lua
Icon = "map"
Icon = "rbxassetid://123456789"
Icon = 123456789
```

Lucide names use kebab-case, for example `map-pin`, `heart-pulse`, and
`circle-check`. Lucide glyphs follow the theme and selected state. Asset
icons are never tinted.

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

Segmented options and CardGrid items accept the same icon forms
(`Icon = "flame"` or an asset id; CardGrid items may use `Image` instead).
Lucide icons follow the theme; asset images are never tinted.

Icons are loaded at runtime from lucide-roblox. If that download fails,
letter-chip fallbacks keep the UI usable.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
