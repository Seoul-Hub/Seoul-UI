
# Slider

Numeric slider with a small editable value box. `Step` may be an
integer or a float; values are clamped to `Min`–`Max` and snapped to
the step grid.

```lua
local Slider = Group:Slider({
    Title = "Heal When",
    Desc = "Team HP threshold",
    Icon = "heart-pulse",
    Min = 5,
    Max = 95,
    Value = 40,
    Step = 1,
    Suffix = "%",
    Flag = "HealWhen",
    Locked = false,
    Callback = function(value)
        print("Heal When:", value)
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `""` | Label |
| `Desc` | string | `nil` | Line under the label (makes the row taller) |
| `Icon` | string/number | `nil` | Icon beside the label |
| `Min` / `Max` | number | `0` / `100` | Range; swapped automatically when `Max < Min` |
| `Value` | number | `Min` | Initial value, clamped and stepped |
| `Step` | number | `1` | Snap increment; non-positive becomes 1 |
| `Suffix` | string | `nil` | Appended in the value box, e.g. `"%"` |
| `FormatValue` | function | `nil` | `FormatValue(value)` returning custom value-box text (overrides `Suffix`); errors/non-strings fall back |
| `Flag` | string | `nil` | Config flag |
| `Locked` | boolean | `false` | Blocks dragging and value-box editing (with a locked toast); `Set` and config Load still work |
| `Callback` | function | `nil` | `Callback(value)` when a user drag/edit changes the stepped value, or `Set(value, true)` with a changed value |

## Behavior

- Creating never fires Callback. Typing in the value box commits on
  focus loss; non-numeric text restores the current value.
- `SetMin`/`SetMax` pull the other bound along when crossed and
  re-clamp the value without firing Callback.

## Methods

| Method | Description |
| --- | --- |
| `Set(value, fireCallback)` | Set the value (clamped/stepped); returns `false` for non-numbers |
| `SetMin(value)` / `SetMax(value)` | Change the range |
| `SetTitle(text)` / `SetDesc(text)` / `SetIcon(icon)` | Update label, description, icon |
| `Lock()` / `Unlock()` | Block/allow user editing |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
