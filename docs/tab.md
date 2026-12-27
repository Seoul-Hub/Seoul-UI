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
`SetLayout`, `LockAll`, `UnlockAll`, `Destroy`, plus `Section` / `Group` and
all element factories: Dropdown, Toggle, Tracker, Code, Slider, Button,
Input, Keybind, Paragraph, Colorpicker, Divider, Segmented, CardGrid, and
Pager. A Tracker placed on a Tab renders above the Section buttons and stays
visible across Sections.

A locked Tab blocks user clicks and Search selection; programmatic
`Tab:Select()` is still allowed.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
