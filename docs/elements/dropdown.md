
# Dropdown

Single- or multi-select dropdown with merged search. The selected row
shows an accent background and circle-check immediately on click; at
most 5 rows are visible and the rest scroll inside the list.

```lua
local Dropdown = Group:Dropdown({
    Title = "Select Map",
    Values = { "Lobby", { Title = "Map 1", Icon = "map" } },
    Value = "Lobby",
    Placeholder = "Select...",
    Multi = false,
    AllowNone = false,
    Search = true,
    Flag = "Map",
    Locked = false,
    Callback = function(value, option)
        print("Selected:", value)
    end,
})
```

## Config

| Field | Type | Default | Description |
| --- | --- | --- | --- |
| `Title` | string | `nil` | Label above the field; also the field text when nothing is selected and no `Placeholder` is set |
| `Values` | table | `{}` | Options (shapes below) |
| `Value` | any/table | `nil` | Selected value; a 1-based index when no option carries that number as its value. With `Multi`, a table of values |
| `Multi` | boolean | `false` | Multi-select; the list stays open while toggling rows |
| `AllowNone` | boolean | `false` | Single-select only: clicking the selected row clears it to `nil` |
| `Search` | boolean | `true` | Merged search box; `false` hides it and its slot |
| `Placeholder` | string | `Title` | Field text when nothing is selected |
| `Flag` | string | `nil` | Config flag; saves the value (table for Multi) |
| `Locked` | boolean | `false` | Blocks opening/selecting; `Set`/`Select` and config Load still work |
| `Callback` | function | `nil` | `Callback(value, option)` on user selection; `option` is the normalized option table (or `nil` from `Select(value, true)`) |
| `ValuesFn` | function | `nil` | Called on open; its returned table replaces `Values` via `Refresh` |
| `ValueFn` | function | `nil` | Called on open; its return becomes the current `Value` |
| `OnOpen` / `OnClose` | function | `nil` | `OnOpen(dropdown)` / `OnClose(dropdown)` |
| `FieldTextFn` | function | `nil` | `FieldTextFn(dropdown)` returning custom field text |
| `NoLabel` | boolean | `false` | Hide the label row |
| `HeaderTitle` + `FieldHidden` | string/boolean | `nil`/`false` | Popup-style list with its own header and close X, opened with `Open()` (e.g. a slot picker) |

Option shapes: plain values (`"Lobby"`), `{ Title, Icon }`, and
`{ Value, Label, Image, SearchText, Data, Desc }`. `Value` defaults to
`Title`, then `Label`; `Label` defaults to `Title`, then the value.
`Icon`/`Image` accept a Lucide name, `rbxassetid://...`, or a numeric
asset id (`Image` wins; assets are never tinted). Search matches
`SearchText` when set, otherwise the label. There is no element-level
`Desc` or `Icon` on Dropdown itself.

## Behavior

- Creating or `Refresh` never fires Callback. Multi-select clicks fire
  Callback with the new table and keep the list open; single-select
  closes after Callback.
- Field text is the selected label, `"N selected"` for several, or the
  Placeholder. An empty/filtered-out list shrinks with no "No results"
  row; the query resets on close.
- One dropdown open at a time; tapping outside closes it; taps on the
  list never click through to controls behind it. The page canvas
  extends only while open and restores exactly on close.
- `Lock()` also closes an open list.

## Methods

| Method | Description |
| --- | --- |
| `Set(value, fireCallback)` / `Select(value, fireCallback)` | Set the value (table for Multi); Callback only when asked |
| `Refresh(values)` | Replace options (or resync when called without values); never fires Callback, keeps scroll position |
| `RefreshField()` | Recompute the field text (e.g. after `FieldTextFn` state changes) |
| `SetPlaceholder(text)` / `SetTitle(text)` | Update placeholder / label (and popup header) |
| `SetSearchEnabled(enabled)` | Show/hide search at runtime, even while open; hiding clears the query |
| `Open()` / `Close()` / `Toggle()` | Control the list; `Open` is a no-op while locked or hidden |
| `Lock()` / `Unlock()` | Block/allow user interaction |
| `SetPosition(x, y)` / `SetWidth(width)` | Layout (normally driven by the container) |
| `SetVisible(visible)` | Show/hide; hidden takes no layout height, value kept |
| `Destroy()` | Remove the element and reflow its container |

---

[← Documentation index](https://seoul-hub.github.io/Seoul-UI/docs/introduction) · [Repository](https://github.com/Seoul-Hub/Seoul-UI)
