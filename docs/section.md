
# Tab Section

A Tab Section is a sub-page inside a Tab, switched by the 120×40 Section
buttons under the header (they scroll horizontally when they overflow).
It can hold Groups and Elements directly.

```lua
local Farm = Battle:Section({
    Title = "Farm",
    Icon = "sprout",
    Desc = "Wild, Enraged and Keeper farming",
    Layout = "TwoColumn",
    Locked = false,
    Callback = function(section)
        print("Opened section:", section.Title)
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `"Section"` | Section button label |
| `Icon` | string/number | `nil` | Lucide name, `rbxassetid://...`, or asset id |
| `Desc` | string | `nil` | Search text |
| `Layout` | string | `"OneColumn"` | `"OneColumn"` or `"TwoColumn"`; anything else becomes OneColumn. TwoColumn stacks below 620px content width |
| `Locked` | boolean | `false` | Blocks user clicks and Search selection; `Section:Select()` still works |
| `Callback` | function | `nil` | `Callback(section)`; fires only on a real selection change, never on create |

## Methods

| Method | Description |
| --- | --- |
| `Section:Select()` | Open this Section within its Tab |
| `Section:Group(config)` | Add a content [Group](group.md) |
| `Section:SetLayout(layout)` | `"OneColumn"` / `"TwoColumn"` |
| `Section:SetTitle(text)` / `Section:SetIcon(icon)` / `Section:SetDesc(text)` | Update label, icon, Search text |
| `Section:Lock()` / `Section:Unlock()` / `Section:SetLocked(boolean)` | Lock or unlock user selection |
| `Section:LockAll()` / `Section:UnlockAll()` | Lock/unlock every Element in this Section |
| `Section:Destroy()` | Destroy its Elements and page; a neighboring Section opens if it was current |

Plus all 15 element factories: Dropdown, Toggle, Tracker, Code, Slider,
Button, Input, Keybind, Information, Paragraph, Colorpicker, Divider,
Segmented, CardGrid, and Pager. A Tracker placed on a Section renders
below the Section buttons, only on that page.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
