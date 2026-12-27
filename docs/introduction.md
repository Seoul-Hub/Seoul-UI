
# Introduction

Seoul UI is a midnight-blue Roblox UI library with a clean, WindUI-style
API. It is currently **v0.1.0 beta** (`SeoulUI.Version == "0.1.0"`):
usable today, with refinements expected before 1.0.

## Structure

```text
Window -> Tab -> Tab Section -> Group -> Element
```

A Tab may contain Tab Sections, Groups, and Elements directly. A Tab
Section may contain Groups and Elements directly. A Group contains
Elements. Elements placed directly on a Tab or Section follow the same
layout rules; boxed Elements (Tracker, Code, Paragraph, CardGrid, Pager,
Information, Divider) span the full page width, so a Tracker on a Tab
stays visible above the Section buttons across Sections, while a Tracker
on a Section renders below the buttons, only on that page.

Home is fixed built-in content (profile, Session Stats, Game
Information, Executor, Join the community) and does not accept Elements;
there is no Home container or content slot. Settings is likewise built
in. `BlockGameInput` is a `CreateWindow` option only (default `true`);
there is no Settings toggle for it.

The 15 Elements are Dropdown, Toggle, Tracker, Code, Slider, Button,
Input, Keybind, Information, Paragraph, Colorpicker, Divider, Segmented,
CardGrid, and Pager. Information is its own plain Element
(`Group:Information({...})`), not a Group option and not a Paragraph
`Style`. Party-style screens are custom features built from generic
Elements such as CardGrid + Pager, not library Elements.

## Example

```lua
local SeoulUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Seoul-Hub/Seoul-UI/main/SeoulUI.lua"))()

local Window = SeoulUI:CreateWindow({
    Title = "My Hub",
    Folder = "MyHub",
})

local Main = Window:Tab({
    Title = "Main",
    Icon = "house",
    Callback = function(tab)
        print("Opened tab:", tab.Title)
    end,
})

local Farm = Main:Group({ Title = "Auto Farm", Icon = "bot" })

Farm:Toggle({
    Title = "Auto Farm",
    Value = false,
    Flag = "AutoFarm",
    Callback = function(value)
        print("Auto Farm:", value)
    end,
})
```

## Conventions

| Convention | Behavior |
| --- | --- |
| Creating an element | Never fires its Callback |
| User interaction | Fires Callback through a protected call (`pcall` + warn on error) |
| `Set(value, fireCallback)` | Only fires Callback when `fireCallback` is true; config Load passes `true` |
| `Flag` | Optional string. Flagged value elements join Config; unflagged elements are never saved |
| Duplicate `Flag` | Warns; the second element is not registered and never overwrites the first |
| `Locked = true` / `Lock()` | Blocks user interaction only (with a locked toast on most controls). Programmatic `Set()` and config Load still work |
| `SetVisible(false)` | Layout-aware: the element takes no height, the canvas re-fits, an open Dropdown/Colorpicker closes; the value is kept |
| `Destroy()` | Removes the element, unregisters its Flag, and reflows its container |
| Icons | Lucide names, `"rbxassetid://..."`, or numeric asset ids (see [Icons](icons.md)) |

Display/action Elements (Tracker, Code, Paragraph, Information, Divider,
CardGrid) and Button have no saved value: passing `Flag` to them warns
and is ignored.

## Next

Continue to [Load Seoul UI](load.md), then [Window](window.md).
Key System is **Coming Soon** and is not available in v0.1.0 beta.

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
