# Tab

```lua
local Battle = Window:Tab({
    Title = "Battle",
    Icon = "swords",
    Desc = "Farm, heal and catch",
    Locked = false,
    Callback = function()
        -- Fires only on a real selection change.
    end,
})
```

`Desc` is a hover tooltip and Search text; the visible sidebar design stays
icon + title.

## Sidebar groups

```lua
local Menu = Window:TabGroup({
    Title = "Menu",
})

local Main = Menu:Tab({
    Title = "Main",
    Icon = "house",
})
```

TabGroup methods: `SetTitle`, `SetCollapsed`, `Tab`, and `Destroy`.

## Tab methods

`Select`, `Lock`, `Unlock`, `SetLocked`, `SetTitle`, `SetIcon`, `SetDesc`,
`SetLayout`, `LockAll`, `UnlockAll`, `Destroy`, plus the element factories
and `Section` / `Group`.

A locked Tab blocks user clicks and Search selection; programmatic
`Tab:Select()` is still allowed.

---

[← Documentation index](README.md) · [Repository](../README.md)
