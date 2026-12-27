# Themes

![Seoul UI themes](../assets/showcase-themes.svg)

Built-in themes are **Midnight Blue** (default), **Seoul Midnight**, and
**Seoul Violet**. Pick one at Window creation with
`Theme = "Seoul Violet"`, or switch live with `SeoulUI:SetTheme(...)`.
Themes are an API for script makers; there is intentionally no theme picker
in Settings.

```lua
SeoulUI:AddTheme({
    Name = "My Theme",
    Accent = "#3570E8",
    Background = "#050B1D",
    Panel = "#0E1C3F",
})

SeoulUI:SetTheme("My Theme")
print(SeoulUI:GetTheme().Name)
print(SeoulUI:GetThemes())

local unsubscribe = SeoulUI:OnThemeChanged(function(theme)
    print("Theme changed:", theme.Name)
end)

-- Later:
unsubscribe()
SeoulUI:RemoveTheme("My Theme")
```

Partial custom themes inherit Midnight Blue. Unknown tokens and invalid
values warn instead of silently applying. Built-in themes and the active
theme cannot be removed.

## Gradient accent

```lua
SeoulUI:AddTheme({
    Name = "Gradient Theme",
    Accent = SeoulUI:Gradient({
        ["0"] = { Color = "#3570E8", Transparency = 0 },
        ["100"] = { Color = "#45D8F2", Transparency = 0 },
    }, {
        Rotation = 45,
    }),
})
```

## Methods

| Method | Description |
| --- | --- |
| `SeoulUI:AddTheme(definition)` | Register a partial or complete theme |
| `SeoulUI:SetTheme(nameOrTable)` | Apply a registered name or partial table |
| `SeoulUI:GetTheme()` | Return the active theme tokens |
| `SeoulUI:GetThemes()` | Return registered theme names |
| `SeoulUI:RemoveTheme(name)` | Remove a non-built-in, inactive theme |
| `SeoulUI:OnThemeChanged(callback)` | Subscribe; returns an unsubscribe function |
| `SeoulUI:Gradient(stops, options)` | Create a gradient token |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
