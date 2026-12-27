# Dropdown

```lua
local Dropdown = Group:Dropdown({
    Title = "Select Map",
    Desc = "Choose a farming map",
    Icon = "map",
    Values = { "Lobby", { Title = "Map 1", Icon = "map" } },
    Value = "Lobby",
    Placeholder = "Select...",
    Multi = false,
    AllowNone = false,
    Search = true,
    Flag = "Map",
    Locked = false,
    Callback = function(value)
        print(value)
    end,
})
```

With `Multi = true`, `Value` and the Callback value are tables of selected
titles. Search is merged into the dropdown; `Search = false` hides it.

Methods: `Set`, `Select`, `Refresh(values)`, `SetPlaceholder`,
`SetSearchEnabled`, `Open`, `Close`, `Toggle`, `SetTitle`, `Lock`, `Unlock`,
`SetPosition`, `SetWidth`, and `Destroy`.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
