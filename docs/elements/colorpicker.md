
# Colorpicker

Color field with a modal picker: saturation/value area, hue and
transparency sliders, hex and RGB inputs, old/new preview, and
Apply/Cancel draft behavior. Dragging or typing only changes the draft;
Apply commits and fires Callback, Cancel / Escape / outside tap / X
keeps the old color.

```lua
local Colorpicker = Group:Colorpicker({
    Title = "Accent Color",
    Desc = "Choose the menu accent color",
    Icon = "palette",
    Value = Color3.fromRGB(53, 112, 232),
    Transparency = 0,
    Flag = "AccentColor",
    Locked = false,
    Callback = function(color, transparency)
        print("Accent Color:", color, transparency)
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `""` | Label (`Desc` is appended after a `·` on the same line) |
| `Desc` | string | `nil` | Shown beside the title |
| `Icon` | string/number | `nil` | Icon inside the field |
| `Value` | Color3/string | theme Accent | Initial color; `"#RRGGBB"` strings also parse |
| `Transparency` | number | `0` | 0 (opaque) to 1, clamped |
| `Flag` | string | `nil` | Config flag; stores `{ Color = "#RRGGBB", Transparency }` |
| `Locked` | boolean | `false` | Blocks opening; `Set` and config Load still work |
| `Callback` | function | `nil` | `Callback(color, transparency)` on Apply, or `Set(..., true)` |

## Behavior

- Creating never fires Callback. The field shows a checker-backed
  swatch, the hex value, and the transparency.
- Only one Colorpicker modal opens at a time; opening one closes open
  Dropdowns. `Lock()` closes an open modal.
- The chosen color is user data: theme changes never recolor it.
- `Open()` needs a Window (the modal centers on it) and returns
  `false` while locked/destroyed.

## Methods

| Method | Description |
| --- | --- |
| `Set(color, transparency, fireCallback)` | Set color (Color3 or hex) and optionally transparency; returns `false` for unparseable colors |
| `Open()` / `Close()` | Control the modal; `Close` discards the draft |
| `SetTitle(text)` / `SetDesc(text)` / `SetIcon(icon)` | Update the field |
| `Lock()` / `Unlock()` | Block/allow opening |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
