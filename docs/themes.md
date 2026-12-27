
# Themes

![Seoul UI themes](../assets/showcase-themes.svg)

Built-in themes are **Midnight Blue** (default), **Seoul Midnight**, and
**Seoul Violet**. Pick one at Window creation with
`Theme = "Seoul Violet"`, or switch live with `SeoulUI:SetTheme(...)`;
the whole UI recolors in place, including hover/focus states. Themes are
an API for script makers; there is intentionally no theme picker in
Settings. Semantic colors (destructive red, success green, warning
yellow) never change with the theme.

```lua
SeoulUI:AddTheme({
    Name = "My Theme",
    Accent = "#3570E8",
    Background = "#050B1D",
    Panel = "#0E1C3F",
})

SeoulUI:SetTheme("My Theme")

local name, tokens = SeoulUI:GetTheme()
print(name, tokens.Accent)
print(SeoulUI:GetThemes())

local unsubscribe = SeoulUI:OnThemeChanged(
    function(themeName, themeTokens)
        print("Theme changed:", themeName)
    end)

-- Later:
unsubscribe()
SeoulUI:SetTheme("Midnight Blue")
SeoulUI:RemoveTheme("My Theme")
```

## Custom themes

`AddTheme` takes a partial definition: tokens it does not set inherit
Midnight Blue, and close relatives of a set token (hover, bright accent,
sheet, welcome/window gradients) are derived from it, so a two-color
theme still looks coherent. Token values are a `Color3` or a
`"#RRGGBB"` string. Unknown tokens and invalid values warn and are
ignored instead of silently applying. Re-adding an existing name
replaces its definition.

Valid tokens: `Accent`, `AccentBright`, `Background`, `Sidebar`,
`Header`, `Tab`, `WindowTop`, `WindowMid`, `Panel`, `PanelTop`,
`SheetTop`, `Sheet`, `Deep`, `Element`, `Button`, `ButtonHover`,
`Outline`, `OutlineBright`, `Text`, `TextSoft`, `Muted`, `Dim`, `Icon`,
`Toggle`, `ToggleOff`, `TagTop`, `WelcomeTop`, `WelcomeMid`,
`WelcomeBottom`, `AvatarTop`, `AvatarMid`, `NotifTitle`, `Subtitle`,
and `Black`.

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

SeoulUI:SetTheme("Gradient Theme")
```

Gradient stops are keyed by percent (`"0"`–`"100"`); each stop is a
`{ Color, Transparency }` table or a plain color. The first stop becomes
the accent and the last feeds `AccentBright` unless set explicitly.
`Gradient` returns `nil` when no stop parses.

## Methods

| Method | Returns | Description |
| --- | --- | --- |
| `SeoulUI:AddTheme(definition)` | boolean | Register a partial or complete theme; needs a non-empty `Name` |
| `SeoulUI:SetTheme(name)` | boolean | Apply a registered theme by name; unknown names warn and return `false`. Register custom themes with `AddTheme` first |
| `SeoulUI:GetTheme()` | name, tokens | Active theme name plus its token table (including `AccentGradient` when set) |
| `SeoulUI:GetThemes()` | table | Registered theme names, built-ins first |
| `SeoulUI:RemoveTheme(name)` | boolean | Remove a custom theme; built-ins and the active theme cannot be removed |
| `SeoulUI:OnThemeChanged(callback)` | function | `callback(themeName, tokens)` after every successful `SetTheme`; returns an unsubscribe function |
| `SeoulUI:Gradient(stops, options)` | table/nil | Create a gradient token for `Accent`; `options.Rotation` defaults to 0 |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
