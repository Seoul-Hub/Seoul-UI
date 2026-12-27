
# Tab

A Tab is a sidebar page. It can hold Tab Sections, Groups, and Elements
directly.

```lua
local Battle = Window:Tab({
    Title = "Battle",
    Icon = "swords",
    Desc = "Farm, heal and catch",
    Layout = "TwoColumn",
    Locked = false,
    Callback = function(tab)
        print("Opened:", tab.Title)
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `"Tab"` | Sidebar label |
| `Icon` | string/number | `"layout-grid"` | Lucide name, `rbxassetid://...`, or asset id |
| `Desc` | string | `nil` | Hover tooltip and Search text; the sidebar stays icon + title |
| `Layout` | string | `"OneColumn"` | `"OneColumn"` or `"TwoColumn"` for Groups/direct Elements; anything else becomes OneColumn. TwoColumn stacks to one column below 620px content width |
| `Locked` | boolean | `false` | Blocks user clicks and Search selection; `Tab:Select()` still works |
| `Callback` | function | `nil` | `Callback(tab)`; fires only on a real selection change, never on create |

The first Tab created is shown when Home is disabled; otherwise Home
opens first and selecting a Tab fires its Callback.

## Sidebar groups

`Window:TabGroup` is a collapsible sidebar label — not a content
[Group](group.md) and not a Tab Section.

```lua
local Menu = Window:TabGroup({
    Title = "Menu",
    Collapsed = false,
})

local Main = Menu:Tab({
    Title = "Main",
    Icon = "house",
    Callback = function(tab)
        print("Opened:", tab.Title)
    end,
})
```

| TabGroup field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `""` | Label, displayed uppercase |
| `Collapsed` | boolean | `false` | Start collapsed |

TabGroup methods: `SetTitle(title)`, `SetCollapsed(boolean)`,
`Collapse()`, `Expand()`, `Tab(config)`, and `Destroy()` (its Tabs stay,
just ungrouped). Selecting a Tab inside a collapsed TabGroup expands it.

## Tab methods

| Method | Description |
| --- | --- |
| `Tab:Select()` | Open this Tab (allowed while locked); fires Callback only if the page changed |
| `Tab:Section(config)` | Add a [Tab Section](section.md) |
| `Tab:Group(config)` | Add a content [Group](group.md) |
| `Tab:SetLayout(layout)` | `"OneColumn"` / `"TwoColumn"` |
| `Tab:SetTitle(text)` / `Tab:SetIcon(icon)` / `Tab:SetDesc(text)` | Update label, icon, tooltip/Search text |
| `Tab:Lock()` / `Tab:Unlock()` / `Tab:SetLocked(boolean)` | Lock or unlock user selection |
| `Tab:LockAll()` / `Tab:UnlockAll()` | Lock/unlock every Element on this Tab (including its Sections) |
| `Tab:Destroy()` | Destroy its Elements and page; a neighboring Tab (or Home) opens if it was current |

Plus all 15 element factories: Dropdown, Toggle, Tracker, Code, Slider,
Button, Input, Keybind, Information, Paragraph, Colorpicker, Divider,
Segmented, CardGrid, and Pager. A Tracker placed on a Tab renders above
the Section buttons and stays visible across Sections.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
