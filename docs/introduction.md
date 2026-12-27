# Introduction

Seoul UI is a midnight-blue Roblox UI library with a clean, WindUI-style
API. It is currently **v0.1.0 beta**: usable today, with refinements expected
before 1.0.

## Structure

```text
Window -> Tab -> Tab Section -> Group -> Element
```

Elements can also be placed directly on a Tab or Tab Section. A Tracker on a
Tab appears above the Section buttons; a Tracker on a Section appears below
them, only on that page.

Home is fixed built-in content and does not accept Elements. `BlockGameInput`
is a `CreateWindow` option only (default `true`); there is no Settings
toggle for it.

The 14 Elements are Dropdown, Toggle, Tracker, Code, Slider, Button, Input,
Keybind, Paragraph, Colorpicker, Divider, Segmented, CardGrid, and Pager.
There is no separate Information element: an information block is a plain
Paragraph. Party-style screens are custom features built from generic
Elements such as CardGrid + Pager, not library Elements.

## Conventions

- Creating an element never fires its Callback.
- User interaction fires Callback through a protected call.
- `Flag` is optional. Flagged value elements join the Config system;
  unflagged elements are never saved.
- Duplicate Flags warn and are not registered.
- `Lock()` blocks user interaction only. Programmatic `Set()` and config
  Load still work.
- Icons accept Lucide names, `"rbxassetid://..."`, or numeric asset ids.

## Next

Continue to [Load Seoul UI](load.md), then [Window](window.md).

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
