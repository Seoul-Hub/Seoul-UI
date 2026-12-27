
# Pager

Previous / label / next row. Numeric mode steps `Value` between `Min`
and `Max`; `Values` mode steps through a list instead and Callback
receives the selected entry's value.

```lua
local Team = Group:Pager({
    Title = "Team",
    Desc = "Arrows dim at Team 1 and Team 6",
    Value = 1,
    Min = 1,
    Max = 6,
    Step = 1,
    Format = "Team %d",
    Wrap = false,
    Flag = "Team",
    Locked = false,
    Callback = function(value)
        print("Team:", value)
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` / `Label` | string | `nil` | Label prefix; either name works |
| `Desc` | string | `nil` | Line under the pager |
| `Icon` | string/number | `nil` | Icon before the center label |
| `Value` | any/number | `Min` / first entry | Numeric start value, or a Values entry value / 1-based index |
| `Min` / `Max` | number | `1` / `10` (or `Value` if larger) | Numeric bounds; swapped with a warning when `Min > Max`. Ignored in Values mode |
| `Step` | number | `1` | Step size (absolute value; whole steps in Values mode) |
| `Values` | table | `nil` | Entries: plain values or `{ Title, Label, Value }` tables |
| `Format` | string | `nil` | Center label format: `"Team %d"` numeric; with Values, `%s` is the entry label and `%d` its index |
| `Wrap` | boolean | `false` | Stepping past a bound wraps to the other end |
| `Compact` | boolean | `false` | Small centered pager: arrows 36×24, gap 8, label 90 wide at 13 bold, height 24 |
| `Flag` | string | `nil` | Config flag; stores the value (entry value in Values mode) |
| `Locked` | boolean | `false` | Blocks arrow clicks; `Set`/`Next`/`Previous` and config Load still work |
| `Callback` | function | `nil` | `Callback(value)` on arrow clicks and `Next`/`Previous`, or `Set(value, true)` |

Without `Format` the label is `"Title Value"` in numeric mode and the
entry label in Values mode. `ArrowWidth`, `ArrowHeight`, `Gap`,
`LabelWidth`, and `LabelTextSize` override either size preset.

## Behavior

- At a bound the arrow dims and does nothing, unless `Wrap = true`.
  Creating never fires Callback; `Set(value, fireCallback)` only fires
  when asked, and fires even when unchanged so config Load applies.
- In Values mode `Set` accepts an entry value or a 1-based index;
  `SetMin`/`SetMax` warn and are ignored. `SetValues` replaces the
  list (non-empty only; empty warns and is ignored) and keeps the
  current value when it still exists, otherwise keeps the index.
- `Next()`/`Previous()` fire Callback by default; pass `false` to step
  silently. Both return whether the value changed.

## Methods

| Method | Description |
| --- | --- |
| `Set(value, fireCallback)` | Jump to a value/index; returns `false` when not found |
| `Next(fireCallback)` / `Previous(fireCallback)` | Step once (Callback on by default) |
| `SetMin(value)` / `SetMax(value)` | Change numeric bounds (re-clamps the value) |
| `SetFormat(format)` | Change the label format (`nil` clears) |
| `SetValues(values)` | Switch to/replace Values mode (non-empty list required) |
| `SetWrap(wrap)` / `SetStep(step)` | Update wrap/step |
| `SetTitle(text)` / `SetLabel(text)` / `SetDesc(text)` / `SetIcon(icon)` | Update label parts |
| `Lock()` / `Unlock()` | Block/allow arrow clicks |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
