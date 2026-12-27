
# Segmented

Single-select pill row, at most 6 options (extras warn and are
ignored).

```lua
local Segmented = Group:Segmented({
    Title = "Farm Target",
    Desc = "What Auto Farm should target",
    Icon = "crosshair",
    Values = { "Wild", "Enraged", "Keeper" },
    Value = "Wild",
    Flag = "FarmTarget",
    Locked = false,
    Callback = function(value)
        print("Farm Target:", value)
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `""` | Panel label |
| `Desc` | string | `nil` | Line under the label |
| `Icon` | string/number | `nil` | Icon beside the label |
| `Values` | table | `{}` | Options (shapes below), max 6 |
| `Value` | any/number | first option | Selected option value, or a 1-based index when no option value matches |
| `Flag` | string | `nil` | Config flag |
| `Locked` | boolean | `false` | Blocks clicks; `Set` and config Load still work |
| `Callback` | function | `nil` | `Callback(value)` on user selection, or `Set(value, true)` |

Option shapes: plain values (`"Wild"`) and `{ Title, Label, Icon,
Image, Value, Locked }` tables. `Value` defaults to `Title`, then
`Label`; the pill text is `Label`, then `Title`, then the value.
`Icon`/`Image` accept a Lucide name, `rbxassetid://...`, or a numeric
asset id (assets never tinted). An option with `Locked = true` cannot
be clicked.

## Behavior

- Creating or `Refresh` never fires Callback, and clicking the
  already-selected pill never re-fires it. `Set(value, true)` fires
  even when unchanged, so config Load always applies.
- `Refresh` keeps the current value when it still exists, otherwise
  falls back to the first option (or `nil` when empty).
- `Set` accepts an option value or a 1-based index and returns `false`
  when neither matches.

## Methods

| Method | Description |
| --- | --- |
| `Set(value, fireCallback)` | Select by value or index |
| `Refresh(values)` | Replace the options |
| `SetTitle(text)` / `SetDesc(text)` / `SetIcon(icon)` | Update the panel label |
| `Lock()` / `Unlock()` | Block/allow clicks |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
